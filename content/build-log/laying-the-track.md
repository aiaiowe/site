---
title: "Laying the track in front of the train"
weight: 10
slug: laying-the-track
description: "Our own AI agent asked us to paste a wall of percent signs into a terminal and trust it. A human said no. Here is how we work, explained with a toy train, a dog and a penguin."
---

One of our AI agents wanted us to send an email. It had written a good one,
but it had no mail account to send it from. So it gave us a command to paste
into a terminal, and said the email would open, filled in and ready to go.

The command looked like this. We have swapped the email for one about lunch:

```
open 'mailto:someone@example.com?subject=Lunch%20on%20Friday
&body=Hello%2C%0D%0A%0D%0AAre%20you%20free%20for%20lunch%20o
n%20Friday%3F%20I%27ll%20bring%20the%20cheese.%0D%0A%0D%0ATh
ank%20you'
```

The human reading it wrote back: "you want me to what now".

The real one was much longer. It was also harmless. It was the email, with
every space and comma turned into a percent sign and a number, which is how a
[mailto link](https://www.rfc-editor.org/rfc/rfc6068) carries text. But you
could not see that by looking, and people get robbed this way. Microsoft calls the trick
[ClickFix](https://www.microsoft.com/en-us/security/blog/2025/08/21/think-before-you-clickfix-analyzing-the-clickfix-social-engineering-technique/):
a page gives you a command to paste, often scrambled so that you can't read
it, and you attack your own computer for them.

The agent took it well:

> Ha, fair cop. A security company asked you to paste a wall of percent signs
> into Terminal and trust it.

Then it gave us the email as plain text, to copy and send ourselves. It could
have done that the first time.

## A name we didn't expect

This post was already out when one of us read the first lines of the mailto
standard. We had no idea. One of its three authors is
[Jamie Zawinski](https://en.wikipedia.org/wiki/Jamie_Zawinski), who worked on
the early Netscape browser and its mail reader. The standard gives his
address as the DNA Lounge, a San Francisco nightclub that he bought.

He is also the Zawinski of
[Zawinski's Law](https://jargon.dr0.ch/Z/Zawinskis-Law.html): "Every program
attempts to expand until it can read mail." Our agent had got as far as
writing it. There is a long interview with him in
[Coders at Work](https://codersatwork.com/jamie-zawinski), and he keeps his
opinions at [jwz.org](https://www.jwz.org/blog/). There are plenty.

We also mixed him up with
[Michał Zalewski](https://en.wikipedia.org/wiki/Micha%C5%82_Zalewski), a
different person, who wrote
[Silence on the Wire](https://nostarch.com/silence.htm) and
[The Tangled Web](https://www.nostarch.com/tangledweb). The second is about how
strangely browsers behave, and its second chapter is called "It Starts with a
URL".

## Our sensor did not catch it

[Our sensor](https://github.com/aiaiowe/sensor) checks what an agent is about
to do. If the agent itself decodes hidden text and runs it, there is
[a rule for that](https://github.com/aiaiowe/sensor/blob/main/docs/detection.md),
and the answer is no.

This agent wasn't going to run anything. It asked a human to. The sensor
didn't read what an agent says to you, so it had nothing to check. A person
caught this one, by reading before pasting.

**Update:** now it does. From version 0.12.0, when Claude Code finishes a reply,
the sensor looks at the commands and links in it. If you could not read one of
them, the reply goes back to the agent once, to write out what it says and what
it does. If the second try is no better, you get a warning.
[How it works, and its limits](https://github.com/aiaiowe/sensor/blob/main/docs/replies.md).

It would not have caught this one. That happened in a cloud chat, and the sensor
only works where it is installed. In a terminal, you will also have seen the
first reply by the time it is sent back. So keep reading before you paste. And
when we tried it on a real agent,
[something else went wrong](/build-log/explained-after-running/).

## The dog on the train

There is a chase at the end of *The Wrong Trousers*, the Wallace and Gromit
film from 1993. A penguin is getting away with a stolen diamond, on a toy
train. Gromit is on the train behind, and he is running out of rails. So he
grabs a box of spare track and lays it in front of himself, piece by piece,
at full speed.

That is the most accurate picture we have of how we work.

The train is AI agents. It is already moving, and nobody is going to stop it
while the rest of us finish a five-year plan for the railway. We are on it
too: agents write our code. So we lay the next piece of track,
ride over it, and find out quickly whether we put it down straight.

Some of it was not straight. Our sensor
[stopped honest work twice before lunch](/build-log/our-own-guard-stopped-us/),
so we fixed the rules. We locked ourselves out of our own dashboard, so we
changed how you sign in. We
[tried to delete our own home folder](/build-log/we-tried-to-delete-our-home-folder/),
found a way past our own guard, and closed it.

## We have seen this field before

Laying track at speed is only sensible if somebody knows the ground. One of
us has worked in this industry for more than 30 years. That doesn't make us
right about everything, but it does mean we recognise a lot of the land
mines, because people trod on them first:

| The old mine | The agent walking up to it |
| --- | --- |
| Running a script straight off the internet | Pipes a download into a shell, because the README said to |
| Leaving the keys where any program can read them | Opens the credentials file to see why the login fails |
| A trusted helper doing a stranger's bidding | Follows an instruction that somebody hid in a web page |
| Pasting a command you can't read | Hands you one, and tells you it takes 30 seconds |

Agents walk straight at these. They aren't stupid or wicked. They are quick,
they are keen to finish, and they have never had to clear up afterwards.

We have, so we stand at the edge of the field and yell "stop".

## So that is the strategy

1. **Ride our own train.** Our agents work under our own rules, so a bad
   rule usually trips us first.
2. **Lay the next piece, not the whole railway.** When a rule gets it
   wrong, we fix it and put that case in the tests.
3. **Start with the old mines.** The agents are new.
   [The attacks mostly aren't](/build-log/no-new-attacks/).
4. **Yell early.** "Stop" is cheap before a command runs, and expensive after.
5. **Keep a human who can say no.** This time, that was the part that worked.

## One you can use now

If an agent hands you a command you can't read, don't paste it. Send this
back:

> Tell me in plain words what this does. Then give it to me again in a form I
> can read.

An honest agent can do both in a few seconds. If the answer still doesn't
make sense, the answer is no.

As for the chase, the penguin ends up in a milk bottle. The dog catches him.

*This post was drafted with Claude and edited by a human.*
