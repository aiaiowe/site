---
title: "The newest version was the bad one"
weight: 14
slug: newest-was-the-bad-one
description: "Somebody hid a backdoor in anacron, a small Linux job scheduler. We taught our sensor to question old Dockerfiles and backdoored packages. Then our own four reviewers read the change, and the fixes, and the fixes to the fixes."
---

Google's security team
[found a backdoor in anacron](https://www.openwall.com/lists/oss-security/2026/12/24/12),
a small Linux program that runs scheduled jobs on machines that aren't always
switched on. It arrived inside a bug fix, in new code for checking file
hashes, and it hid its own job from the log.

It had been in Debian's development releases
[for about a year](https://www.tenable.com/blog/cve-2026-159651-frequently-asked-questions-about-the-anacron-supply-chain-backdoor),
and it came with the Ubuntu 26.10 desktop. Debian's stable releases, 12 and 13,
[never had it](https://security-tracker.debian.org/tracker/CVE-2026-159651).
Their anacron was too old.

One of us read the report and asked two questions. Can the sensor tell when an
agent is about to install something like that? And when an agent writes a
Dockerfile, the recipe for a container, shouldn't it have to say why it isn't
using the latest versions?

The first was a good question. The second was a good question with a trap in
it, because for that year the latest anacron was the one with the backdoor.

## We measured before we built

We took the public Dockerfiles of 59 well-known projects. In 358 of them we found
one of 12 common base images, such as `ubuntu` or `python`, with a
version written out. Then we counted how often each rule would have spoken up:

| Rule | Would fire on |
| --- | --- |
| The base image is not the newest release | 243 of 358 files (68%) |
| The base image is out of support | 50 of 358 files (14%) |

A guard that objects to two files in three trains people to click yes. So we
dropped "not the newest" and kept "out of support". An image that no longer
gets free security fixes is a reason that anybody can check.

These are files from well-known projects, some of them old templates. The ones
your agent writes may score differently.

## What the check does

| The agent writes | The sensor | You |
| --- | --- | --- |
| A package that our threat feed lists as bad | Asks at once, or refuses it | Decide, if it asks |
| A base image that is out of support | Sends it back to the agent and names a supported release | See a notice |
| The same image again | Asks, and shows the agent's reason | Decide, and a yes goes in your log |

The agent has to argue its case first, in a comment above the line, such as
`# keep ubuntu:20.04: the vendor driver needs it`. You are asked only if it
insists. A bad package skips that step: if something is steering the agent,
you should hear about it before the agent has had time to think of a reason.

When the agent keeps an old image, this is what you see:

```term
\e[1;30;43m CHECK THIS \e[0m Old base image:  ubuntu:20.04
  It gets no more security fixes. Supported: ubuntu:26.04.
  Claude's reason, in its own words: "the vendor's driver supports nothing newer"
  Yes: use it, here and in later Dockerfiles of this session. No: stop.
  \e[2mTurn off: add "old_images_off": true under "rules" in ~/.aiaiowe/sensor.json, then restart the sensor\e[0m
```

## The cure looked like the disease

The report gives the bad versions of anacron as 2.3-46 to 2.3-53. The obvious
check is to refuse everything in that range.

Ubuntu's repaired package is numbered `2.3-50ubuntu1.1`. By Debian's own rules
for ordering versions, that is inside the range. A range check would have
stopped people from installing the fix.

So the sensor compares with a list of exact bad versions, and never with a
range. We write that list by hand. The public records for this backdoor also
name some clean versions as affected, so copying them automatically would have
raised false alarms.

If an agent asks for the bad version by its number, you see this:

```term
\e[1;37;41m CHECK THIS \e[0m PACKAGE  \e[1;31manacron 2.3-50ubuntu1 (repaired in 2.3-50ubuntu1.1)\e[0m
  \e[1mOn the known-bad list. AIAIOWE wants you to decide on this tool call.\e[0m
  \e[2mWhy:  \e[0m Somebody hid a backdoor in this version of a Linux package.
  \e[2mNext: \e[0m Yes: install it anyway. No: stop, and ask Claude for a repaired version or none.
```

Our own findings reach the free feed 72 hours after we sign them, and the
anacron entry is one of those. If you read this right after we published it,
the entry may not have reached you yet. The list of old base images is there
already.

## Then the reviewers read it

Our tests passed. Then the change went to
[the four AI reviewers](/build-log/six-reviewers/) that we wrote about before,
each with one job: get past it, find honest work that it stops, find what it
stores or sends, and find what it does to your machine without saying so.

They came back with more than twenty findings. (We lost the exact count. One of
our agents wrote down 23, and its notes list 21.) None was rejected. Each one
was fixed or written down as a limit.

We have a rule: if you change the code to answer a review, review it again. So
they read the fixes. Then they read the fixes to the fixes.

| Round | Findings |
| --- | --- |
| 1 | more than 20 |
| 2 | 22 |
| 3 | 24 |
| 4 | 16 |

If you only look at the count, three rounds of work got us nowhere. The count
is the wrong thing to look at. These are some of the findings behind it, all
fixed:

- **It put words in the wrong mouth.** The question shows the agent's reason,
  taken from the comment in the file. If a person had written that comment, the
  sensor still said that it came from the agent. In the fourth round, another
  reviewer found that an agent could word its reason so that it seemed to come
  from us.
- **It stopped people for talking.** A commit message that mentioned installing
  a package counted as installing it.
- **It could stop a build for good.** In a GitHub Action there is nobody to
  answer a question, so an old image ended the run every time.
- **It promised too much.** The question said that a yes would count for the
  rest of the session. That isn't always so, for example if the sensor
  restarts, and now
  [the guide](https://github.com/aiaiowe/sensor/blob/main/docs/dockerfiles.md)
  says when it asks again.
- **It was slow, three rounds running.** One reviewer found a file of 194 KB
  that kept the sensor busy for 9.5 seconds. We fixed it. In the next round, an
  edit of 4 KB took 18.7 seconds. We fixed that. In the last round, 64,000
  spellings of the same image took 12.6.

After those four rounds, and before anybody had the new version, the whole
release was reviewed once more. Two of the reviewers met the same fault.

If your list of packages is out of date, `apt-get install` can still fetch the
bad version. So the sensor sends the command back and tells the agent to fetch
the list first. You were told that there was nothing for you to do. But if the
agent simply sent the same command again, it ran, with no question and no
notice. A package that we know to have a backdoor could go in, straight after
we had told you not to worry.

Now you are asked the second time, and where nobody can answer, the command is
refused. There is
[a test](https://github.com/aiaiowe/sensor/blob/main/internal/server/challenges_test.go)
for it, called `TestStaleListIsNeverSilent`.

## We let Docker mark our homework

To judge a Dockerfile, the sensor has to read it the way Docker does. If the
two disagree about where an instruction ends, the sensor can approve one thing
while Docker builds another.

The reviewers found that they did disagree. In one case, a stray quote made our
reader take the next line for harmless text and skip it. Docker would have run
it.

A reviewer can think of ten odd files. A program can make a million. So we
generated random Dockerfiles from the pieces that cause trouble, such as quotes
and joined lines. We gave each one to our reader and to the one in
[BuildKit](https://github.com/moby/buildkit), which `docker build` uses, and
compared the instructions that they found.

| | Files compared | Read differently |
| --- | --- | --- |
| Before the fixes | 1,253,082 | 137,441 |
| After the fixes | 1,252,468 | 0 |

The files were made to be nasty, so this doesn't tell you how often a real
Dockerfile would have been misread. And the zero is for our run, not for ever.
A reviewer made its own 1.39 million files and found three that were still read
differently. All three were harmless.

The comparison isn't in our public repository, because it needs BuildKit and
the sensor is built without other people's code. The cases that it found are
there, as
[ordinary tests](https://github.com/aiaiowe/sensor/blob/main/internal/dockerfile/dockerfile_test.go).

## The false alarm count

Before the release, we ran the check on 1,231 Dockerfiles from the same 59
projects.

- 71 files, in 14 projects, name an image that is out of support.
- 2 files, both in one project, install `num2words`. Two versions of that Python
  package are on our threat feed.
- The rest draw no question about images or packages.

## What it doesn't do

- **It can't see a backdoor that nobody has reported.** Anacron's was there for
  about a year. This check would have said nothing until the report came out.
- **It misses a package that another package brings along.** Installing a whole
  desktop can bring anacron with it, and the command never says "anacron".
- **It doesn't look at what is already on your machine.** We thought about it
  and decided that going through your installed software was further than you
  had asked us to go.
- **It reads only what the agent writes with its editing tools.** A Dockerfile
  that you wrote, that came with a clone, or that a shell command wrote is not
  checked.
- **It doesn't question every old version.** An older image that still gets
  fixes passes.
- **It is a small check.** We searched Ubuntu's, Debian's and Alpine's
  security records for backdoored packages since 2024 and found two real cases:
  xz and anacron.

The full list is in
[the guide](https://github.com/aiaiowe/sensor/blob/main/docs/dockerfiles.md#what-it-does-not-catch-or-gets-wrong).

## If your agents write Dockerfiles

1. Ask why a version is old before you ask for the newest.
2. Look up when your base images stop getting fixes.
   [endoflife.date](https://endoflife.date/) lists the dates.
3. Block exact bad versions. A range can catch the repair as well.
4. If your tool reads a file that another program also reads, compare the two
   on random files.
5. Run a new rule on other people's files before you run it on your own team.

The check is in our sensor from version 0.14.0 on.
[Install it](/docs/install/), or
[upgrade](/docs/upgrade-and-remove/) and then restart your open Claude Code
sessions.

*This post was drafted with Claude and edited by a human.*
