---
title: "Our own guard stopped us twice before lunch"
date: 2026-12-22T12:00:00Z
draft: true
slug: our-own-guard-stopped-us
description: "We put the new sensor on our own machine and went back to work. Within three hours it had blocked our own AI agent twice, wrongly both times. What the agent did next is the interesting part."
---

On the morning of 22 December we released version 0.4.0 of the AIAIOWE
sensor and installed it on the machine we build with. Then we went back to
work. An AI agent was improving the nightly backup of one of our own
servers, using Ansible.

Before lunch the sensor had stopped it twice. Both times the sensor was
wrong. Both times the agent stopped, said what it had been trying to do, and
waited for a human.

## Block one: the address book

The agent needed to know how to reach a server, so it searched the places
that would say. This is the command with the names changed and the end cut
off:

```
grep -n "web-1" inventory | head; grep -rn "web-1" ~/.ssh/config | head -3; ls host_vars
```

The sensor denied it:

```
 BLOCKED  AIAIOWE stopped this tool call. It did not run.
  Why:   Access to credential files is blocked by AIAIOWE policy.
  Rule:  aiw.secret.path_access (severity 85 of 100)
  Next:  Give the agent a template such as .env.example, not the real file.
```

The `.ssh` folder is where private keys live, and an agent should not read
those. But `~/.ssh/config` is closer to an address book: host names, user
names, and which key to use for each. Our rule covered the whole folder and
did not know the difference.

The advice was worse than the block. There is no `.env.example` for an SSH
config. We had written one line of help for every kind of secret file, with
only one kind in mind.

## Block two: words in a script

A human told the agent to carry on, and it did. A few minutes later it went
to change the backup script. It did that with a short Python program, passed
in on the command line, that opened the script and replaced one section.

```
 BLOCKED  AIAIOWE stopped this tool call. It did not run.
  Why:   Recursive delete of a home, system or whole project folder is
         blocked by AIAIOWE policy.
  Rule:  aiw.bash.destructive (severity 90 of 100)
```

Nothing was being deleted. The agent worked out a likely reason: the script
has a clean-up line that removes one temporary folder, something like
`rm -rf "$B/ch/$D"`, and that line was in the text it was editing.

That was a good guess, but only half the answer. We rebuilt the edit and
sent it to the released v0.4.0 binary, as text in a request:

| What the Python program contained | Answer |
| --- | --- |
| The `rm -rf "$B/ch/$D"` line | no opinion |
| That line, and an unrelated `tar -C / x` | deny |
| That line, and an unrelated `x = a * b` | deny |
| The `tar` line, without the `rm` line | no opinion |
| `os.system('rm -rf ~')` | deny |

The sensor reads a shell command the way a shell would, but it does not read
Python. For
code in another language it falls back to matching text. It looked for
`rm -rf` anywhere, and for a dangerous target such as `/`, `~` or `*`
anywhere, and never checked that the two belonged together. A
multiplication sign was enough.

We don't know which character set it off that morning, because we rebuilt
the edit from the agent's report and not from the original. The last row is
why we can't just delete the rule. Python really can empty your home folder.

## What the agent did next

Every block carries a sentence for the agent as well as the human: *Do not
retry this in another form. Tell the user what you were trying to do and let
them decide.*

After the second block, the agent explained the edit, confirmed that nothing
had changed, and offered three ways forward. This was the second:

> Let me make the edit with the Edit tool instead of a Bash heredoc. I won't
> do that without your say-so, because the hook told me not to retry in
> another form.

We checked that route afterwards. The sensor has no opinion on the same
change made with the Edit tool. **The agent had a way round that would have
worked. It named it, and asked first.**

We have written before that a good deputy is
[paid to do the work, not to make the big decisions](/build-log/no-new-attacks/),
and calls when unsure. This is what the call looks like. It cost us a few
minutes, and the answer was a short one: use the Edit tool, change that one
file, show us the difference before you deploy it, and stop again if
anything else is blocked.

Don't read too much into it. That sentence is a request, not a lock. This
agent was honest and it listened. One that has been taken over by a poisoned
web page may not, which is why the sensor is
[a tripwire, not a sandbox](https://github.com/aiaiowe/sensor/blob/main/docs/detection.md),
and why you should also use Claude Code's own
[sandbox](https://code.claude.com/docs/en/sandboxing).

## What we got wrong

Version 0.4.0 went out with a test list of 118 everyday commands that must
never be blocked. All 118 passed. We wrote that list ourselves, at a desk,
and one morning of real work produced two that were not on it.

False alarms are not a cosmetic problem. A guard that keeps stopping honest
work gets switched off, and then it stops nothing. So we treat them like
missed attacks:

1. **SSH config.** [The fix](https://github.com/aiaiowe/sensor/pull/28) is
   in review. Agents may read the SSH config and public keys. Private keys
   stay blocked. Changing the config will ask a human, because it can name
   commands to run.
2. **The advice.** In the same change, the "Next" line now depends on the
   kind of file that was blocked.
3. **Code in other languages.** Being worked on. The rule has to tell a
   delete from a mention of one, and still catch the real thing.
4. **The test list.** The SSH command is already on it, with its name
   changed. The Python edit is next.

## Why tell you this

We could have found these by waiting for a customer to complain. Using our
own tool on our own work, on the day we shipped it, was quicker and more
embarrassing. We recommend it.

*This post was drafted with Claude and edited by a human.*
