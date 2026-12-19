---
title: "Security begins at home: why we are building AIAIOWE in the open"
date: 2026-12-19T09:00:00Z
slug: security-begins-at-home
description: "We are building a security product for teams that use AI coding agents. We will build it in public, under our own controls, and write down every step, including the mistakes."
---

Small firms are handing their codebases to AI agents. A developer at a
ten-person payments company can now ask Claude Code to refactor a service,
run the tests, fix what breaks and open a pull request, all in one sitting.
The agent reads files, runs shell commands, calls the network and installs
packages. It does this with the developer's own credentials.

For a regulated firm, that raises questions nobody has good answers to yet.
What did the agent run? What did it read? Did anything sensitive leave the
building? Can you prove any of that to an auditor six months from now?

The obvious way to answer those questions is to route every prompt and every
tool call through a vendor's cloud and let them inspect it. We think that is
the wrong answer. A service that collects the prompts and source code of
hundreds of small firms is a single, very attractive target. We would be
building a honeypot and calling it a security product.

## Our rule: never be a honeypot

AIAIOWE is built around one constraint we will not trade away. **Prompts,
code and file contents stay inside the customer's boundary.** What leaves is
derived: counts, categories, rule identifiers, timings, hashes. Enough to
spot an anomaly, raise an alert and show a trend. Not enough to reconstruct
what anyone was working on.

That rule shapes everything else:

- **The sensor runs on your machine.** Claude Code asks it about every tool
  call and prompt through managed hooks. It answers inline, before the
  action happens.
- **Evidence stays with you, sealed.** Every decision is written to a
  hash-chained log on your side. The plan is to encrypt evidence under keys
  split three ways, so no single party, including us, can read it alone.
- **What leaves is a published contract.** The egress format is a public
  JSON Schema with no free-text fields. A test in our build fails if any
  field could carry content.

## What exists today

The first version of the sensor is a single Go binary of roughly 2,900
lines, using only the Go standard library. No third-party dependencies means
no third-party supply chain to audit.

It ships nine rules. They flag destructive shell commands, disk wipes,
pipe-to-shell installs, force-pushes to protected branches, network calls to
unknown hosts, unapproved MCP servers, secrets in prompts or tool input, and
access to credential files. It can answer "deny" or "ask". It never answers
"allow", so it can only narrow what the agent may do, never widen it.

If the sensor is down, the failure policy is split by risk. Shell, web and
MCP calls are blocked. Reads and edits carry on, and the gap is reported when
the sensor comes back. A security tool that stops all work when it crashes
gets switched off; one that fails open on everything is decoration.

We are also clear about what it is not. The rules match command text. They
are tripwires, not a sandbox. An agent that obfuscates a command can get past
them. Containment is the job of the operating system and Claude Code's own
sandbox. Detection, evidence and policy are ours.

## Where our trust starts

Every chain of trust has to begin with something you decide to trust. Ours
is a single commit: the genesis commit, which adds the list of public keys
allowed to accept changes into our code. Its ID is:

```
6deded2f817e5968850f54907b37c6732c8414a16671069a221f1adcc998be45
```

It is a SHA-256 commit ID, signed by our root key, a hardware security key
that needs a PIN and a physical touch to sign. The key's fingerprint is:

```
SHA256:BOI+GZygGamZEA9TddhOYComOKoBThRXaueC65pvgBg
```

We publish that ID in more than one place: this post and the footer of every
page on this site, and we will lodge it with an independent third party. If
someone changed our history, the IDs would stop matching.

From there, every merge into our main branch is signed with a hardware key
held by a person. Our AI agents write code, but their commits carry no
authority of their own. They count only once a human has signed the merge
that brings them in. A small open tool, `trustcheck`, replays the history
from the genesis commit and names the first commit that breaks a rule.
CI and the release workflow refuse to run unless it passes. A later post covers the key
ceremony, and another shows you how to run `trustcheck` on our code yourself.

## What "in the open" means

We are going to dogfood this product from the first line of code. Our own
Claude Code sessions run behind our own sensor. Our own builds go through our
own signing pipeline. When something breaks, you will read about it here.

Building in the open means publishing:

1. **The code.** The sensor and egress proxy are AGPL-3.0. The repository
   is still private while we finish setting it up; it goes public shortly.
2. **The threat model**, including the risks we have not fixed yet. The
   biggest one today: a malicious process on the same machine could grab the
   sensor's network port first. It is rated high and open, and the fix plan
   is in the document.
3. **The architecture**, in enough detail that a sceptical engineer can
   check our claims rather than take them on trust. Apple's Private Cloud
   Compute set the bar here: make the system inspectable, then invite people
   to inspect it.
4. **The mistakes.** Including the ones we find in our own build. A post
   about a weakness goes out once its fix has landed.

This website follows the same rules. It has no JavaScript, no cookies, no
analytics and no forms. Every file is built reproducibly and listed in a
signed manifest, so you can check that the page you are reading is the page
we built from a public commit.

## Who this is for

We are building first for small regulated firms: brokers, payment
institutions, fintechs. Teams that have the same regulators and auditors as a
bank, without a bank's security department. If that is you and you are
starting to use coding agents, we would like to hear what keeps you up at
night.

## What is still open

- The sensor has not been reviewed by anyone outside the team. An external
  penetration test is planned before any customer uses it.
- The port-squatting risk is open and rated high.

*This post was drafted with Claude and edited by a human.*
