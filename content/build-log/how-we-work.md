---
title: "We went to bed. The agents kept arguing."
weight: 15
slug: how-we-work
description: "How one release of our sensor was built: four agents wrote it, four more tried to break it, programs checked what programs can check, and a person came back in the morning to decide. What we think good looks like, and where it still falls short."
---

One evening our AI agents had four new checks for our sensor, each built by a
different agent, and none of them reviewed together. We went to bed.

By morning the four had been joined into one version, torn apart by four other
agents, repaired, and torn apart again. Then the work had stopped. There was one question waiting, with
three possible answers.

Nothing had been released, because agents can't do that here. It takes a
hardware key, and a person to touch it, and that person was asleep.

This post follows that version, [0.19.0](https://github.com/aiaiowe/sensor/releases/tag/v0.19.0),
from the idea to the download. It is what we think good looks like when agents
write the code. It is also a list of what went wrong, because some of it did.

## The whole thing on one page

![A flow chart, from top to bottom. A person decides what to build. Four agents build, side by side. A fifth joins the pieces. Programs check the result, then four reviewers read it, and their findings go back to the agents who built it. When that is done, the agent asks and a person answers. The new version judges old calls again. A person signs, with tests first. Two machines build it, and the bytes must match. Then it is published.](/img/how-we-work.svg)

The filled boxes are a person. There are three of them, and nothing gets from
the top to the bottom without passing through all three.

## 1. A person says what, and why

The work began the afternoon before, with a question from one of us: is there a
public collection of attacks that we could test ourselves against? There are
several. We ran them, and they showed us what we were missing.

That became four pieces of work: keys inside a `git push`, packages that an
agent adds to a project's files, commands that came from a web page and not from
you, and a pile of smaller gaps.

## 2. Four agents build, side by side

Each piece got its own agent, its own copy of the code and its own notes. Nobody
had to wait for anybody else. Each one had to hand over the same
things: the code, a test for every fault it fixed, the text for the guide, a
list of what it knows it misses, and **a list of what it did not check**.

We would keep the last one if we had to drop all the others. An agent that
says "all tests pass" is telling you about its tests. An agent that says "I
have not run this on a Mac" is telling you where to look.

A fifth agent joined the four pieces and settled where they disagreed. The
result changed 113 files and added about 19,500 lines, of which some 4,500 are
Go tests.

## 3. Programs check what programs can check

No opinions yet. These either pass or they don't:

| Check | The question it answers |
| --- | --- |
| The tests | Is every attack we know still caught, and is ordinary work left alone? |
| [Old rules against new](https://github.com/aiaiowe/sensor/tree/main/cmd/rulescompare) | Which answers changed, and did any get weaker? |
| [Other people's start-up files](https://github.com/aiaiowe/sensor/blob/main/scripts/startup-files.sh) | Does it trip over a real developer's home folder? |
| Public attack collections | Do we catch more, and do we interrupt more? We count both |
| The race detector | Do two things at once ever step on each other? |
| Install, upgrade, roll back | Does the installer do what it says, and can you undo it? |
| Secret scan | Did we leave a key in our own code? |

On 747 test commands, not one answer was weaker than in the
version before.

The new push check got a test of its own. We judged 37,806 pushes from the
history of 20 public projects. It asked about 23 of them and refused none. In
three more projects, where test keys are the whole point, it spoke up more often.
[The guide has both counts](https://github.com/aiaiowe/sensor/blob/main/docs/push-secrets.md).

## 4. Four reviewers try to break it

Then the arguing starts. We have
[written about the reviewers before](/build-log/six-reviewers/). There are four,
and each has one job: get something dangerous past the change, find honest work
that it stops, find what it stores or shows, and find what it does to your
machine without telling you.

They get the change and the version it is built on. They don't get a summary,
and they aren't told what we are worried about.

The first round came back with 22 points, many of them holding more than one
fault. One from each reviewer:

- **Ways round.** A branch that was only another name for another branch could
  be pushed without the check looking inside.
- **False alarms.** A test that made a pretend home folder, with pretend
  credentials in it, was refused as if it were the real one.
- **Privacy.** A question about a package quoted the line from the file. If that
  line held a password, the question showed the password.
- **Installer.** With one setting switched off, the installer's list still
  promised checks that would not run.

All four were fixed that night. Nobody outside ever had them.

Findings go back to the agent that built the piece, because it knows the
code. Each one ends as fixed, written down as a limit, or rejected with a reason.
And **if you change the code to answer a review, it gets reviewed again.** So the
fixes went back to be read. That gave us another 20 points.

You can see the problem. Every fix is new code, and new code has faults, so this
could go on until the sun burns out. The second round came with a rule to end it:

> a quiet answer may rest only on an exact form from a short list

In other words, stop being clever. If the sensor doesn't fully recognise
something, it asks you. A rule that simple can be checked with tests, so there
was no third round.

## 5. Then they stop, and ask

This is the part that people get wrong in both directions. An agent that asks
about everything is a very expensive way of typing "yes". An agent that asks
about nothing will one day do something you can't take back.

Our agents have
[a written list](https://github.com/aiaiowe/sensor/blob/main/AGENTS.md) of when
to stop. The short version:

1. One of our own guards blocks them, even if it is plainly a false alarm.
2. They find a way round a rule.
3. The step can't be undone, or other people will see it.
4. The change makes a protection weaker.
5. The person using the sensor would be surprised.

Everything else they decide themselves, and tell us what they did.

Here is a morning from the version after this one. One of our own rules had
refused a test command, so the agent stopped and asked. The grey blocks are ours,
over private details.

![A message from the agents, with parts covered. It says: One job finished overnight. The next sensor version, v0.20.0, is still paused until you answer the card below. The card asks: Run the refused test command for v0.20.0? It lists what the yes would cover, and offers three answers, each with a gain and a cost. A, yes, for v0.20.0 only, is recommended. B is yes, without the newer git. C is no, keep it stopped.](/img/overnight-question.png)

A good question can be answered in a minute. It says what we would be agreeing
to, what each answer costs, and which one the agent would pick. The question about
0.19.0 asked us to accept the known gaps in the new version, which
[the guides](https://github.com/aiaiowe/sensor/tree/main/docs) name. The choices
were to approve it, to approve only a part, or to hold the release and close more
gaps first. Under the details was this line:

> Not tested: a Mac. Your signing paste runs the tests there before the first
> signature.

Remember that line.

## 6. It sits our old exams

Before we sign, the new version judges our own past. The sensor keeps a record of
every call that it checked, and
[one command](https://github.com/aiaiowe/sensor/blob/main/docs/tuning.md) puts
those calls to the new rules. Nothing runs again. It only prints where the answer
would now be different.

We had 1,995 calls on file. None got a weaker answer. Twelve got a stricter one,
all from the new push check, and we looked into those before going on.

It runs on our own computer, in our own terminal, because the output is a list of
everything we have been doing.

## 7. A person signs, or doesn't

We pasted one command. It checks that the code is exactly what was tested, and
runs all the tests once more. Only then does it ask for the key: a PIN, and a
finger on a small piece of metal.

It never got that far. Two tests failed, on the Mac.

One was the test's own fault. Macs treat `Key.pem` and `key.pem` as the same
file, and the test didn't expect that. The other was real. The Mac had a newer
git than our cloud machines, and newer versions read one rare pattern in
`.gitignore` more narrowly. The sensor could have believed that git was leaving a
key file out when git was about to send it.

Nothing had been signed and nothing was public. The agents fixed both, ran
everything against the old git and the new one, and about half an hour later there was a
new command to paste. That one went through.

So the fault was in the one place that the agent had said it hadn't looked.
That is why we ask for the list.

## 8. Two machines have to agree

A signed tag starts the public build. GitHub builds every file, and then our own
computer builds them again from the same commit. If a single byte differs, there
is no release. If they match, the hardware key signs the list of checksums.
[We have described that part in detail](/build-log/two-signatures/), and
[you can check it yourself](/check/).

No agent holds a key that can release anything. If one of them is tricked, or
simply wrong, the worst it can do is hand us something bad and ask us to sign it.
That is still bad. It is why the seven steps before this one exist.

## What good looks like

If you want to hold your own setup against ours, this is the list:

| Good looks like | You can tell because |
| --- | --- |
| A person decides what is built | You can name who, and when |
| Builders don't review their own work | The reviewers start with no history and no hints |
| Every reviewer has one job | One of them does nothing but attack |
| Anything a program can check, a program checks | It would catch the fault with nobody thinking of it |
| New is compared with old | You can list every answer that changed |
| "Not checked" is part of the handover | The list is never empty |
| Agents know when to stop | It is written down, and it includes "when you are sure it's a false alarm" |
| Tests run once more where you sign | They have stopped a release at least once |
| No agent can publish | Take every key an agent holds, and you still can't ship |

## What isn't good yet

- **We are the slow part.** The agents worked for about five hours that night.
  Then the finished version waited seven for somebody to wake up. Another time, in
  the picture above, our own rules refused a command that an agent needed for testing. It was fairly
  sure that this was a false alarm. It stopped anyway, as it should, and waited more than
  fourteen hours for a yes.
- **The Mac came last.** The tests should have met a Mac, or at least a Mac's
  git, long before anybody reached for a key.
- **It is Claude checking Claude.** The builders and the reviewers may share the
  same blind spots. That is why so much of this is programs, and why the last test
  is our own history.
- **One person signs.** A second human would be better. We don't have one yet.
- **It costs.** One reviewer uses
  [120,000 to 160,000 tokens](https://github.com/aiaiowe/sensor/blob/main/docs/reviewing.md),
  so a round of all four is around half a million.
- **Some of it happens out of sight.** Our repository is public, so work that
  touches an open hole is done in private. You see it when it is signed, not
  before.
- **It doesn't make the code right.** We published 26 versions in the first
  eight days, and some were there to repair the one before.
  [Nobody from outside has audited us](https://github.com/aiaiowe/sensor#readme).

## Start with one evening

You don't need all of this. If your agents write code, try these tonight:

1. Write down five things that your agent must stop and ask about.
2. Give it a job that can be undone, and ask for a list of what it did not check.
3. Give the result to a second agent with one instruction: break this.
4. Keep the key yourself.

Then go to bed. It'll have a question for you in the morning.

*This post was drafted with Claude and edited by a human.*
