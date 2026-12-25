---
title: "The cryptography we use"
description: "The algorithms in our product and our build, what each is for, where the code is, and what we haven't built."
---

We use standard algorithms, and we don't invent our own. How we fit them
together is our own work, and **nobody outside has reviewed it yet**. So here
is what we use, with links to the code.

The sensor uses only Go's standard library, so there is no third-party
cryptography in it. There is one exception to "somebody else wrote it": the
library has no scrypt, so we wrote that from its public specification.

## At a glance

| Algorithm | What we use it for |
| --- | --- |
| Ed25519 | Signing code, releases, threat feeds, uploads and the public log |
| Ed25519-SK | The same signature, with the key inside a hardware security key |
| ECDSA P-256 | Passkeys (some use Ed25519), and the build service's short-lived Sigstore keys |
| SHA-256 | Your record, the public log, our git history and release checksums |
| SHA-512 | Inside OpenSSH and Ed25519 signatures |
| HMAC-SHA-256 | Hiding names before they leave your machine; signing SIEM webhooks and sign-in sessions |
| ML-KEM-768 with X25519 | Sealing a report to a contact, against today's computers and future quantum ones |
| ChaCha20-Poly1305, HKDF-SHA-256 | Encrypting that report, through HPKE |
| scrypt | The four words that prove a contact's card is theirs, and the four for each genesis ID |
| TLS 1.2 or later | Connections to your SIEM, when you choose TLS or a webhook |

## Our code and releases

* **Accepting code.** Only two keys can accept a change onto our main branch.
  Both are Ed25519 keys made on hardware security keys, and each signature
  takes a PIN and a touch. Our AI agents have a key of their own, which can
  propose and never accept.
  [How the history is checked](https://github.com/aiaiowe/sensor/blob/main/docs/trust.md)
* **Git without SHA-1.** Our repositories use SHA-256 object IDs, so the whole
  history hangs from one 64-character ID that you can write down.
* **Releases.** Two builds must match byte for byte before a hardware key signs
  the checksums, and the installer accepts only that signature. The build
  service signs them too, with a short-lived key recorded in Sigstore's public
  log. [How a release is made](https://github.com/aiaiowe/sensor/blob/main/docs/release.md)
* **One purpose for each signature.** Every signature on a release, a feed or a
  policy names what it is for. A signature on one can't be passed off as a
  signature on another.
* **This website.** Our build signs a list of every file and its SHA-256.

You can [run these checks yourself](/check/).

## The threat feed

A chain of three signed documents, so that the key we use every hour isn't the
key that matters most:

1. A hardware key, with PIN and touch, signs a short list of online keys.
2. One online key signs a timestamp every hour. It is good for 24 hours.
3. Another online key signs the feed itself.

Serial numbers only go up, so nobody can replay last month's feed. A stolen
online key could block things that are harmless. It can't allow anything,
because a feed has no way to say "allow".
[Format and checks](https://github.com/aiaiowe/sensor/blob/main/docs/intel.md)

## Your record

Each entry holds the SHA-256 of the one before it, so changing one breaks the
chain. Each also holds 128 random bits. Without them, someone who saw a hash
could guess what you typed and test the guess.
[The code](https://github.com/aiaiowe/sensor/blob/main/internal/store/store.go)

## The public log

Once an hour, a connected sensor sends the newest hash in its chain to a public
Merkle tree. This is the design that keeps web certificates honest
([RFC 9162](https://www.rfc-editor.org/rfc/rfc9162)), with signed checkpoints
in the open [C2SP](https://c2sp.org/tlog-checkpoint) format.

Every connected sensor asks for proof that the tree has only grown, and then
adds its own signature. If we ever rewrote it, any sensor that had seen the old
version would refuse to sign, and tell its owner.
[The design and its limits](https://github.com/aiaiowe/sensor/blob/main/docs/transparency-log.md)

## What a connected sensor sends us

* **Names become keyed hashes.** The names of people, hosts and MCP servers
  go through HMAC-SHA-256, with a key made on your side that we never receive. We can see
  that two events share a host. We can't see which host.
* **Every upload is signed** with that sensor's own Ed25519 key, so nobody else
  can send records in its name.

[Every field we receive](/docs/what-we-receive/)

## Signing in and setting policy

* **No passwords.** You sign in with a passkey, or with a link that works once.
  We store only the hash of a link or a code.
* **Two kinds of passkey, kept apart.** The one that signs you in can't approve
  a policy, and the other way round.
* **A policy needs two kinds of signature:** ours, and those of your own
  admins, made with their passkeys over the SHA-256 of the exact policy. Each
  sensor checks both.
  [How policies are checked](https://github.com/aiaiowe/sensor/blob/main/docs/policy.md)

The dashboard's source is private, so you can't check the first two yourself.

## Asking a contact

You can send one blocked call to someone you trust, as a sealed file that never
passes through us.

* **Sealed for one person** with HPKE
  ([RFC 9180](https://www.rfc-editor.org/rfc/rfc9180)). The key exchange joins
  ML-KEM-768 to X25519, so an attacker would have to break both.
* **Always 9,344 bytes**, so the size says nothing about what is inside.
* **Four words to compare aloud.** Forging a card with the same words would take
  about 260,000 years on one of today's fastest graphics cards, by our own
  estimate, because every guess costs 256 MB of memory.

[The full design](https://github.com/aiaiowe/sensor/blob/main/docs/ask-a-contact.md)

## What we don't have

* **Your record isn't encrypted on your disk.** Only your user account can read
  the file, but it is plain text.
* **The encrypted vault isn't built.** The design splits the key three ways,
  between you, us and an independent escrow holder. Any two could open it, and
  nobody could alone. None of it runs today.
* **No multi-party computation, no zero-knowledge proofs, no homomorphic
  encryption.** If we ever use one, it will be because it earns its place.
* **Our signatures aren't quantum-safe.** Only contact reports have
  post-quantum protection. Ed25519 and P-256 would fall to a large quantum
  computer.
* **A stolen contact key opens old reports.** There is no forward secrecy.
* **No outside review.** We won't take our first outside customer before one.

Found a mistake? [Tell us](/security/). We would rather be corrected than
admired.

*Nyfb va hfr: EBG13, sbe guvf fragrapr bayl.*
