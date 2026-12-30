---
series: Twice, Early, or Never
title: "Mystery 1: The Time a Task Vanished Without a Trace"
tags: ["Twice, Early, or Never", "System Design"]
intro_truncatewords: 35
image: /assets/queues/task-died-halfway.png
biblio:
    - title: "Designing Data-Intensive Applications, 2nd edition, ch. 12: Acknowledgments and redelivery, Martin Kleppmann and Chris Riccomini"
      link: https://martin.kleppmann.com/2026/03/24/designing-data-intensive-applications-2e.html
    - title: "RabbitMQ: Consumer Acknowledgements and Publisher Confirms"
      link: https://www.rabbitmq.com/docs/confirms
    - title: "RabbitMQ: Dead Letter Exchanges"
      link: https://www.rabbitmq.com/docs/dlx
    - title: "RabbitMQ: Quorum queues, poison message handling"
      link: https://www.rabbitmq.com/docs/quorum-queues#poison-message-handling
    - title: "Celery: configuration (task_acks_late, task_acks_on_failure_or_timeout, task_reject_on_worker_lost)"
      link: https://docs.celeryq.dev/en/stable/userguide/configuration.html
    - title: "Spring AMQP: exception handling"
      link: https://docs.spring.io/spring-amqp/reference/amqp/exception-handling.html
    - title: "BullMQ: retrying failing jobs"
      link: https://docs.bullmq.io/guide/retrying-failing-jobs
    - title: "RabbitMQ: Consumer prefetch"
      link: https://www.rabbitmq.com/docs/consumer-prefetch
    - title: "RabbitMQ: Detecting dead TCP connections with heartbeats"
      link: https://www.rabbitmq.com/docs/heartbeats
    - title: "Celery: Using Redis (visibility timeout)"
      link: https://docs.celeryq.dev/en/stable/getting-started/backends-and-brokers/redis.html
    - title: "Celery: Workers guide (inspect reserved, active, scheduled)"
      link: https://docs.celeryq.dev/en/stable/userguide/workers.html
    - title: "BullMQ: stalled jobs"
      link: https://docs.bullmq.io/guide/workers/stalled-jobs
    - title: "Amazon SQS: visibility timeout"
      link: https://docs.aws.amazon.com/AWSSimpleQueueService/latest/SQSDeveloperGuide/sqs-visibility-timeout.html
    - title: "Amazon SQS: dead-letter queues"
      link: https://docs.aws.amazon.com/AWSSimpleQueueService/latest/SQSDeveloperGuide/sqs-dead-letter-queues.html
    - title: "Apache Kafka: KafkaConsumer javadoc (offsets and auto-commit)"
      link: https://kafka.apache.org/documentation/#consumerconfigs_enable.auto.commit
    - title: "Spring Kafka: DefaultErrorHandler"
      link: https://docs.spring.io/spring-kafka/reference/kafka/annotation-error-handling.html
---

**How does one lose a task?** The first step is for sure to **trigger the task**. But then **something happens** to the task and the thing it was supposed to achieve (_send the invoice email, subscribe the user, report some metrics, ..._) never got achieved.

**Where did the task go?** Did it run and fail or did it never run at all?

Where can I look to find it?

{% include toc.html %}


## The usual suspects

There are 3 players in a task's life: the app, the broker and the worker.

**The app (=producer) is the thing that brings the task into existence**, it triggered the task with some sort of `enqueue(send_invoice, order_id)`. 

**The broker is the thing that holds the task until its time arrives.** While the task is in the broker, nothing (much) happens to it.

**The worker (=consumer) is the thing that executes the task.** And lays it to rest once it is done with it.

![three-players](/assets/queues/three-players.svg)

Our vanished task could have vanished at any place along the line, but unless we have gravely misconfigured our system, **the place with the highest vanishing probability is the worker**, as in: the task has run, but **failed**, and is now dead. But let's look at all possible places anyway. 

## The task has failed

How can we prove that the task has run and failed? 

With side effects. 

The easiest way is with **log messages**. 

**Most often, a task fails because of an unhandled code exception.** This means we should see an error log message with lots of info and maybe even a Sentry event.

![task-failed-sentry](/assets/queues/task-failed-sentry.svg)

If there is no trace of an error, then the error 
- a) either didn't happen or 
- b) it did happen, we caught it, but forgot to log it. 

Hopefully, it wasn't (b). If it was, we should quickly prepare an emergency PR to un-silence the error(s).

But error logs are not the only ones to search for. Any conclusive log msgs will do.

Having dealt with this silliness before, I developed a simple cure years ago.

I have come into the habit of adding **1 line of code to the very beginning of every task I deem important**: a log msg with the task's name and parameters.
{:.box}

```
log("Task send_invoice started", task_id, order_id)
```

![task-failed-logs](/assets/queues/task-failed-logs.svg)

Sometimes, we don't have this either. (Sometimes, it's because a coworker saw the Datadog bill and then decided that, in order to save money, he would demote several log msgs from info-level to debug-level, and we don't collect debug-level logs in production, so now we don't collect my lovely breadcrumbs.)

But maybe there are other side effects the task left behind. **Did it create or modify anything in the database?** 

![task-failed-flow](/assets/queues/task-failed-flow.svg)

Of course, finding these types of side effects is more of a **whisper** than proof of anything, because in reality some **other process** could have made the same DB changes. On the other hand, explicitly NOT finding these DB changes, when they should have happened, can be seen as proof that the task never got that far, since those SQL statements were never committed. 

Ok, let's say we find nothing. Where do we look next?


## Has the task even started?

What if the task is stuck in the queue?

Maybe the reason for no logs is that the task hasn't run yet.

![queue-oldest-message](/assets/queues/queue-oldest-message.svg)

We should inspect the queue: 
- which queue is the task supposed to be in?
- how long is that queue?
- **how old is the oldest message in the queue?**

Generally, brokers don't support searching messages. 

Often, to look at a message, we need to physically take it off the queue and then put it back in again. (RabbitMQ, SQS) 

On SQS, looking at the message counts as delivery to the worker, which means that technically, if you look at the same message often enough, it will be moved to the dead-letter queue.

But then, sometimes looking up the wanted task is easier. BullMQ can fetch a job directly by its ID... but of course, we usually wouldn't have the ID of a vanished task.

If you are using Redis or Postgres as your broker, then you have various search options available and can find your missing task directly. The need to rely on the age of the oldest task thus evaporates.

**Let's say we don't find our task in the queue, what now?**

**It might be in the _other_ queue.** What _other_ queue?!


## Is our task stuck in the prefetch queue?    

Often, the workers have their own little queue, separate from the "actual queue". It's called prefetch. 

The only exception is BullMQ, where every fetched task goes straight into processing. 

![queues-and-workers](/assets/queues/queues-and-workers.svg)

It is completely possible that the broker's queue is empty, **we can literally see 0 length**, and still, **our task is waiting in the prefetch queue inside the worker**.

Visibility into these tasks is even more limited. **RabbitMQ and SQS provide absolutely no way for us to peek inside this queue.** The only realistic way in is our own logs... if we are monitoring the `message received` event on workers, which we most probably aren't.

Theoretically, we could also get in through the library that runs the background jobs. We could call `celery inspect reserved` in a terminal, but usually teams don't get terminal access to production. Those of us who do have it really, really don't want to use it (out of abject terror of accidentally typing `rm -rf /`).

**A further complication arises if the worker crashes while holding a few tasks.** Sooner or later these tasks _do_ find their way back into the broker's queue, but sometimes it is much later than we'd expect it to be.

How much later depends on how quickly the worker's death is noticed. This is usually a setting we can control.

But what happens to the task in the transition time? 

**Well, during that time, this task is neither in the broker's queue, nor in any worker's prefetch queue. It is hiding from us.** It's still in the broker, just marked as taken and hard to inspect. (RabbitMQ keeps it as `unacked`, SQS keeps it `in flight`, Celery on Redis keeps it in a separate `unacked` hash.)
{:.box} 


## Or maybe... the task is running right now!

This is also possible.

Again, the logs are your best friend here. 

Once the worker takes the task, the task moves out of the broker's queue.

We do have a little bit of a gray area: when does the worker `ack` the task? If this happens after the task is run, then the broker keeps a copy of the message, marked as taken: `Unacked` in RabbitMQ, `in flight` on SQS. That copy is what brings it back if the worker dies.

BullMQ is the exception, because it keeps every job as its own record, so a running job sits in the active list, where we can simply look at it.

![task-running-now](/assets/queues/task-running-now.svg)

If this is our case, then a thing to consider is: **is our task very slow? Why were we able to go through this whole debugging process before this task is done?**

**Long-running tasks often end up being a problem**, especially in the modern continuous deployment systems. Every new deploy means a new restart for the worker, and it's a bit silly to start new workers and then wait for 30-60 mins for the long-running task to end, so we can retire the old workers.

**The second-biggest problem with them is that they are generally non-retryable.** Not because you couldn't just run it again, but because technically, only an idempotent task can truly be retried. If you have a task with 30 actions, then you have to make all 30 actions idempotent for the whole task to be idempotent. Code is rarely built with such attention to detail, so... let's just not build long-running tasks.

## Or maybe... your task did run, but the worker died mid-work

This is only a problem for tasks that are acknowledged early (as opposed to late).

Just a refresher: what is task/message acknowledgement? The broker holds the message until the worker acknowledges that it took the message. After the `ack` it deletes the message. 

The worker can `ack` the msg before it starts executing it or after it finishes executing it. 
- If the worker dies before the task is `ack`-ed, then a different worker will take the task, 
- if it dies after `ack`, then nothing will re-run the task.

This means we are faced with 2 options:
- a) late `ack`: the task has been partially run and will be run again now, even if its retry-rules are set to "no retry"
- b) early `ack`: the task will never finish its job.

**Option (a) isn't our case.** We are talking about a vanished task, so it can only be option (b).

The way to confirm (b) is again via logs. We can see the beginning of the task, followed by a crash, an error, or followed by missing logs (logs that never happened).

From the broker's point of view, this task is done, as if it finished successfully. The only worker that knew about the task is dead and can't tell anybody about the task.

The worst part of this scenario is that most likely **half of the task ran**. Maybe we generated the invoice, but never sent it to anybody, or we created the user, but didn't add her to her organization, or we moved a calendar event, but only notified half the attendees.

![task-died-halfway](/assets/queues/task-died-halfway.svg)

{% include post_preview.html slug="ten-what-is-an-ack" %}


## Is it in the dead-letter queue?

What is a dead-letter queue?

**It's a place where tasks go if they die with unfinished business.**

It is a dedicated queue (or several) that collects the tasks the broker would otherwise delete:
- **Rejected** ← the worker refused the task.
- **Expired** ← the task waited in the queue for too long.
- **Pushed out** ← the queue was full, so the broker dropped the oldest task.

![dead-letter-queue](/assets/queues/dead-letter-queue.svg)

**Usually, brokers don't have this enabled by default.** Partially because they need a tiny bit of configuration, a tiny bit of decision-making, and the broker cannot do this without consulting you. Partially because this wasn't part of the AMQP 0-9-1 specification.

So here is a great idea for your next project: **add a dead-letter queue for each of your "regular" queues**.

**If you find your task here, then you will maybe also learn why it landed here.** Some brokers tell more, others reveal less.

Tasks don't stay in the dead-letter queue forever. Often, they are deleted for good after some number of days, maybe after just 2 weeks. But a customer might only complain about a missing invoice a month later. So do check your system's limit, because it decides how often you have to look into the dead-letter queue: every day, or is once a month enough?


## The task never existed

Unfortunately, this is a real, although extremely unlikely, possibility. It happens if our app died before it put the task into the queue.

If the broker wasn't available, the enqueue would have raised an error, and we'd have a Sentry event. But if the app itself gets killed, there's no time to raise or log anything. The task is gone before it ever existed.

## Conclusion

So what's the lesson from all of this? Log everything?

Logging definitely helps. If we log the task's name, ID and params when we **enqueue** it, and then again when it **starts** and again when it **finishes**, then we'll know where we lost it. But that's a lot of logging. We usually deal with a great many tasks, surely at least a few million per day, and Datadog is crazy expensive.

What also helps is to lean towards **late `ack`** and to have **dead-letter queues** and to inspect them regularly. 

But what helps the most is **regular debugging, regular stubborn investigations** into _"What happened to task Such-and-such?"_. But this takes up a lot of time. We are talking about millions of tasks running left and right. 

Usually, the difficult part is articulating to yourself and to your managers that this time was spent wisely. 

What if you do find some inconsistencies, but you have no idea how to fix them? And the customers aren't complaining, so... all is well, just close the tabs. Or what if you find nothing, why did you then spend 3 days on nothing?

Honestly, I kinda do half of these investigations incognito. I do them for my own peace of mind, and because after collecting this much experience, I can sense where the dead bodies are buried. Sometimes I find nothing. Sometimes I find useful intelligence. And sometimes... I find an abyss, and decide to walk away.  
