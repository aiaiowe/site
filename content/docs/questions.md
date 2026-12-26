---
title: "Hard questions"
weight: 80
group: how
state: now
description: "What if you're hacked? What if you change the software? What if you disappear? Straight answers."
---

## Trusting us

### How can you show me a dashboard if you can't see my work?

A dashboard needs counts, not contents. "12 calls stopped, 3 new hosts, this much
spent" needs no commands and no host names. Your sensor does the reading and
sends us the score. [See one record, line by line](/docs/what-we-receive/).

### What if you are hacked?

The thief gets what we have: figures, fingerprints that need your key to mean
anything, public keys, and any policy you wrote. Not your prompts, code or
commands, because they were never there. Nor can they push rules to your sensors
without your admins' passkeys, once you have [pinned your admins](/docs/passkeys/#what-if-somebody-breaks-into-aiaiowe).

### What if a court orders you to hand over my data?

We can only hand over what we have, and that is the same short list.

### Couldn't you change the sensor so that it sends more?

We could write such a version. We couldn't make you run it, and it would be hard
to hide:

1. The sensor never upgrades itself. You install each version.
2. The [code is open](https://github.com/aiaiowe/sensor), and anyone can rebuild
   a release and compare it with ours, byte for byte.
3. A release needs a signature from a hardware key that a person holds. Our build
   system can't make one.
4. Every result and usage figure is written to a file on your machine before it
   is sent, so you can look.

It is still trust, but trust you can check. If you want to check a release before
you install it,
[here is how](https://github.com/aiaiowe/sensor/blob/main/docs/quickstart.md#verify-by-hand).

### Who watches the sensor?

You do. It is a program that sees everything your agent does, so you should be
suspicious of it. That is why the code is open, why it uses nothing but
Go's standard library, and why our
[list of known weaknesses](https://github.com/aiaiowe/sensor/blob/main/docs/threat-model.md)
is public.

### What if you disappear?

The sensor carries on. It needs nothing from us to check a command. The threat
list would stop getting newer, and the dashboard would go. Your log is on your
machine, and the tools to check it are open source.

### Has anyone outside checked all this?

Not yet. There has been no penetration test and no outside review of the
cryptography. The penetration test is planned before any customer uses the hosted service.

## Living with it

### Does it slow Claude down?

Not so that you'd notice. A check takes around a thousandth of a second, on your
own machine.

### What happens if the sensor stops?

Claude Code refuses shell, web and MCP calls until it is back. Reading and
editing files carries on. The gap is written down.

### Can the agent switch it off?

It is not allowed to: commands that stop the sensor or change its settings are
blocked, and the program belongs to the administrator. But the sensor runs as
you, and so does the agent. A script that gets past the rules has your rights.
We treat that as a real limit, not a solved problem.

### So does it catch everything?

No, and be careful with anyone who says theirs does. It reads what an agent is
about to run. It can't see what a script does once it has started, or a value
that is only known later. Use Claude Code's own sandbox as well, from sensor
version 0.13.1 (before that, the sandbox cuts the sensor off), and keep
backups. [What it misses](https://github.com/aiaiowe/sensor/blob/main/docs/detection.md#what-it-does-not-catch).

### Does it work with the Claude desktop app?

The Code tab running on your computer follows the same settings as the terminal,
and so do Cowork tasks that run on your computer. Tasks in Anthropic's cloud
don't. That includes new Cowork tasks on Pro, Max and Ultra.

### Can I use it with something other than Claude Code?

Not today.

## At work

### Can my employer read my prompts through this?

Not through our dashboard. It has no prompts, no commands and no developers' names in
it.

Your employer may have other ways. The full log is on the machine you work on,
in plain text, and if they manage that machine they may be able to read it. They
can also have alerts sent to their own security system, and choose to include
your user name. Ask them. It is a fair question.

### Can the dashboard tell who I am?

It has a fingerprint in place of your user name, so it can count people and not
name them. In a team of two, that is not much of a disguise, and we won't pretend
that it is.

### Are you certified? Does this make us compliant?

No, and no. We hold no certificates. We show how our own controls map to ISO
27001, NIST and Cyber Essentials, gaps included, in the [trust center](/trust/).
A tool can give your auditor evidence. It can't make you compliant.

### Can I sign up today?

You can [install the sensor](/docs/install/) today. It is free, and it works
without an account. The dashboard and team policies work, but we are still their
only customer. They will open later.
