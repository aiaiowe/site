---
title: "Thirty-two megabytes of what matters"
weight: 3
slug: thirty-two-megabytes
description: "Our threat feed has a hard ceiling of 32 MiB. That is a choice, not a limit. Here is what earns a place in it, where it comes from, and how your machine checks it without ever telling us what it saw."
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

## Why a feed can never say "allow"

A feed can only say "record", "ask" or "deny". It can never say "allow".
The sensor has real power over your agents. If a feed could say "allow",
whoever controlled a single entry could borrow that power to wave through
something your own policy blocks. Security people have a name for a program
tricked into lending its authority: a confused deputy. It is one of our
favourite half-forgotten ideas, and nearly every attack on AI
agents is one. We wrote it up separately:
[There are no new attacks, only new deputies](/build-log/no-new-attacks/).

So a feed can only take power away, never lend it. A bad entry can annoy
you; it cannot open a door.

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
A big shout-out to Haroon Meer and the whole Thinkst crew: we know them and
love them. They have spent years showing that cheap, well-placed deception
beats expensive detection, from the free
[Canarytokens](https://canarytokens.org/) to their commercial
[Canaries](https://canary.tools/). If you want this in production today, use
their Canaries. Ours is not live yet, and we will write it up properly when
it is.

## How you know the feed is ours

A feed you cannot verify is just another attack surface. So ours is signed
in layers:

1. **A hardware root.** Our YubiKey, needing a PIN and a touch,
   signs a short delegation once a year. It names the keys allowed to sign
   feeds and timestamps, and nothing else.
2. **Online keys that cannot leave their vault.** The feed key and the
   timestamp key are separate, and each lives in a hardware-backed cloud key
   service. Our release pipeline can ask them to sign. It cannot copy them.
3. **A heartbeat.** A fresh timestamp is signed every hour and is valid for
   a day. If someone freezes your feed to hide a new indicator from you, the
   sensor notices and says so.

The root keys are the same ones that sign our code. You can check them
against our [trust root](https://github.com/aiaiowe/trust). The
community feed is live at `https://feed.aiaiowe.uk/community/feed.json`. It
started with zero indicators. That was on purpose: we built the pipe, the signatures and the checks first, and proved
them end to end, before letting anything flow through it.

## Two speeds

The community feed is free, and it runs 30 days behind. That is a long-
standing model in this trade: the open feed teaches, the paid one protects.

*Update: the wait is now 72 hours, not 30 days, and only for our own findings.
Entries from public sources don't wait. The feed is no longer empty either:
[open it](https://feed.aiaiowe.uk/community/feed.json), but don't visit
the addresses in it.*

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
   attacks, you need the network. *(Update: it is 72 hours now, and only for
   our own findings.)*

Thirty-two megabytes, chosen with care, beats a terabyte nobody reads. We
will show you the first real entries when they land.

*This post was drafted with Claude and edited by a human.*
