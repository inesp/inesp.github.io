---
series: Twice, Early, or Never
title: "Mystery 2: The Task That Couldn't Find the Freshly Created User"
tags: ["Twice, Early, or Never", "System Design"]
intro_truncatewords: 35
image: /assets/queues/retry-vs-transaction-length.png
biblio:
  - title: "Wikipedia: Inbox and outbox pattern"
    link: https://en.wikipedia.org/wiki/Inbox_and_outbox_pattern
---

I create a `User`, then I trigger a task that will subscribe her to our newsletter, but the 2nd task fails with `User id=123 could not be found`. **How is this possible?!** 

I check the database and this user _is_ there. The ID is correct, it was created at 14:03:00.010, about 200ms _before_ our task started. 

Then I re-run the task, just as it is, with the same parameters. This time it succeeds, this time it does not complain about the user object missing. **Why was the task not able to find this user before?**

{% include toc.html %}

## The tasks don't lie

First things first: the task didn't lie to us. The error really happened, the SQL query was correct, it really returned no user.

We can trust that the following is true. The task ran: 
```sql
SELECT * FROM users WHERE id = 123;
```
and got 0 rows back.

**Why would that happen?**


## Our `User(id=123)` really did not exist

The only way for the above SQL to return 0 rows is if the `User(id=123)` really does not exist yet. 

How would this work? In our code, we really do create the user before we call the 2nd task:

![create-user-then-subscribe](/assets/queues/create-user-then-subscribe.svg)

And then we compare the timestamps:
- the User was created at `14:03:00.010`
- the task started at `14:03:00.210`, so 200ms after the User was created, so then it should have seen it.

Is there any scenario where the `User`-row would already exist in the DB, but be invisible to the task?


## The misleading nature of `created_at`

We missed one important detail from the code: the 2 `INSERT`-statements are wrapped into a **DB transaction** and the call that schedules our 2nd task is also inside the DB transaction:

![create-user-then-subscribe-transaction](/assets/queues/create-user-then-subscribe-transaction.svg)

This means **our `created_at` didn't tell us when the `User` was visible to other DB sessions.** We don't know when the `COMMIT` happened, but it of course happened after the `created_at` was set to `NOW()`.

**Our mistake is that we schedule the 2nd task from inside a DB transaction.**

This is problematic for 2 reasons:
- If the transaction fails, we have still triggered the 2nd task. The 2nd task still runs and no user can exist in the DB, because `INSERT INTO users` was rolled back. But maybe we don't care about this scenario, because it is just very rare.
- Even if the transaction succeeds, the `User(id=123)` isn't visible immediately after `INSERT`, but only after `COMMIT`, which happens some milliseconds later, which can sometimes be after the 2nd task tried to fetch said user from the DB.

Ok, sure, but our DB transaction is very small and quick. The 2 `INSERT`-statements inside it take almost no time. Surely the `COMMIT` happens faster than _[the 2nd task lands in the queue] + [a free worker takes it] + [the worker unpacks it] + [the 2nd task reaches the `SELECT` statement]_.

![commit-vs-select-race](/assets/queues/commit-vs-select-race.svg)

Sometimes the `COMMIT` is just slower. **Sometimes the 2nd task is picked up by a free worker faster than we are able to `COMMIT` the changes.**


## The bored worker

Usually, systems have quite a lot of tasks to manage, and usually we would set up only enough workers to handle the workload, so often every task waits just a little before being executed by a worker.

But if **the queue is empty and the worker is bored and the `COMMIT` is ever so slightly late (because the DB is busy maybe, or the table of the 2nd `INSERT` is busy, or ...)**, then the worker beats the `COMMIT` and we end up in this mysterious situation.

The funny twist here is that **this happens when our system is idle, when it is underutilized,** which is quite a nice change from the norm, from all the irritating bugs that happen only when our system is already overloaded and falling apart.

**However, this almost never happens locally.** 

Locally, we often run scheduled tasks immediately. We pretend the tasks are scheduled, but the development environment just executes them directly, because the alternative is to have a whole local version of a task system. 

But even if we have a whole local version of the queue, our local worker is as idle as it gets, and there is nothing to hold up the `COMMIT`. We are the only ones clicking around, nobody is holding any locks, blocking any SQL, and all our code just executes rapidly anyway.


## The retry-fix

The simplest, fastest solution with the plainest code change is... **have the task retry when it can't find the user.**

**Pros**: the change is **simple** and easy to understand.

**Cons**: we have **normalized this error**. 

Once a new reason appears that makes the code fail in the same way, like an actual bug in the `SELECT`-statement, we won't notice. We will disregard the error msg until the problem becomes big enough for us to notice it somewhere else, like: nobody gets subscribed to anything anymore.

Another **con** is that **it isn't clear how many retries we need**, how long we need to retry. 

Maybe today we have only 1 extra `INSERT` between our 2nd-task-schedule and the `COMMIT` statement, maybe today in 99% of cases retrying one time is enough, but maybe tomorrow or next month somebody will add more SQL statements into the DB transaction and they won't know about our quick, dirty fix of the 2nd task, they won't realize that now they have to change the retry logic of the 2nd task.

![retry-vs-transaction-length](/assets/queues/retry-vs-transaction-length.svg) 


## The slightly harder solution

is to only schedule tasks after we `COMMIT` the DB transaction. With this, we kill 2 birds with 1 stone: 
- we only trigger a 2nd task if the transaction was successful and 
- we only do it after all DB changes are visible outside the transaction.

Many frameworks offer a utility function for this logic. Thus, it is only a matter of checking the docs. That is all it takes.

![enqueue-after-commit](/assets/queues/enqueue-after-commit.svg)


## The brilliantly incorrect solution

Sometimes we get inspired and come up with a brilliant workaround that is also completely misguided. 

Let's say our 2nd task really just subscribes a user to some newsletter. Most often, we don't need the user ID for the newsletter, we just need the user's email address.

We might look at this error when it first happens, look at why it happened, and conclude that it's a false positive. It must be some sort of transient error, maybe our queues get confused sometimes.

**Since we don't need the ID at all, we can simply sidestep this whole problem by sending the user's email instead.** 

This is a fast solution. We don't need to solve the mystery, we don't need to figure out why the user-row is missing. 

The problem is that we will be subscribing people to newsletters, people who we never successfully created in the DB. The user-creation code failed, the DB transaction was rolled back, the user truly does not exist, yet we still subscribed her to some notifications. We are creating **phantom subscribers**, emails that can't be tied to any real user.

This is why it sometimes takes hours and days to create a few lines of change, sometimes just 1 line of change. **Writing the code was rarely the bottleneck. Figuring out which code to write was always the slow part.**


## The accidental win

By triggering the 2nd task after the commit, we get 1 more accidental win. 

Imagine this scenario: we aren't creating a new user, we are updating an existing one, we are changing one user's email address. This is when we trigger the 2nd task.

Now, because we trigger the 2nd task outside of the DB transaction, we can be sure that when the 2nd task reads the `User` object from the DB, it will see the **new email**, not the old one, and will subscribe the new email, not the old one. 

Before we moved the 2nd task outside of the DB transaction, what could happen was that the `SELECT * FROM users WHERE ID=123` would NOT fail, it would succeed, but it would get the old email address, not the changed one.

This would have been another of those silly bugs that are impossible to notice, impossible to find and impossible to explain, until they have thoroughly poisoned our data.


## The outbox

There is just 1 last thing we need to talk about: the outbox pattern.

Technically speaking, the after-commit hook can fail. The app can suddenly die or be killed right in the small gap between the `COMMIT` and the after-commit hook firing. This is fabulously rare, but it can happen. If it happens, it means the user was written to the DB, but the 2nd task was not scheduled.

The solution for this is a so-called "Outbox". We have a DB table to which we write something equivalent to "trigger the 2nd task". Now, we are in the position where either the user AND this row are committed or they are both rolled back. This means we can freely retry the 1st task and it should always create both or none.

But this means we also need to now create a system that reads from the outbox and triggers the actual tasks.

Do we want to maintain this separate system? Yes, if we have lots of tasks, or if it is imperative we never lose any tasks. 

It is rare for the app to die precisely at that moment, but if this hypothetically happens 1x per 100,000,000 tasks, and we run 100,000,000 tasks a day, then this hypothetically happens 1x per day.

But this new system also isn't bulletproof, because it can also die at just the least convenient time. 

It is up to you to decide which risks you accept and which you guard against.

Here is more about how tasks can vanish:

{% include post_preview.html slug="ten-task-vanished" %}


## Conclusion

In conclusion: never trigger a task from inside a DB transaction.

Unless you know what you are doing and what risks you are taking.


