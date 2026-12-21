---
title: "Two signatures and a byte-for-byte rebuild"
date: 2026-12-21T16:20:00Z
slug: two-signatures
draft: true
description: "How we shipped sensor v0.1.0: a signed tag, a CI build that must reproduce exactly, and a second signature from a hardware key that CI never holds. Five commands, under an hour."
---

Today we shipped version 0.1.0 of the AIAIOWE sensor. It took five
command blocks, typed by one person, in under an hour. Everything else
was prepared in advance by an AI agent that cannot sign any of it.

This post is about that split, and why we think it is the right shape for a
security product built with AI help.

## The problem with a release button

Most software is released by CI. A tag goes in, binaries come out, and the
CI system signs them with a key it holds. That is convenient, and it means
the most valuable key in the company lives on a machine that runs code from
pull requests, third-party actions and package registries.

Ken Thompson warned in 1984 that you cannot trust code you did not totally
create yourself, and that includes the tools that build it. We cannot
remove that risk. What we can do is make sure no single machine, and no
single party, can turn source code into an installable release on its own.

## The rule: Simon signs, agents prepare

Every change in this project is written on a branch, often by Claude, and
checked by CI. None of it reaches `main` until our founder squash-merges it
himself and signs the commit with a hardware key: PIN, then a touch. The
agent's own signing key is allowed on branches and nowhere else.

The same rule now covers releases. Here is what happened today, in order.

## Steps 1 to 3: three signed merges

The launch work sat in three pull requests: the website (a security policy
and legal drafts), the metrics server (sign-up and account deletion) and the
sensor (the installer and a transparency-log witness). Each one was merged
with a single command block of the form:

```
git merge --squash origin/<branch>
git commit -S -m "Merge PR N: ... (squash)"
git push origin main
```

After each push, the agent checked two things before sending the next step:
that GitHub reports the new commit's signature as valid, and that the
merged tree is identical to the pull request's last tested commit. Same
tree hash, so the code on `main` is the code that passed CI. One merge did
not reach GitHub on the first try; the check caught it, and the block was
run again.

## Step 4: the signed tag

```
git tag -s v0.1.0 -m v0.1.0
git push origin v0.1.0
```

Pushing the tag starts the release workflow. Before it builds anything, it:

1. walks every commit from the genesis commit to the tag and refuses to go
   on if any one is not signed by a trusted key;
2. checks the tag is a real annotated tag, signed by a root key, and that
   the name inside the signature matches the name pushed (so an old tag
   cannot be replayed under a new name);
3. runs the tests, then builds every platform **twice**, in two clean
   copies of the source, and fails unless the two `SHA256SUMS` files are
   identical.

Then it signs `SHA256SUMS` with Sigstore (keyless, logged in the public
Rekor log), attaches build provenance for every binary, and creates a
**draft** release. A draft cannot be installed. CI has no key that would
make it installable.

## Step 5: rebuild, compare, sign

```
release/sign-release.sh v0.1.0 "$(git config user.signingkey)"
```

On the founder's Mac, the script downloads the draft, checks the tag
signature again, and rebuilds the tagged commit in a clean worktree. It
compares its own `SHA256SUMS` with CI's and stops if they differ by a
single byte. Only then does it ask the hardware key to sign, with
`ssh-keygen -Y sign` in a namespace used for nothing else
(`aiaiowe-release`). It verifies its own signature, uploads it, and
publishes.

So a release needs two independent builds to agree, on two machines owned
by different parties, and a signature from a key that lives on a device
neither machine can copy.

## What the installer trusts

`install.sh` carries our two root public keys inside it. It downloads the
release, checks `SHA256SUMS.sig` against those keys with `ssh-keygen`, then
checks every binary against `SHA256SUMS`. It does not trust GitHub, CI or
Sigstore to decide what is genuine. Those are there so that **you** can
audit us, not so that the installer can skip a step.

Please do not pipe it into a shell. Download it, read it (it is short), then
run it. The sensor flags `curl | sh` in your own agents' commands too.

## Check it yourself

The release is
[v0.1.0 on GitHub](https://github.com/aiaiowe/sensor/releases/tag/v0.1.0).
For the record:

- published: `2026-12-21T16:20:44Z` (yes, really)
- `main` at release: `6a4e2fcaf5a9f130e72623041ef101d55568472936401f9d26bbea0042152381`
- `SHA256SUMS` itself hashes to
  `229aaf462fa7145c8703f6ed40a47d49bc480f7c365782e9846d50571e73b06d`

To check the hardware signature, with OpenSSH 8.2 or later and
`release/release_signers` from the repository:

```
ssh-keygen -Y verify -f release_signers -I aiaiowe-root-1 \
  -n aiaiowe-release -s SHA256SUMS.sig < SHA256SUMS
```

To check that CI built the same bytes, using the Sigstore bundle:

```
cosign verify-blob --bundle SHA256SUMS.sigstore.json \
  --certificate-identity-regexp '^https://github.com/aiaiowe/sensor/.github/workflows/release.yml@refs/tags/v' \
  --certificate-oidc-issuer https://token.actions.githubusercontent.com \
  SHA256SUMS
```

If both pass, two parties signed the same list of hashes. If you rebuild
the tag yourself with the Go version in `go.mod` and get a different list,
we want to know: that is what [our security policy](/security/) is for.

## What this does not do

1. **It does not prove the source is safe.** It proves the binaries match
   the source we signed. Reading the source is still your job, and ours.
2. **Both builds use the same Go toolchain release.** A poisoned compiler
   would poison both. Rebuilding with a toolchain you built yourself closes
   that gap; we have not done it yet.
3. **One person holds the release keys today.** A spare root key exists on a
   second hardware token, but there is no second human signer yet.
4. **The transparency-log key is trusted on first use** until a later
   release pins it.

## Why tell you this

Our product watches AI agents for a living. It would be odd to ship it with
a process where an AI agent, or the CI it runs in, could release code on
its own. The agent did nearly all of the typing for this release. It held
none of the keys. That is the whole point.

*This post was drafted with Claude and edited by a human.*
