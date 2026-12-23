---
title: "Your own record, and how to prove it wasn't changed"
linkTitle: "Your own record"
weight: 40
group: how
state: now
description: "Where the full log lives, how to read it, how to test it, and what our public log adds."
---

The sensor writes down every tool call it checks, in full, on your machine. We
don't have a copy. That leaves two questions: how do you read it, and why should
anyone believe it?

## Read it

The log is `~/.aiaiowe/evidence.jsonl`, one record per line. Use your own
terminal. To see the last 20 calls that a rule had something to say about:

```sh
jq -c 'select(.body.hits != null) | {decision: .body.decision, tool: .body.input.tool_name, input: .body.input.tool_input, why: [.body.hits[].Reason]}' ~/.aiaiowe/evidence.jsonl | tail -20
```

```json
{"decision":"ask","tool":"Bash","input":{"command":"curl https://docs.example/project-falcon"},"why":["Network destination is not on the AIAIOWE egress allow-list."]}
{"decision":"deny","tool":"Read","input":{"file_path":"/home/alice/.ssh/id_ed25519"},"why":["Access to credential files is blocked by AIAIOWE policy."]}
```

**Treat this file as private.** It holds your prompts and commands in plain
text. Only your user account can read it, but it is not encrypted yet.

## Test it

Each record carries a fingerprint of the one before it, like links in a chain.
Change one and every later link stops fitting.

```sh
aiaiowe-sensor verify-evidence ~/.aiaiowe/evidence.jsonl
```

```term
ok: 7 records, chain intact
```

Don't take our word for it. Change one word in a copy and test that:

```sh
sed 's/project-falcon/project-eagle/' ~/.aiaiowe/evidence.jsonl > /tmp/copy.jsonl
aiaiowe-sensor verify-evidence /tmp/copy.jsonl
```

```term
aiaiowe-sensor: chain broken after 1 good records: record 2: hash mismatch
```

Use a word that is really in your log, or nothing will change. Then delete the copy:

```sh
rm /tmp/copy.jsonl
```

## Why a chain is not enough

Somebody with your laptop could throw the whole log away and write a new one,
with every link in order. The chain alone can't show that.

So once an hour, a connected sensor sends us one fingerprint of the whole log.
We put it in a public list that can only be added to. A log rewritten later no
longer matches the fingerprint that was published.

**And if we cheat?** Every connected sensor also checks the list, for everyone.
It keeps the last version it saw, and signs the next one only if nothing in the
old one has changed. If we rewrote the list, or showed two customers different
versions, a sensor that saw both would notice and stop signing. You don't have
to trust us. You are checking us, and so is everybody else.

The list holds fingerprints only. Nobody can learn anything about your work from
it.

## Check your receipts

For each hourly fingerprint, your sensor stores a receipt that proves it is in
the list. This checks them all, without the internet:

```sh
aiaiowe-sensor verify-receipts -config ~/.aiaiowe/sensor.json
```

Hand an auditor your log and your receipts, and they can run both checks
themselves. A sensor that isn't connected to a dashboard has no receipts.

## What this does not prove

* **That nothing happened off the record.** If the agent runs where the sensor
  isn't, there is nothing to find. When the sensor itself was off, it writes
  down the gap when it comes back.
* **The last hour.** Records since the last fingerprint could still be removed
  from the end.
* **That two versions will always meet.** If we kept some customers apart for
  ever, no single sensor would see both versions. We plan to add independent
  witnesses.
* **That anybody outside has checked our design.** An external review hasn't
  happened yet.

## Coming later

**Not built yet:** an encrypted copy of the full log, for people who need to
keep evidence away from the laptop. The key will be split three ways, between
you, us and an independent escrow holder, and it will take two of the three to
open it. We will not be able to open it alone.

[How the public list works](https://github.com/aiaiowe/sensor/blob/main/docs/transparency-log.md)
