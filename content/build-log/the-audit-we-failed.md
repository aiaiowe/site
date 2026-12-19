---
title: "The audit we failed"
date: 2026-12-19T10:00:00Z
slug: the-audit-we-failed
description: "On day one we audited our own build the way we would audit a customer's. It failed twice: our history was unsigned, and our compiler was out of support. Both are fixed. Here is what we found and what we changed."
---

We sell evidence. Our pitch to a small regulated firm is that we can show,
to an auditor, what their AI agents did and that nobody has tampered with the
record since. So before writing much more code, we pointed the same question
at ourselves: can we prove who accepted every change to our own code, and
that the tools that build it are fit for purpose?

The answer on day one was no, twice.

## Finding 1: nothing proved who wrote our code

Our first commit, `c19cad6`, was unsigned. It was written by an AI agent and
pushed over an authenticated connection to GitHub. That proves GitHub
accepted it from someone with access. It proves nothing to anyone who does
not want to trust GitHub, and nothing about whether the history has changed
since.

The irony was not lost on us. A product whose core promise is tamper-evident
evidence had a source history with no evidence in it.

Other gaps sat next to it:

- Git on the founder's laptop was already set up to use a hardware-backed SSH
  key, but signing was switched off.
- GitHub did not enforce reviews or signatures on `main`. On a free plan with
  a private repository, branch protection is not available.
- The organisation did not require two-factor login. This one is still
  open, and it is next on the list.

## Finding 2: our compiler was out of support

CI and the release workflow were pinned to Go 1.24.7. Pinning is good
practice: it makes builds reproducible. But that release line no longer gets
security fixes. Every binary we shipped would have been built with a
toolchain that would never be patched again.

No release had been cut yet, so no customer was exposed. It was still the
kind of finding we would flag in someone else's pipeline in the first hour.

## What we changed

**A supported Go, and a refusal to use any other.** `main` now builds with
Go 1.27.5. The build checks the toolchain version and fails rather than
quietly building with something else. Moving to a new release is now a
deliberate, reviewed change.

**A genesis commit.** We chose a point to start trusting from: a single
commit, `6deded2f`, that adds two files. `trust/allowed_signers` lists the
keys that may accept work onto `main`. `trust/agent_signers` lists the keys
our AI agents sign with. The genesis commit itself is signed by our root key,
a hardware security key that needs a PIN and a physical touch.

Everything before genesis, including that first unsigned commit, is accepted
as it stands. We cannot go back and sign history honestly, so we do not
pretend to. The line is drawn where it is visible.

**Humans accept, agents propose.** An agent key can sign work on a branch.
It can never accept that work onto `main`. Only a merge signed by a key in
`allowed_signers` does that, and we make those merges on the laptop with the
hardware key, not with GitHub's merge button. A button merge would be signed
by GitHub's own key, which would make GitHub a party we have to trust.

A change to either key file only takes effect for later commits, so no commit
can authorise itself.

**A tool that checks it, without trusting GitHub.** `trustcheck` is a small
Go program in the repository. Give it the genesis ID and it replays the
history, checks every object against its ID, and checks every signature
against the keys the history already trusted at that point. It names the
first commit that breaks a rule. CI and the release workflow now run it on
every change and refuse to continue if it fails. On our repository on 19 December 2026 it reported:

```
OK: 10 commits verified
```

Once the repository is public (it is still private for now), you can run
it yourself from a full clone:

```sh
go run ./cmd/trustcheck -repo . \
  -genesis 6deded2f817e5968850f54907b37c6732c8414a16671069a221f1adcc998be45
```

Do not take the genesis ID from the repository you are checking, since
anything in that history could have been altered to pass. Take it from
somewhere else: our first blog post, the site footer, or an independent copy.

## What this does not prove

We would rather list the limits than have someone find them for us.

1. **One person can still accept a change.** There is one human key holder
   today. SLSA's highest source level needs two trusted people, and a second
   AI reviewer does not count as one. We do not claim it.
2. **A signature proves the key holder merged a change, not that they read
   it.**
3. **A stolen trusted key still passes**, including anything it signed before
   it was revoked.
4. **An older `main` also passes.** `trustcheck` does not know whether you
   have the latest head. Compare the head ID against another source.
5. **The compiler is trusted.** Reproducible builds and an independent
   rebuild narrow this. They do not remove it.

## Why we published this

Every firm that buys a security product is buying the vendor's own security
too. Most vendors ask you to take that on trust. We would rather show you our
first audit, including the parts we failed, and give you the tool to check
the fix.

*This post was drafted with Claude and edited by a human. The commits it
describes are `c19cad6` through `d15b6d7`.*
