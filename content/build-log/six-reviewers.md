---
title: "Six reviewers, and nobody mentioned security"
weight: 12
slug: six-reviewers
description: "Microsoft rebuilt its Photos app with AI agents and put six AI reviewers in front of every pull request. We copied the idea, changed the jobs, and tested the reviewers on our own old mistakes. Here are the scores."
---

Microsoft has written up how it
[rebuilt the front end of its Photos app](https://commandline.microsoft.com/photos-app-front-end-rebuilt-with-ai-agents/).
AI agents wrote most of the code. It is an honest article and worth your
time, bugs and slow weeks included. The line we remember is about checking:

> the limit on agent-written code is how fast you can verify it

Before a pull request, six AI reviewers read the change at the same time,
each looking for one kind of problem: accessibility, translation, design
tokens (the shared colours and spacing), the boundaries between layers,
messages between frames, and database queries.

So there is a reviewer for the spacing. We read the article from top to
bottom looking for the one for security, and it isn't mentioned. Nor are
secrets, permissions or threats.

## To be fair to Microsoft

Not mentioned is not the same as not done. The last three jobs on that list
can turn up security faults, even though the article doesn't say that they
look for them. A person approves every change. And Microsoft says that
[all of its development teams](https://learn.microsoft.com/en-us/compliance/assurance/assurance-microsoft-security-development-lifecycle)
must follow its Security Development Lifecycle, with threat models, code
scanning and a review by somebody who didn't write the code. We'd expect
Photos to go through that too. The article just doesn't say.

It is a funny thing to leave out, given who it is. In 2002, with security
problems
[threatening trust in software](https://learn.microsoft.com/en-us/archive/blogs/microsoft_blog/trustworthy-computing-at-10-marking-a-milestone-continuing-our-commitment),
Bill Gates wrote to the whole company to make trustworthy computing its top
priority. The Security Development Lifecycle
[followed in 2004](https://learn.microsoft.com/en-us/archive/blogs/msdnmagazine/a-decade-of-sdl),
and a lot of the industry learned from it. If anybody has earned the right
to a paragraph on security, it's them.

## We copied it anyway

It was a good idea, so we took it. Agents write our code too, and two gaps
in our newest check had just been found by one agent reading another's work.
We kept the shape, one job each and all at once, and changed the jobs:

| Reviewer | Its one job |
| --- | --- |
| Ways round | Get something dangerous past the change |
| False alarms | Find honest work that the change would stop |
| Privacy | Find anything sent, stored or shown that our documents don't mention |
| Installer | Find anything done to your machine that you weren't told about first |

None of ours is called "security" either. It is too big for one job. A
reviewer told to check that everything is secure will tell you that
everything looks secure. One told to get a command past the guard comes back
with a command.

Their instructions are
[public](https://github.com/aiaiowe/sensor/tree/main/.claude/agents), and so
is [how we use them](https://github.com/aiaiowe/sensor/blob/main/docs/reviewing.md).

## Then we tested the reviewers

We gave them old changes of ours with faults that we already knew about, and
didn't tell them so. For privacy we had no old faults to use, so we planted
four.

| Reviewer | Known faults found |
| --- | --- |
| Ways round | 5 of 7 |
| False alarms | 2 of 7 |
| Privacy | 4 of 4, all planted |
| Installer | 1 of 1 |

Two out of seven is a bad score. The numbers are small, so don't read them as
rates, but they say one thing clearly: an AI reviewer that finds nothing has
not shown that there is nothing to find.

## The fault that wasn't on the list

The false alarm reviewer, the one with the bad score, also found something
that we didn't know about. It was in version 0.9.0, which we had signed and
were about to publish.

That version was the first to read a script before an agent runs it. It
refused to load [nvm](https://github.com/nvm-sh/nvm), which a lot of
JavaScript developers load every time they open a terminal. The cause was a
common way to tidy up. Here is a script that prints "hello", with the same
clean-up line as `config.guess`, a file that comes with many projects written
in C:

```
#!/bin/sh
tmp=
trap 'test -z "$tmp" || rm -fr "$tmp"' 0 1 2 13 15
echo hello
```

It says: if there is a temporary folder, delete it on the way out. There
isn't one, so nothing is deleted. Version 0.9.0 took the empty name to mean
the whole project folder:

```
 BLOCKED  COMMAND  rm -fr  (hello.sh line 3)
  AIAIOWE stopped this tool call. It did not run.
  Why:   Recursive delete of a home, system or whole
         project folder is blocked by AIAIOWE policy.
```

We had tested on 17,799 scripts from public projects and missed it, because
we had put them in a temporary folder. Our delete rule goes easy on
temporary folders. Run again from an ordinary one, nine harmless scripts were
refused.

Version 0.9.0 was never released. Its tag is still in the history, and it is
in our public list of
[faults found and fixed](https://github.com/aiaiowe/sensor/blob/main/docs/threat-model.md#7-found-and-fixed).

## The fix needed three goes

The obvious repair is to ignore empty names. The ways-round reviewer took
that apart, because a name that is empty on one line can be filled in on the
next. We wrote a second version and it broke that one too. Over three rounds
it came back with more than 20 ways past the fix and the code around it. One
of them kept the sensor busy for over 20 seconds.

The version we released, 0.9.1, excuses an empty name only if it understands
every place in the script that uses it. A value that exists only once the
script is running can still get past, and
[our list of what we miss](https://github.com/aiaiowe/sensor/blob/main/docs/detection.md#what-it-does-not-catch)
says so.

That is where one of our rules comes from: **if you change the code to answer
a review, review it again.** A fix opens holes as easily as the first version
did.

## What we do now

Reviewers think of things. Programs don't forget them. We use both on a
change to the rules:

1. **Real files, not our idea of them.** On every pull request, a
   [program](https://github.com/aiaiowe/sensor/blob/main/scripts/startup-files.sh)
   fetches nvm, oh-my-zsh, pyenv and a dozen other projects, sets up a home
   folder like a developer's, and checks how the sensor answers. The weak
   reviewer no longer has to remember that nvm exists.
2. **Every changed answer, listed.** Another
   [program](https://github.com/aiaiowe/sensor/tree/main/cmd/rulescompare)
   asks the old rules and the new ones the same questions and shows where
   they differ. It asks the old rules twice, so that we don't mistake noise
   for progress. We took that from the Microsoft article as well.
3. **Scripts we didn't tune on.** For version 0.11.0 we added 5,259 shell
   scripts from 22 projects that we had not used to tune the rules. Compared
   with the version before, four more drew a question and one more was
   refused. What set them off is in
   [our documents](https://github.com/aiaiowe/sensor/blob/main/docs/detection.md#scripts-that-a-command-runs).
4. **The real thing as referee.** For that version we also made thousands of
   small scripts with a harmless marker in them, ran them in real bash, zsh
   and dash, and checked that the sensor had seen each line that ran. This
   found faults that no reviewer had. It isn't in the public repository.
5. **The reviewers,** only those whose job the change touches. Each finding
   is fixed, written down as a known limit, or rejected with a reason.

The other two reviewers have earned their place as well. Before version
0.10.0, the privacy one saw that a refusal could repeat a password from a
project's settings file. The installer one saw that after a failed upgrade,
our record could say that a feature was on when it was off. Both were fixed
before anybody had that version.

## Version 0.13.0, warts and all

Version 0.13.0 went through four reviews, one after the other. Among other
things, it refuses a question or a description in which an agent copies a
notice from our sensor, so that nobody mistakes the agent's words for ours.

The first review came back with 20 findings. The best one was a false alarm.
Agents write a short description beside each command, and our new check
refused 16 of the 23 ordinary ones that the reviewer tried. One was "Check
whether AIAIOWE allows this host". We had built a guard against people
borrowing our name, and it wouldn't let anybody say it. That one passes now.

The reviewers didn't find everything. One of us was stopped while reading a
*public* key, which is the half that you are meant to give away. The rule
allowed only a short list of commands to do that, so we made the list longer.
Our first version of that could be tricked into opening the *private* key.
We tightened it, and two more reviews each found another way in. Those are
closed as well, and the common tricks are
[refused](https://github.com/aiaiowe/sensor/blob/main/docs/detection.md).

Then we measured. We wrote a set of cases that the authors of the checks had
not seen, and ran them on the published program:

| New check | Caught | False alarms |
| --- | --- | --- |
| Scripts that are mostly encoded text | 45 of 47 | 0 of 661 |
| The same, scrambled by an obfuscator | 0 of 4 | |
| Mails, and links that start another app | 57 of 60 | 0 of 61 |
| Copies of our own notices | 18 of 20 | 0 of 1,031 |
| The same, disguised or reworded | 4 of 12 | |

We made these cases up ourselves, so they are examples, not rates for real
attackers. In the third row, an older rule did ask about 2 of the 61 harmless
commands. And the zero is a real zero: that check doesn't see code scrambled
by an obfuscator, and real malware uses those tools. We shipped it anyway,
with
[that gap and the others we know of in this check](https://github.com/aiaiowe/sensor/blob/main/docs/detection.md#gaps-in-the-check-for-packed-scripts-and-why-we-left-them)
written down, why we left them, and what helps instead.

## What it doesn't do

- **It isn't cheap.** One reviewer reads and writes 120,000 to 160,000 tokens
  and takes 2 to 10 minutes.
- **We haven't repeated the first test.** We improved the instructions after those
  scores, so today's reviewers may do better. We haven't measured it.
- **It is AI checking AI.** Claude wrote the code and Claude reviews it, so
  they may share blind spots. That's another reason for the programs.
- **It isn't an outside review.** Nobody from outside has audited the sensor
  yet, and the first lines of
  [its README](https://github.com/aiaiowe/sensor#readme) say so.
- **It doesn't approve anything.** A person signs every merge, whatever the
  reviewers say.

## If your agents write code

1. Give each reviewer one job, and make at least one of them an attacker.
2. Don't tell it what you think is weak. See whether it finds that.
3. Test it on mistakes you have already made. You have some.
4. When it misses something, write a program that can't.

And if you publish an article about it, give security a line. People like us
will go looking.

*This post was drafted with Claude and edited by a human.*
