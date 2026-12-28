---
title: "We thought the agent was waiting for us. It was busy."
weight: 13
slug: live-view
description: "We built a live view of our AI agents for the terminal, in the spirit of htop. On its first real day it told us something that was not true."
---

Our sensor has a command that shows whether it works: `aiaiowe-sensor check`.
At the end it listed the last calls it had blocked. One of us ran it, looked
at the list, and asked why there was nothing recent on it.

<!--more-->

Nothing was broken. The list only held calls that were refused outright. If
the sensor had asked us about something and we had said yes, that wasn't on it,
and the list didn't say so. It was correct, and it was no help.

So `check` now lists what was blocked first, and then what raised an alert and
was not blocked, with what became of it. Then the same person asked for
something to leave open all day, like [k9s](https://k9scli.io/) or htop: every
Claude session, the log as it grows, the processes, the files being worked on.
In [Solarized](https://ethanschoonover.com/solarized/), and with opinions.

{{< film "live-view" "Demo video of the live view in a terminal" >}}

## One screen, six keys

```sh
aiaiowe-sensor watch
```

| Key | What you see |
| --- | --- |
| `1` | What was blocked, then alerts that were not, then your sessions |
| `2` | Each Claude session: what it is doing, and how often it was stopped |
| `3` | Every call the sensor checked, newest first |
| `4` | The files that Claude read or edited with its file tools |
| `5` | Each Claude process, and what it started |
| `6` | What the last 7 days cost, as an estimate, by session, model and day |

Enter opens the line you are on. `/` filters, `t` switches to the light theme, `q` quits.

The first opinion is the order. What was stopped comes first, because that is
what you came to look for.

The second is that it only watches. You can't approve anything here. The question
belongs in the session that asks it, next to the work it is about, and a
screen full of other people's questions is a good place to press the wrong key.

The third is that it uses no library for drawing on the screen. The sensor is
a security program with no third-party Go packages in it, and a prettier table
was not worth the first one.

## The agent that wasn't waiting

We put it on a real machine, with real sessions. One line said `ASKED YOU`,
which means that the session has stopped and needs a person. Our own agent
read the screen and passed it on: that one is waiting for you.

It wasn't. The human had said yes some time before, and the command was still running.

The view reads the sensor's log. When you say yes in Claude Code, nobody tells
the sensor at that moment. It finds out once the command has ended and the next
call comes in. For a command that takes a second, you would never notice. For
one that takes ten minutes, the screen says for ten minutes that you are
holding things up. A no is worse: it leaves no trace in the log at all.

A screen that cries "waiting" when nobody is waiting gets ignored, and then it is
ignored on the day it is right. So the view now also looks at the list of
processes. If the command it asked about is there, the session is `running`:

![The live view in a terminal, with made-up projects. Three calls are blocked: a deletion of the home folder, a command that holds a secret and is hidden, and a read of the AWS credentials file. Two raised an alert: terraform apply, marked "asked", and a call to an unknown server, marked "you said yes". Below them are three Claude sessions. The one called platform is "running", the other two are "working".](/img/live-view-running.png)

Look at `terraform apply`. The log still says `asked`, because that is all the
log knows. The session below it says `running`, because we went and looked.
After a no, the word `ASKED YOU` can stay for a minute or two, and longer if
Claude then stops. That is in
[the guide](https://github.com/aiaiowe/sensor/blob/main/docs/watch.md), with
the other things it can't see.

## The prompt in the process list

Claude Code can be started with a prompt on its command line. Everything on a
command line shows up in the process list, so our first version of screen 5
would have shown that prompt to anyone looking over your shoulder.

One of [our reviewers](/build-log/six-reviewers/), an AI agent that does
nothing but look for leaks, found it before we had installed the view anywhere.
Now screen 5 shows the options of Claude Code that it knows, and `(text hidden)`
for the rest. An option that is new to it is hidden too. We would rather hide
too much.

Commands are treated the same way. One that tripped a rule about secrets is
hidden whole, as in the picture. Passwords in the usual forms are hidden in the
others. One in an unusual form would show, so look before you share your screen.

## Why `v` doesn't open vim

The next request came soon: on the list of files, press `v` to view one.

The easy way is to start `less` or `vim`. We didn't, because an editor can take
settings from the file it opens. In 2019 that went wrong in Vim, and
[opening a prepared file could be enough to run a command](https://nvd.nist.gov/vuln/detail/CVE-2019-12735).
It was fixed long ago. But these are files that an agent has just written, and
looking at them should never do anything.

So the viewer is our own, in about 150 lines. It shows the text with line numbers and
keeps up while Claude edits the file. Characters that are made to be invisible
are spelled out. It doesn't open files such as `.env`, shows secrets in the
forms we know as `(secret)`, and stops after 2 MB.

## What it costs

Screen 6 was the last to arrive. It lists sessions by estimated cost, the dearest
first, and Enter says roughly what the money went on. The amounts are Claude
Code's own estimate, and the screen says so on top: not a bill, least of all on a
subscription. The split over what Claude read and wrote is our own approximation,
from the price ratios of the models. It shows project names next to amounts, so
look before you share that one too.

It has another way of showing the total. We leave it to you to find.

## And then it needed music

That other way comes with a tune. Once it was in the film, one of us wanted it in the
real program too, and was right:

{{< sound "pump-tune" "Seventy seconds of square waves, as the program plays them. There are no words." >}}

There is no recording inside the sensor. The tune is ours, written down as notes in
the source code, and the program works out the sound when it needs it.

It still uses no library. The player is the one that comes with your system,
such as `afplay` on a Mac. We start it from a fixed path, and it gets none of the
tokens that may be in your environment. That is a lot of care for a joke.
But a security tool that starts another program should be able to say which one,
and why, and [the guide](https://github.com/aiaiowe/sensor/blob/main/docs/watch.md)
does.

It is silent over SSH, because the sound would come out in another room. `m` turns it off.

## What it doesn't do

* **It can't see everything.** Files that a command touches aren't on the
  list, and neither are Claude Code's own questions. Sessions in the cloud or on
  another machine aren't there.
* **It sends nothing to another machine.** It reads the log on yours, and asks your
  own sensor for its version.
* **It doesn't work on Windows.** Mac and Linux only.

It comes with the sensor from version 0.16.0. If you have that,
you have it already.

## What we learned

1. **Correct is not the same as useful.** The old list was right, and it made one
   of us wonder whether the sensor was asleep.
2. **Say what you know, not what you guess.** "Asked, and no yes seen" is
   true. "Waiting for you" was a guess.
3. **Watch it with real work.** Our made-up sessions all answered at once. Real
   commands take their time, and that is where the mistake was.

*The projects, sessions, processes and costs in the picture and the film are made up. The program
is the real one, and so are the sensor's answers. No command was run: what the
picture calls `running` is a stand-in that only sleeps. This post was drafted with Claude and edited by a human.*

{{< transcript "live-view" >}}
