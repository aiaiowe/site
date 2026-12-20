---
title: "There are no new attacks, only new deputies"
date: 2026-12-20T09:30:00Z
slug: no-new-attacks
description: "Prompt injection, tool poisoning, agent hijacking. The names are new; the trick is from 1988. A short lesson in the security classics, and what they tell us to do with an AI agent."
---

Every few weeks someone names a new kind of AI attack. Prompt injection.
Tool poisoning. Agent hijacking. The names are new. The trick is from 1988.

This is the first in an occasional series on the security classics: old,
short, half-forgotten papers that explain today's problems better than most
of what has been written about AI security this year. We start with one of
our founder's favourites.

## The confused deputy

Norm Hardy [described the confused deputy](https://doi.org/10.1145/54289.871709)
in 1988 ([Wikipedia has a good summary](https://en.wikipedia.org/wiki/Confused_deputy_problem)).
It had happened about eleven years earlier at Tymshare, a timesharing
company. A compiler on their system was allowed to write to a system
directory, so that it could keep usage statistics. The billing file lived in
the same directory. A user asked the compiler to write its debug output to a
file, and gave the billing file's name. The compiler did as it was told, with
its own authority, and wiped the bills.

Nobody broke in. A program with power was talked into using that power for
someone who had none. It served two masters, the system that gave it power
and the user who gave it a file name, and it could not tell whose authority
it was using at any moment. That is the whole bug.

Hardy's paper is three short pages and worth your ten minutes. His fix was not
a cleverer check on file names. It was capabilities: let the authority travel
with the request, so a deputy can only ever use the power it was handed for
that job. Instead of handing a program a name and letting it use whatever
power it has, you hand it a key that opens that one thing. Very little of
what agents run on today works that way.

## Same play, new cast

An AI coding agent is the most powerful deputy most firms have ever hired.
It holds your shell, your credentials and your repositories. It also takes
instructions from whatever it reads. Strip the new names off the attacks we
watch for, and Hardy's compiler is underneath every one:

| The attack | Who gives the orders | Whose power is used |
| --- | --- | --- |
| Prompt injection in a web page, issue or README | Whoever wrote the page | Your agent's shell and credentials |
| A poisoned MCP tool description | The tool's author | Every other tool your agent holds |
| Text hidden in invisible Unicode | Whoever hid it | The same, but you cannot see it |
| Slopsquatting (registering package names models invent) | The squatter | Your package manager, on your machine |
| Exfiltration to a paste site or webhook | The injected text | Your network and your secrets |

The page has no access to your machine. Your agent does. The tool's author
cannot read your files. Your agent can. Someone without power borrows it from
someone who has it and is not sure who they are working for.

Not every attack on AI fits. Someone who steals your API key and runs up your
bill is a plain thief. Someone who poisons a model's training data is playing
a different game. But nearly every attack that turns an agent *against its
own owner* is a confused deputy with a new face. The attacker never needs
your keys. They only need your agent to read the wrong thing and act on it.

## The classics saw this coming

In 1975 Saltzer and Schroeder wrote down
[the design principles](https://web.mit.edu/Saltzer/www/publications/protection/) that most
of security engineering still rests on. Three of them are the answer to a
confused deputy:

1. **Least privilege.** Give a program only the authority the job needs.
2. **Complete mediation.** Check every access, every time, not just the
   first.
3. **Fail-safe defaults.** Start from no access and list what is allowed.
   Do not start from full access and list what is not.

In 1972 James Anderson described the
[reference monitor](https://en.wikipedia.org/wiki/Reference_monitor)
([his report](https://csrc.nist.gov/csrc/media/publications/conference-paper/1998/10/08/proceedings-of-the-21st-nissc-1998/documents/early-cs-papers/ande72.pdf)
is free to read): a
small, tamper-proof check that every action must pass through. And in 1984
Ken Thompson's [Reflections on Trusting Trust](https://doi.org/10.1145/358198.358210)
showed that you cannot fully trust code you did not build yourself, which is
why we sign and rebuild everything we ship.

Nobody has repealed any of it. The agents are new; the rules are not.

## What you do with a deputy

We already know how to manage deputies. You pay them to do the work, not to
make the big decisions. You are clear about what they may not touch. You
check what they do, every day, not just on their first. And when they are
unsure, they call you.

That is our sensor. Claude Code's own hooks ask it before a risky tool runs.
If the action is clearly dangerous, it says no. If it is unsure, it asks
you. It never answers "allow", because a deputy who can be talked into
saying yes is how we got here. It can only narrow what an agent may do,
never widen it. If the sensor goes down, shell, web and MCP tools stop until
it is back. The same rule holds for our
[threat feed](/build-log/thirty-two-megabytes/): a feed entry can never say
"allow" either.

## No read up, no write down

If you sat a security exam in the last forty years, this next bit may bring
back bad memories. In 1973 David Bell and Leonard LaPadula wrote down a model
for keeping secrets in military computers, now known as
[Bell-LaPadula](https://en.wikipedia.org/wiki/Bell%E2%80%93LaPadula_model)
([their 1976 report](https://csrc.nist.gov/files/pubs/conference/1998/10/08/proceedings-of-the-21st-nissc-1998/final/docs/early-cs-papers/bell76.pdf)
is free to read).
It has two famous rules:

1. **No read up.** You may not read anything more secret than you are
   cleared for.
2. **No write down.** Once you have read a secret, you may not write to
   anywhere less secret. Otherwise a cleared program could leak by copying.

Now picture an agent that has just read your `.env` file and is about to
post to a paste site. That is a write down. Agent data theft tends to look exactly like
this: read something private, then write it somewhere public.

A couple of years later Ken Biba flipped the model round to protect integrity
instead of secrecy. The [Biba model](https://en.wikipedia.org/wiki/Biba_Model)
says **no read down, no write up**: a trusted process should not take orders
from untrusted input, and untrusted input should not reach trusted places.
An agent that reads a stranger's README and then runs commands with your
credentials has broken Biba's rule. That is prompt injection, described in
the 1970s. We call it new and act surprised. George Santayana had us
worked out in 1905: "Those who cannot remember the past are condemned to
repeat it." In security, we repeat it with a new logo. (We do not even
have a proper logo yet. The thing at the top of the page is a placeholder.)

Bell-LaPadula keeps your secrets in. Biba keeps strangers' orders out. Put
the two together and you have the classic agent attack: a read down, then a
write down. Bad instructions come in, good secrets go out.

Applied strictly, these rules would stop an agent reading the web at all, so
nobody runs agents that way. That is exactly why the crossings need watching.
Fifty years old, still on the exam, still right.

To be straight about where we are: the sensor does not label data or track
where it flowed, so it does not enforce either model yet. Its egress
allow-list is a rough stand-in for "no write down": when an agent tries to
reach a destination you have not approved, it has to ask you first, or is
refused if you set that rule to deny, whatever it has read. Like every rule
in the sensor, it is a tripwire, and a disguised command can get past it. Doing this
properly, knowing that this request carries something read from that file,
is one of the harder problems on our list.

## What it is not

Honesty matters more than a good line, so:

1. **It is a tripwire, not a sandbox.** It matches what an agent is about to
   do against rules and known-bad indicators. An agent that disguises a
   command can get past a match.
2. **It is not yet a full reference monitor.** "Always consulted" holds
   where our managed hooks are enforced, and not where they are not.
   "Small enough to check" is why it is one open-source binary with no
   third-party dependencies.
3. **It mostly lists what to stop, not what to allow.** Its network and MCP
   rules are allow-lists; most of the rest are not. Saltzer and Schroeder
   would prefer it the other way round, and so would we. That part belongs
   to Claude Code's own permission rules and sandbox. Use both.
4. **It does not make the agent wise.** It keeps an eye on it.

Think of us as the deputy who is not confused.

*This post was drafted with Claude and edited by a human.*
