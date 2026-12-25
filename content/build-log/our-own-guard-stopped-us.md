---
title: "Our own guard stopped us twice before lunch"
weight: 6
slug: our-own-guard-stopped-us
description: "We put the new sensor on our own machine and went back to work. Within three hours it had blocked our own AI agent twice, wrongly both times. Then we locked ourselves out of our own dashboard."
---

We released version 0.4.0 of the AIAIOWE sensor and installed it on the
machine we build with. Then we went back to work. An AI agent was improving
the nightly backup of one of our own servers, using Ansible.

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

```term
\e[1;37;41m BLOCKED \e[0m \e[1mAIAIOWE stopped this tool call. It did not run.\e[0m
  \e[2mWhy:  \e[0m Access to credential files is blocked by AIAIOWE policy.
  \e[2mRule: \e[0m \e[1;31maiw.secret.path_access\e[0m \e[2m(severity 85 of 100)\e[0m
  \e[2mNext: \e[0m Give the agent a template such as .env.example, not the real file.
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

```term
\e[1;37;41m BLOCKED \e[0m \e[1mAIAIOWE stopped this tool call. It did not run.\e[0m
  \e[2mWhy:  \e[0m Recursive delete of a home, system or whole project folder is
         blocked by AIAIOWE policy.
  \e[2mRule: \e[0m \e[1;31maiw.bash.destructive\e[0m \e[2m(severity 90 of 100)\e[0m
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

We don't know which character set it off, because we rebuilt the edit
from the agent's report and not from the original. The last row is why we
can't just delete the rule. Python really can empty your home folder.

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

## Then we locked ourselves out

The sensor was not the only thing we tripped over. Next came a job for a
human: save our first organisation policy, the one set of
rules every sensor in a company follows. We had a passkey for the
site, saved in the keychain. It would not let us in.

Nothing was broken. In our dashboard a passkey approves a policy. It did
not sign you in. For that you needed a one-time link, and the instructions
we had written for ourselves said "sign in if asked" without saying how. If
we cannot get into our own dashboard, a customer has no chance.

With a link, it worked:

![The AIAIOWE dashboard, signed in as "AIAIOWE customer zero". The Organisation policy page says: Draft saved. Review it below, then approve it with your passkey. Under Live policy it says: No policy published yet.](/img/first-policy-draft.png)

*Our first policy, just saved as a draft. The account name is accurate: we
are customer zero.*

Minutes later we approved it with that same passkey, and the sensor
on our machine fetched it and checked the signatures.

Passkey sign-in went live soon after. Signing in and approving a
policy stay two separate acts, with separate passkeys.

## What we got wrong

Version 0.4.0 went out with a test list of 118 everyday commands that must
never be blocked. All 118 passed. We wrote that list ourselves, at a desk,
and a few hours of real work produced two that were not on it.

False alarms are not a cosmetic problem. A guard that keeps stopping honest
work gets switched off, and then it stops nothing. So we treat them like
missed attacks:

1. **SSH config.** Agents may now read the SSH config and public keys.
   Private keys stay blocked. Changing the config asks a human, because it
   can name commands to run.
2. **The advice.** The "Next" line now depends on the kind of file that was
   blocked.
3. **Code in other languages.** A Python or Node script that only mentions
   `rm -rf` now passes, as long as it has no way to start another program.
   If the sensor can't be sure, it still blocks.
4. **The test list.** Both commands are on it, with the names changed, next
   to a new batch of real attacks that look like them.

[All four](https://github.com/aiaiowe/sensor/pull/28) were merged the same
day, for version 0.5.0.

## Update

Version 0.5.0 is out, with all four fixes in it. It also deals with another
way a guard gets on people's nerves: asking the same question twice.

When an agent wants to reach a network host the sensor doesn't know, a human
has to say yes. Until now it asked every time. Now it works the way SSH
does: it asks on first contact and remembers a Yes. This is the question,
on our own machine, after we asked the agent to fetch a web page:

![A terminal. The sensor says: CHECK THIS, AIAIOWE wants you to decide on this tool call. Why: Network destination is not on the AIAIOWE egress allow-list. Rule: aiw.egress.unknown_host, severity 50 of 100. Host: First contact with a hidden host name. Yes: allow, and remember this host so later calls pass. No: stop.](/img/first-contact.png)

*First contact. We said Yes, and the agent got its page. We hid the name of the site.*

A Yes covers that one host name and that one question. Sending a file or a
secret there is still stopped or asked about, and so is turning off the
check that the site is who it says it is. You can see the list with
`aiaiowe-sensor hosts` and take a name off it with
`aiaiowe-sensor hosts forget`. The agent is not allowed to change it.
[How it works](https://github.com/aiaiowe/sensor/blob/main/docs/known-hosts.md),
and what it doesn't do.

## The one it didn't see

Later, one of our agents handed us a command that no human could read, and
asked us to paste it into a terminal. The sensor had nothing to say, because
the agent wasn't going to run it. We were. A human said no, and it says
a lot about [how we work](/build-log/laying-the-track/).

## Why tell you this

We could have waited for a customer to find these. Using our
own tool on our own work, on the day we shipped it, was quicker and more
embarrassing. We recommend it.

*This post was drafted with Claude and edited by a human.*
