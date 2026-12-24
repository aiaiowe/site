---
title: "Security and vulnerability disclosure"
---

We publish our whole security design, the risks we accept and
[the faults we found and fixed](https://github.com/aiaiowe/sensor/blob/main/docs/threat-model.md#7-found-and-fixed).
If we know of a gap with no fix yet, we may hold it back until the fix is
out. Start with the [threat model](https://github.com/aiaiowe/sensor/blob/main/docs/threat-model.md),
the [trust center](/trust/) and the [risk register](/trust/risks/). If you
find a hole in any of it, we want to hear about it.

## How to report

Use GitHub's private vulnerability reporting on the repository concerned:

* the sensor, installer, release chain or threat feed:
  [aiaiowe/sensor](https://github.com/aiaiowe/sensor/security/advisories/new)
* this website: [aiaiowe/site](https://github.com/aiaiowe/site/security/advisories/new)
* the hosted service at `metrics.aiaiowe.uk`: report on
  [aiaiowe/sensor](https://github.com/aiaiowe/sensor/security/advisories/new)
  and say so

Please include what you found, how to reproduce it and what an attacker
could do with it. Do not open a public issue.

## What we commit to

* Acknowledge your report within 3 working days.
* Keep you informed, and agree a disclosure date with you. Our default is
  90 days from your report, or sooner once a fix ships.
* Credit you in the advisory, if you wish.
* We are very small: [one person, working with AI agents](/trust/questions/).
  We say so plainly rather than promise response times we cannot keep.

There is no paid bug bounty yet.

## Rules for testing

In scope: the sensor and its releases, `aiaiowe.uk`, `metrics.aiaiowe.uk`
(with an account you created yourself) and `feed.aiaiowe.uk`.

* Only test against your own account and your own machines. Never access,
  change or delete another account's data; if you reach any, stop, and
  report what you saw.
* No denial-of-service, load testing, spam or social engineering, and no
  physical attacks.
* Do not test infrastructure we do not own (our hosting and email
  providers have their own policies).
* Keep the details confidential until the agreed disclosure date.

If you follow these rules in good faith, we will not take legal action
against you or report you to the authorities for your research, and we
will say so to anyone who asks. This applies only to systems we own.

## Machine-readable

[`/.well-known/security.txt`](/.well-known/security.txt) (RFC 9116).
