---
title: "Privacy"
---

This page covers this website and the [weekly count of installs](#the-weekly-count-of-installs).

## This website

This site sets no cookies, runs no JavaScript, and loads nothing from any
other site. It has no forms and no analytics.

We keep no access logs for this site. Our hosting provider processes your IP
address in order to deliver pages and to protect the service from attack.

Every file on this site is listed, with its SHA-256 hash, in a signed
[manifest](/.well-known/site-manifest.json). You can check that what you
received is what we built.

## The weekly count of installs

The [sensor](/docs/install/) can count itself once a week, with or without an
account. AIAIOWE is responsible for the count.

* **What is sent.** The sensor's version, macOS or Linux, the kind of
  processor, and one of four steps for how long it has been installed. No
  name, no ID, and nothing about your work. The
  [sensor's documentation](https://github.com/aiaiowe/sensor/blob/main/docs/count.md)
  shows the exact request.
* **Why.** To know how many sensors are in use, and which versions. In terms
  of the UK GDPR we rely on our legitimate interests.
* **When.** Only after somebody said yes to the installer's list, which names
  the count, or turned it on with `-count`. Nothing is sent in the first
  24 hours.
* **What we see.** Our server sees the internet address that the request comes
  from, as with any connection. It holds the address in memory for up to an
  hour, to limit fake counts, and does not write it down.
  With it we could link one count to the next, or to an account. We don't,
  but you have to trust us on that.
* **What we keep.** Weekly totals by version, by system and by age, for about
  three years. We cannot tell which request was yours, so we cannot show it to
  you or delete it. We share no request with anyone. We may publish totals.
* **What stays on your computer.** `~/.aiaiowe/count.json`, with the dates the
  sensor needs, and `~/.aiaiowe/count.log`, a record of every request.
* **How to turn it off.** At any time, free and without a reason:
  `sudo touch /usr/local/libexec/aiaiowe/no-count`. It stops at once.

Questions, or a request about your data: hello@aiaiowe.uk. You can also
complain to the [Information Commissioner's
Office](https://ico.org.uk/make-a-complaint/).
