---
title: "We won the timestamp lottery. We had rigged it."
date: 2026-12-23T09:00:00Z
slug: timestamp-lottery
description: "Our threat feed was stamped at exactly 03:13:37 this morning. It took a second clock and a 393-second nap. It is also a short lesson in why the time is a terrible secret."
---

At 03:13:37 UTC this morning we released serial 5 of our community threat
feed. Not 03:13:36, not 03:13:38. If you grew up around computers, you know
why we wanted that second. If you didn't: 1337 spells "leet", as in elite,
and it is an old and very silly hacker joke.

There are 86,400 seconds in a day, so hitting one by chance is a 1 in 86,400
shot. We did not hit it by chance. We aimed.

## How to rig a lottery

The timer that starts our jobs only knows minutes. So the daily job is due
at 03:05, does its slow work first, and then sleeps until second 37 of
minute 13. If it starts on time, it wins. This was the first time it did.

The day before, it had not started on time. GitHub's scheduler
[can run late when it is busy, and can drop jobs](https://docs.github.com/en/actions/reference/workflows-and-actions/events-that-trigger-workflows#schedule).
Ours was due at 03:05 and started at 09:53, nearly seven hours late. So we
added a second clock, on AWS, to start the same job.

This is how the winning run went:

| Time (UTC) | What happened |
| --- | --- |
| 03:05:41.5 | The AWS clock fires |
| 03:05:51.2 | The job starts |
| 03:07:04.0 | The slow work is done, 30 seconds of it importing data. The job goes to sleep for 393 seconds |
| 03:13:37.006 | It wakes up and stamps the release |

Six thousandths of a second past the mark, on a borrowed computer.

It felt like a win. Now look at it the way an attacker would.

## The time is not a secret

Suppose a program needs a random token, for a password reset link, say. It
seeds its random number generator with the current time. The token looks
perfect: 32 characters of noise. But the same seed always gives the same
token, so all an attacker has to guess is the second.

Here is that mistake, and the attack on it, in Python:

```
import random, time

def token(second):
    random.seed(second)               # the mistake
    return f"{random.getrandbits(128):032x}"

stolen = token(1797995617)            # made at 03:13:37 on 23 December

midnight = 1797984000                 # all the attacker knows is the day
start = time.perf_counter()
for second in range(midnight, midnight + 86400):
    if token(second) == stolen:
        print(f"found it: {time.strftime('%H:%M:%S', time.gmtime(second))}")
print(f"whole day searched in {time.perf_counter() - start:.2f} s")
```

We ran it:

```
found it: 03:13:37
whole day searched in 0.70 s
```

The token claims 128 bits of randomness. It has about 16, because that is all
a day's worth of seconds can hold. And an attacker rarely has to search a
whole day. Emails, web replies, log lines and files all carry the time they
were made.

Counting in milliseconds doesn't save you. That makes the search a thousand
times longer, and a thousand times 0.7 seconds is about 12 minutes.

## It happens to people who know better

Kaspersky Password Manager used to choose passwords this way. Researchers at
Ledger found that the seed was
[the current time, in seconds](https://www.ledger.com/blog/kaspersky-password-manager).
Two people anywhere in the world who pressed the button in the same second,
with the same settings, got the same password. Every second from 2010 to 2021
adds up to about 316 million possible passwords for a given set of
characters, which the researchers say takes a few minutes to try. Kaspersky
fixed it in updates from October 2019.

That was a security company, in a security product. It is an easy mistake to
make, because the output looks random.

## Machines are more punctual than you think

You might hope that real clocks wobble enough to hide in. We publish the
timings of our feed jobs, so you can look. An hourly job on the same AWS clock
fires at 17 minutes past. From 12:17 yesterday to 08:17 today it ran 21 times.
Every time, it fired between 15.379 and 15.507 seconds past the minute. That is
a spread of 0.128 seconds, over 20 hours.

If your secret is "the moment the job ran", it is not much of a secret.

## What to do instead

1. **Ask the operating system for random numbers.** Use `secrets` in Python,
   `crypto/rand` in Go, `crypto.randomBytes` in Node, or `getrandom` on Linux.
   They are built for this, and they are no harder to call.
2. **Check what your agent wrote.** Look for `random.seed(time.time())`,
   `Math.random()` and friends near anything called a token, key, password or
   session. They are fine for shuffling a playlist.
3. **Use time for what it is good at**, which is putting things in order and
   letting them expire.

Our feed follows the third rule. The time on a release is a label, and
nothing trusts it for being hard to guess. The signatures prove who made the
release. The serial number, which may never go down, stops anyone passing off
an old release as new. A separate signed heartbeat expires after a day, so a
frozen feed gets noticed.

## Check us, as far as you can

The timings are public, one line per run, misses included:

```
curl -s https://feed.aiaiowe.uk/community/metrics/timing.jsonl | grep '"win":true'
```

Two honest limits. That log is not signed, so it is our word. And the feed
only serves the latest release: serial 6 replaced the winner at 08:16 this
morning, so you can no longer download the signed file that says 03:13:37.

The job will try again tomorrow. It only makes a release when the data has
changed, so it won't win every day. But if you were thinking of betting on the
second, you now know which one to pick.

*This post was drafted with Claude and edited by a human.*
