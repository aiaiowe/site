---
title: "Don't trust us. Check us."
description: "Four checks you can run on us today, what each one proves, and what it doesn't."
---

Every claim here should be checkable. These are the four checks you can run
today.

## The two IDs to compare {#ids}

Each is the first commit of a history that everything after it builds on. Take
them from here, not from the repositories you are checking.

You don't have to compare 64 characters. Each ID has four words, and checks 2
and 3 print the words for the ID you used. If they match these, you used ours.

* **Trust root:** distant deceit unshipped compost
  `7fd191bd8a3c237c9c1ef05b58317c47cda513bc72194501506ada07f676d78a`
* **Sensor:** jiffy molar dyslexic shaking
  `6deded2f817e5968850f54907b37c6732c8414a16671069a221f1adcc998be45`

The words are slow to work out on purpose. Making a commit with the same four
would take a graphics card about 260,000 years, by our estimate. But a tool in a
tampered copy could print any words it likes, so
[the recipe](https://github.com/aiaiowe/sensor/blob/main/docs/trust.md#four-words-instead-of-64-characters)
is public and short enough to run without our code.

The sensor's ID is also in [our first blog post](/build-log/security-begins-at-home/).

For how our security maps to ISO 27001, NIST SP 800-53B and Cyber Essentials,
gaps included, see the [trust center](/trust/). For the algorithms behind these
checks, see [the cryptography we use](/crypto/).

## 1. This website

Every file you are reading is listed in a manifest signed by our build and
logged in a public transparency log. Needs
[cosign](https://docs.sigstore.dev/cosign/system_config/installation/) v2 or
later.

```sh
git clone https://github.com/aiaiowe/site
site/scripts/verify-site.sh https://aiaiowe.uk
```

It ends like this, with the commit and the number of files on the day you run
it:

```term
signature: OK (https://github.com/aiaiowe/site/.github/workflows/deploy.yml@refs/heads/main)
commit:    45228fee1245ad083c6690cc45346b48fc36e82d9c1584bef943234b1e1280bf
files:     OK, 55 of 55 match the signed manifest
```

**It proves** that the site is serving exactly what our build made from that
public commit. **It doesn't prove** that what we wrote is true.

## 2. Our signing keys

The only keys that can accept our code are listed in
[one public repository](https://github.com/aiaiowe/trust), as a signed key set.
Check that our code uses exactly that set. Checks 2 and 3 need Go and OpenSSH.

```sh
git clone https://github.com/aiaiowe/trust
git clone https://github.com/aiaiowe/sensor && cd sensor
go run ./cmd/keyscheck -words -repo . -registry ../trust -tag keys-v1 \
  -registry-genesis 7fd191bd8a3c237c9c1ef05b58317c47cda513bc72194501506ada07f676d78a \
  -registry-commit 7fd191bd8a3c237c9c1ef05b58317c47cda513bc72194501506ada07f676d78a
```

```term
keyscheck: OK: keys match keys-v1
genesis words: distant deceit unshipped compost
```

**It proves** that the sensor trusts the keys we published, and no others. **It
doesn't prove** that nobody has stolen one, or that GitHub is showing you our
newest list.

## 3. Our code history

Every change since our genesis commit was accepted with one of those keys, held
on hardware by a person. Run this in the same folder:

```sh
go run ./cmd/trustcheck -words -repo . \
  -genesis 6deded2f817e5968850f54907b37c6732c8414a16671069a221f1adcc998be45
```

```term
trustcheck: OK: 67 commits verified
genesis words: jiffy molar dyslexic shaking
```

The number grows with every change. The tool hashes every object it
reads again, so it doesn't have to believe GitHub.

**It proves** that nobody has slipped in a change without one of our keys. **It
doesn't prove** that the change was a good one, or that you have the latest.

## 4. The program you install

Don't take our word that the download was built from that code. Build it
yourself and compare. In the same folder, this fetches the checksums we signed
for the newest release, checks the signature, and rebuilds every file:

```sh
V=$(git describe --tags --abbrev=0) && git checkout -q $V
curl -fsSLO https://github.com/aiaiowe/sensor/releases/download/$V/SHA256SUMS
curl -fsSLO https://github.com/aiaiowe/sensor/releases/download/$V/SHA256SUMS.sig
ssh-keygen -Y verify -f release/release_signers -I aiaiowe-root-1 \
  -n aiaiowe-release -s SHA256SUMS.sig < SHA256SUMS
make -s dist VERSION=${V#v} && cmp dist/SHA256SUMS SHA256SUMS && echo "same bytes"
```

```term
Good "aiaiowe-release" signature for aiaiowe-root-1 with ED25519-SK key SHA256:BOI+GZygGamZEA9TddhOYComOKoBThRXaueC65pvgBg
same bytes
```

It needs `make` and exactly the Go version on the `go` line of `go.mod`. Allow
a few minutes: it builds ten programs for macOS, Linux and Windows.

**It proves** that the published programs are what you get from the published
code. **It doesn't prove** that the code has no mistakes in it. We
[list the ones we found](https://github.com/aiaiowe/sensor/blob/main/docs/threat-model.md#7-found-and-fixed).

## If you run the sensor

You can check your own record too. It takes one command to see that nobody has
changed it, and one more to check it against the public log. See
[your own record](/docs/your-record/).

## What you can't check yet

* **Our dashboard.** Its source is private. We
  [publish the hash of each build](https://github.com/aiaiowe/trust/blob/main/builds/metrics.txt)
  that goes live, but you can't rebuild it, and a hacked server could show you
  the right hash.
* **That our keys live in hardware.** Each signature says that a security key
  was touched. That the key was made inside one is our word.
* **That more than one person agreed.** There is one person here, holding both
  the main key and the spare.
* **That an outsider has reviewed this.** Nobody has yet.

If a check fails, we want to know before anyone else does:
[tell us privately](/security/).
