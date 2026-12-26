---
title: "Git cheat-sheet: Aliases"
tags: ["Git", "Tools"]
updated: 2026-12-26
image: /assets/git/git-afa.png
biblio:
  - title: "StackOverflow: Pretty git branch graphs"
    link: "https://stackoverflow.com/questions/1057564/pretty-git-branch-graphs?page=1&tab=votes#tab-top"
---

The only times, I feel like a hacker, a movie hacker, is when I suddenly notice that I've been writing git commands for "I don't know how long". Git is so simple and so easy to use and so elegant and I wouldn't call it too verbose at all and still, I am regularly caught up in between git commands.

As much as I fancy looking like a TV hacker, I still decided to change the essays I write to command line into short poems.

![Git aliases](/assets/git/git-alias.png)

{% include toc.html %}

## My `.gitconfig`

Here are all my aliases and settings, ready to be copied into your `~/.gitconfig`. Each of them is explained below.

```ini
[alias]
  br = branch
  a = add
  aa = add .
  co = checkout
  ci = commit
  cim = commit -m
  s = status
  p = push
  lg = log --color --graph --pretty=format:'%Cred%h%Creset -%C(yellow)%d%Creset %s %Cgreen(%cr) %C(bold blue)<%an>%Creset' --abbrev-commit
  lg2 = log --color --graph --pretty=format:'%Cred%h%Creset -%C(yellow)%d%Creset %s %Cgreen(%cr - %C(magenta)%cD%Creset) %C(bold blue)<%an>%Creset' --abbrev-commit
  f = "!f() { git commit --fixup $1;}; f"
  fa = "!f() { git commit --fixup $1; git rebase -i --autosquash $1^; }; f"
  afa = "!f() { git add .; git commit --fixup $1; git rebase -i --autosquash $1^;}; f"
  acwip = "!f() { git add .; git commit -m wip;}; f"
  ro = "!f() { git reset HEAD~1; }; f"
  cog = "!f() { git branch | grep $1 | head -n1 | cut -c 3- | xargs git co;}; f"
  rebaseToMain = "!f() { m=$(git symbolic-ref refs/remotes/origin/HEAD) && m=${m#refs/remotes/origin/} && git add . && git commit -m wip --allow-empty && git co $m && git pull && git reset --hard origin/$m && git co - && git rebase -i --autosquash $m && git reset HEAD~1; }; f"
  brs = "!r() { git for-each-ref refs/heads --sort=-committerdate --color=always --format='%(ahead-behind:origin/HEAD)|%(HEAD)%(color:yellow)%(refname:short)|%(color:bold green)%(committerdate:relative)|%(color:blue)%(subject)|%(color:magenta)%(authorname)%(color:reset)' | sed 's/ /|/' | (echo 'ahead|behind|branch|lastcommit|message|author' && cat) | column -ts'|'; }; r"

[rebase]
  autosquash = true

[pull]
  rebase = true
```

## Level 1 aliases

These are just about replacing 1-short-word with 1-shorter-word.

The first thing to shorten is the `git` command itself. In `~/.bashrc` (or somewhere else) you would add:

```bash
alias g="git"
```

**Don't forget to run `source ~/.bashrc` after every change to `.bashrc`.**

From now on `g` is your `git` and all the commands instantly become shorter: `g status`, `g commit`, `g checkout`.

Next, I've looked at the most common `git` commands I am using and have set up git aliases for them: `br`, `a`, `aa`, `co`, `ci`, `cim`, `s` and `p`.

The results of this change are commands like `g br` instead of `git branch` and `g ci -m "Fix something"` instead of `git commit -m "Fix something"` and `g s` instead of `git status`.

To get a list of your existing aliases, call: `g config --global --list` or you can directly open your global config file `~/.gitconfig`.

## Level 2 aliases

These are a bit more advanced.

### `git lg`

```ini
lg = log --color --graph --pretty=format:'%Cred%h%Creset -%C(yellow)%d%Creset %s %Cgreen(%cr) %C(bold blue)<%an>%Creset' --abbrev-commit
```

The most famous one is probably the `lg` command. Everybody is using it and I have absolutely no idea, where I got it from. Several versions of it exist, but they are all visualizing the git history as a graph:

![git lg](/assets/git/git-lg.svg)

Alternatively, `g lg2` gives:

```ini
lg2 = log --color --graph --pretty=format:'%Cred%h%Creset -%C(yellow)%d%Creset %s %Cgreen(%cr - %C(magenta)%cD%Creset) %C(bold blue)<%an>%Creset' --abbrev-commit
```

![git lg2](/assets/git/git-lg2.svg)

### `git afa`

```ini
f = "!f() { git commit --fixup $1;}; f"
fa = "!f() { git commit --fixup $1; git rebase -i --autosquash $1^; }; f"
afa = "!f() { git add .; git commit --fixup $1; git rebase -i --autosquash $1^;}; f"
```

I have 3 commits and I want to change the 3rs one, not the last one.

```bash
$ git lg -3
* 276a275 - (HEAD -> my_branch) Add logout button (9 minutes ago) <ines>
* deecdf2 - Add password reset (10 minutes ago) <ines>
* 045f234 - Add login form (10 minutes ago) <ines>
```

I don't want to create a new commit "Fix typo", I want to **amend**, **fixup** the 3rd commit.

I can do this by changing the files and calling:

```bash
$ git afa 045f234
```

And the fix is inside the commit "Add login form":

![git afa](/assets/git/git-afa.svg)

#### How it works

Git already supports this process. `git commit --fixup 045f234` creates a `fixup` commit, which can then be merged into commit `045f234` with `rebase`-ing with `--autosquash`. 

I have 3 aliases for this:

| Alias | Creates the `fixup` commit | Rebases | Adds all files |
|---|---|---|---|
| `git f 045f234` | ✅ | | |
| `git fa 045f234` | ✅ | ✅ | |
| `git afa 045f234` | ✅ | ✅ | ✅ |

These commands rewrite history, which means you then have to force push (`git push --force`).

### `git acwip` and `git ro`

```ini
acwip = "!f() { git add .; git commit -m wip;}; f"
ro = "!f() { git reset HEAD~1; }; f"
```

These two are for when I am in the middle of something and have to switch to another branch. Their full names are: 
- `acwip` = add + commit as WIP
- `ro` = reset last commit

`g acwip` adds all files and commits them with the message `wip` (work in progress). When I come back to the branch, `g ro` removes that last commit, but keeps all the changes in my files.

![git acwip and git ro](/assets/git/git-acwip.svg)

### `git brs`

```bash
git for-each-ref refs/heads --sort=-committerdate --color=always \
  --format='%(ahead-behind:origin/HEAD)|%(HEAD)%(color:yellow)%(refname:short)|%(color:bold green)%(committerdate:relative)|%(color:blue)%(subject)|%(color:magenta)%(authorname)%(color:reset)' |
sed 's/ /|/' |
(echo 'ahead|behind|branch|lastcommit|message|author' && cat) |
column -ts'|'
```

This one is for finding what I worked on last Friday. It lists branches, sorted by last commit.

![git brs](/assets/git/git-brs.svg)

### `git rebaseToMain`

This one rebases my current branch to the latest `main` (or `master`), even when I have uncommitted changes. It has its own post: [Git script `git rebaseToMaster`]({% post_url 2024-12-16-rebase-to-master %}).

### `git cog`

```ini
cog = "!f() { git branch | grep $1 | head -n1 | cut -c 3- | xargs git co;}; f"
```

Last but not least is my `grep`-ified `checkout` command.

I always have tons of local branches, I don't know how to keep their number down.

There are always 1 or 2 big ones, from which I am splitting of commits for actual pull requests, then there are a few of open pull requests in review, then there are a few experimental ones and a few, where I am researching something or preparing a presentation for something, then there are many from other team members, which I daily review, ... . Maybe I'm just bad at cleaning up, or I just take up too much work. Anyway, I set up this command to help me out.

`g cog 5678` switches to the first branch that has `5678` in its name. So, I don't have to type `git checkout feature-JIRA5678`:

![git cog](/assets/git/git-cog.svg)

If more than one branch matches, it takes the first one in the list: `g cog feature` would switch to `feature-JIRA123`.

## Settings

### Always have `autosquash` on

This setting should simply always be ON. It is annoying to have to remember to add  `--autosquash` to your `rebase` commands. Whenever you do a rebase, git should check if you've marked any commits as `fixup`s and offer to merge them. By default this setting is off, so turn it on with `autosquash = true`.

### Always `rebase` on `pull`

Same as above, the way `git` is used in modern companies, we mostly only ever `pull` the `master` branch. We work on our own branches, by ourselves, so those never get into a state, where the remote and the local version would need to be merged. But, our local version does need to be moved to the latest `master` from time to time.

If you run `git pull` on `my_branch`, but you and remote have new commits, `git` will ask you if you want to `merge` or `rebase`. We want `rebase` 99.999% of the time.

So, set `pull.rebase` to `true` and `git` won't ask anymore.

## Conclusion
Hopefully, some of these commands are helpful to you. At the very least, they show that any kind of workflow can be fully or partially automated.
