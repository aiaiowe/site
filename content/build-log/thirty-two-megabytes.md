---
title: "Thirty-two megabytes of what matters"
date: 2026-12-20T09:00:00Z
slug: thirty-two-megabytes
description: "Our threat feed has a hard ceiling of 32 MiB. That is a choice, not a limit. Why nearly every attack on AI agents is a 1988 bug with a new face, what earns a place in the feed, and how your machine checks it without telling us what it saw."
---

Most threat feeds compete on size. Millions of indicators, every hash anyone
has ever seen, refreshed whenever someone gets round to it. You load it, your
pipeline slows down, and you still cannot tell which entry matters today.

We went the other way. The feed our sensor pulls has a hard ceiling of
**32 MiB**. The verifier refuses anything bigger. It is one line in the open
source (`maxFeedBytes = 32 << 20`), and we are keeping it.

We do not pretend to remove all risk. Nobody can. What we can do is aim
precisely at the attacks being run against AI coding agents right now, and
stay out of the way of everything else.

## The feed comes to you, your data does not come to us

Our first rule is that we never become a honeypot of your prompts. So the
feed works like antivirus definitions: the sensor on your side downloads it
every 15 minutes by default and matches it in memory. No lookup leaves your machine when
an agent runs `npm install` or fetches a URL. If something matches, what goes
upstream is a rule ID. The indicator behind it, and the command that tripped
it, stay in your own evidence store.

Version 0 matches two things today: destinations (hosts and IP ranges an
agent should never talk to) and packages (names and versions that an agent
should never install, across npm, PyPI, Go, Cargo, RubyGems and friends).
The format already carries five more indicator types. The sensor accepts
them, counts them and waits. We will say more when they switch on.

A feed can never tell the sensor to let something through. Why that matters
is the oldest story in our trade.

## Old attacks, new deputies

One of our founder's favourite security ideas is a niche, half-forgotten
one: the [confused deputy](https://en.wikipedia.org/wiki/Confused_deputy_problem).
It sits on the same shelf as Ken Thompson's
[Reflections on Trusting Trust](https://doi.org/10.1145/358198.358210), our
other old favourite and the reason we sign and rebuild everything we ship.
If you are new to securing AI agents, these two are worth more than most of
what has been written about AI security this year.

Norm Hardy [described the confused deputy](https://doi.org/10.1145/54289.871709)
in 1988. A compiler on a time-sharing system was allowed to write to a system
directory, so that it could keep usage statistics. The billing file lived in
the same directory. A user asked the compiler to write its debug output to a
file, and gave the billing file's name. The compiler did as it was told, with
its own authority, and wiped the bills. Nobody broke in. A program with power
was tricked into using that power for someone who did not have it.

The compiler served two masters: the system that gave it power, and the user
who gave it a file name. It could not tell whose authority it was using at any
moment. That is the whole bug.

### Every agent attack we track is the same trick

An AI coding agent is the most powerful deputy most firms have ever hired.
It holds your shell, your credentials and your repositories. It also takes
instructions from whatever it reads. Strip the new names off the attacks we
watch for, and Hardy's compiler is underneath every one:

| The attack | Who gives the orders | Whose power is used |
| --- | --- | --- |
| Prompt injection in a web page, issue or README | Whoever wrote the page | Your agent's shell and credentials |
| A poisoned MCP tool description | The tool's author | Every other tool your agent holds |
| Text hidden in invisible Unicode | Whoever hid it | Same as above, but you cannot see it |
| Slopsquatting (registering names models invent) | The squatter | Your package manager, on your machine |
| Exfiltration to a paste site or webhook | The injected text | Your network and your secrets |

Not every attack on AI fits. Someone who steals your API key and runs up your
bill is a plain thief, no deputy needed. But nearly every attack that turns an
agent *against its own owner* is a confused deputy with a new face. The
attacker never needs your keys. They only need your agent to read the wrong
thing and act on it.

### What you do with a deputy

We already know how to manage deputies. You pay them to do the work, not to
make the calls. You give them a short list of what they may do. You check
what they do, every time, not just on their first day. And you tell them to
pick up the phone when they are unsure.

None of that is new either. It is three of Saltzer and Schroeder's
[design principles](https://doi.org/10.1109/PROC.1975.9939) from 1975:
**least privilege**, **complete mediation** and **fail-safe defaults**. The
phone call is our "ask".

### Where we sit: the one who is not confused

We are not one more deputy with more power. The sensor holds no authority of
its own to hand out. Claude Code's own hooks call it before a risky tool runs,
and it can answer only "deny", "ask" or no opinion. It never answers "allow",
so it can only narrow what an agent may do, never widen it. If it goes down,
shell, web and MCP tools stop until it comes back.

That idea is old too. James Anderson called it a
[reference monitor](https://en.wikipedia.org/wiki/Reference_monitor) in 1972:
something that is always consulted, cannot be tampered with, and is small
enough to check. We are not there on all three yet. It is why the sensor is
one small, open-source binary, and why we publish what it does.

The same rule holds for the feed. A feed can say "record", "ask" or "deny",
but never "allow". If it could, whoever controlled a single entry could borrow
the sensor's power to wave through something your own policy blocks, and the
sensor would become the confused deputy. A bad entry can annoy you; it cannot
open a door.

## Where the indicators come from

Four sources so far, each built or chosen because it watches the place where
agents actually get hurt.

**The MCP registry.** We crawl the official registry of Model Context
Protocol servers, the plug-ins that give an agent new tools. The registry
lists every version ever published: 372,013 of them on our first run. We
analysed 99,032 of them (each server's latest version, plus any the registry
had deleted) and checked 30,237 npm and
PyPI packages against the digests the registry publishes. Nothing is
installed or run; the code is read, not executed.

The first pass raised 848 high-severity findings. Every one we sampled was a
false positive: security scanners quoting the attacks they look for, flag
emoji that look like hidden Unicode, chat-bot integrations that look like
data theft. We tuned the rules and the count fell to 332. That is why no
finding becomes an indicator until a human has looked at it and signed the
verdict, just as we sign our code.

**Slopwatch.** Language models invent package names, and they invent the
same ones again and again. An attacker who registers a name before your
agent asks for it gets their code installed for free. We watch for new
packages that imitate the ones agents install most, and keep re-checking
the invented names so we catch the day someone registers one.

**OpenSSF's malicious-packages data.** A public, Apache-licensed record of
known malicious packages. Our first import read 242,924 records, and 777 of
them were aimed squarely at the AI ecosystem: fake MCP servers, fake agent
tools and imitations of AI vendors' own packages. All 242,924 would come to
about 41 MB. We do not need them all. We will publish a curated slice:
the last year's entries, plus everything aimed at agents. These records keep their licence
and credit, live in their own layer, and can only ask. Only our own signed
verdicts can deny.

**A decoy for attack agents.** Attackers have agents now too. We are
building a small decoy that speaks to them in a language they understand and
asks some very polite questions. What it learns becomes intel; what it
leaves behind tells us where it went next. The core idea is not ours. It
comes from Thinkst's [artex-killa](https://github.com/thinkst/artex-killa)
and their post [Ask ARTEX to shut itself
down](https://blog.thinkst.com/2026/12/ask-artex-to-shut-itself-down.html).
Thinkst have spent years showing that cheap, well-placed deception beats
expensive detection. If you want this in production today, use their
Canaries. Ours is not live yet, and we will write it up properly when it is.

## How you know the feed is ours

A feed you cannot verify is just another attack surface. So ours is signed
in layers:

1. **A hardware root.** A founder's YubiKey, needing a PIN and a touch,
   signs a short delegation once a year. It names the keys allowed to sign
   feeds and timestamps, and nothing else.
2. **Online keys that cannot leave their vault.** The feed key and the
   timestamp key are separate, and each lives in a hardware-backed cloud key
   service. Our release pipeline can ask them to sign. It cannot copy them.
3. **A heartbeat.** A fresh timestamp is signed every hour and is valid for
   a day. If someone freezes your feed to hide a new indicator from you, the
   sensor notices and says so.

The root keys are the same ones that sign our code. You can check them
against our [trust root](https://github.com/aiaiowe/trust). The first
community feed went live this morning at
`https://feed.aiaiowe.uk/community/feed.json`. It holds zero indicators. That is on
purpose: we built the pipe, the signatures and the checks first, and proved
them end to end, before letting anything flow through it.

## Two speeds

The community feed is free, and it runs 30 days behind. That is a long-
standing model in this trade: the open feed teaches, the paid one protects.

The network feed is where the precision comes from. When firms running our
sensor see the same thing, we want that indicator to reach the rest of the
network the same day, not next month. The hard part is doing that
**without** anyone, us included, learning what any one firm saw. An
indicator should stay sealed until enough independent, verified firms have
seen it. Below that threshold, it is noise that even we cannot read. Above
it, it becomes knowledge everyone shares.

The cryptography that makes this work exists, and it is not ours. Using it
well, with nobody able to cheat the count, is the part we are working on.
That one gets its own post.

## What this does not do

1. **It is a tripwire, not a sandbox.** An obfuscated install command, or a
   host reached by a raw IP outside a listed range, can get past a match.
2. **A stolen feed key could push false "deny" entries** until a new
   delegation drops it. It still could never allow anything.
3. **Stale feeds only warn in the log today.** A SIEM alert for a stale feed
   is on the list.
4. **The community feed is a month old by design.** If you need today's
   attacks, you need the network.

Thirty-two megabytes, chosen with care, beats a terabyte nobody reads. We
will show you the first real entries when they land.

*This post was drafted with Claude and edited by a human.*
