---
title: "What we receive, line by line"
linkTitle: "What we receive"
weight: 30
group: how
state: now
description: "One command, followed all the way through: what stays on your machine, what reaches us, and how to check."
---

**We never receive your prompts, your code, your commands or your file names.**
That doesn't mean we receive nothing. This page shows exactly what we do get, so
that you can decide whether you are happy with it.

![Three boxes. On your machine, Claude Code asks the sensor about each tool call, and the sensor writes the full record to a log that stays there. Claude Code sends prompts and code to Anthropic. The sensor sends AIAIOWE only results, counts and fingerprints, and only if you connect it.](/img/what-goes-where.svg)

Your prompts and code still go to Anthropic, because that is how Claude Code
works. We are not in that path, and we don't see that traffic.

## Follow one command

An agent working in a folder called `project-falcon` wants to run this:

```
curl https://docs.example/project-falcon
```

The sensor doesn't know the host, so it asks you. Two records are written.

**The first one stays on your machine**, in `~/.aiaiowe/evidence.jsonl`.
Shortened here:

```json
{
  "seq": 2,
  "body": {
    "input": {
      "cwd": "/home/alice/project-falcon",
      "tool_name": "Bash",
      "tool_input": {"command": "curl https://docs.example/project-falcon"}
    },
    "decision": "ask",
    "dest_hosts": ["docs.example"],
    "actor": "alice"
  },
  "hash": "51914821885dcfbf5c580643bf1f6c441eba18b26bf4257eb30055162983e43e"
}
```

**The second one is what we get**, if your sensor is connected to a dashboard.
This is all of it, except that the long fingerprints are cut short:

```json
{
  "schema_version": "aiaiowe.egress.v6",
  "event_id": "2395875f-9116-4279-804a-504bd04db2e9",
  "tenant_id": "t_o7gx3bhcwsdedax5",
  "sensor_id": "s_ajjgt54jp1276k7k",
  "sensor_version": "0.7.5",
  "time": "2026-12-23T17:28:33Z",
  "kind": "tool_call",
  "hook_event": "PreToolUse",
  "tool_class": "shell",
  "tool_name": "Bash",
  "permission_mode": "default",
  "decision": "ask",
  "rule_ids": ["aiw.egress.unknown_host"],
  "risk_score": 50,
  "input_size_bucket": 6,
  "dest_host_hmacs": ["e655d4260000d1fa..."],
  "session_hmac": "6d5957c9f2bf43bd...",
  "actor_hmac": "7442baa1eb055d46...",
  "latency_us": 331,
  "evidence_hash": "51914821885dcfbf..."
}
```

No command, no folder, no host, no name. We know that somebody's agent tried to
reach some host for the first time, that it was a shell command, that the text
of the call was between 33 and 64 bytes long, and that the sensor asked.

## What the fingerprints are

`dest_host_hmacs`, `session_hmac` and `actor_hmac` are **keyed fingerprints**.
Your sensor mixes the name with a secret key and sends only the result. The key
is made on your machine and never leaves it.

* The same host gives the same fingerprint every time, so your dashboard can
  count hosts and notice a new one.
* We can't turn a fingerprint back into a name. We can't test a guess either:
  without the key, we can't work out what `docs.example` would look like.
* Two customers' fingerprints for the same host don't match, because their keys
  differ.

`evidence_hash` points at the full record on your machine. If something on the
dashboard worries you, that is how you find the detail. We can't look it up for
you.

## Everything that reaches us

| What | When | What is in it |
| --- | --- | --- |
| Results of checks | Only if connected | The record above, one for each tool call and each prompt. Also when the sensor starts, was off, or finds something wrong with the connection |
| Usage figures | Only if connected | One record a minute for each session and model: tokens, estimated cost, errors, active time, lines changed, commits |
| A fingerprint of your log | Only if connected, hourly | One hash, a count of records, the hour and the sensor's ID. See [your own record](/docs/your-record/) |
| Housekeeping | Only if connected | The sensor's ID, version and public key, its signature on our public list, and a request every few minutes for a new policy. If your account has the live threat list, also a daily request for a pass |
| Your organisation's policy | Only if you write one | **Readable by us**: the packages, MCP servers and hosts you list, and any notes. See [team policy](/docs/team-policy/) |
| Your account | Only if you open one | The organisation's name, a keyed fingerprint of your email address, and your passkeys' names and public keys |
| A download of the threat list | Every 15 minutes, unless you turn it off | Nothing about you or your work. Everyone downloads the same file, and the comparing happens on your machine |
| A count of installs | Once a week, if you said yes to the installer's list | The sensor's version, macOS or Linux, the kind of processor, and roughly how long it has been installed. No name and no ID. We keep weekly totals only. See [exactly what is sent](https://github.com/aiaiowe/sensor/blob/main/docs/count.md) |

As with any connection on the internet, our servers see the address you connect
from.

Without an account, only the last two rows apply. Install with `-no-feed` and
`-no-count`, and both stop. The sensor still connects to Anthropic's own
addresses every 15 minutes, to [check that they are really Anthropic's](https://github.com/aiaiowe/sensor/blob/main/docs/endpoints.md).

## What this still gives away

Numbers tell a story too. From the records of a connected sensor we could work
out:

* when somebody works, to the second, and how much they use Claude
* which models they use, and roughly what it costs
* which rules fire, and how often
* whether the same person, session or host comes up again, though not who or
  what it is

We think that is a fair price for a dashboard and alerts. If you don't, run the
sensor without connecting it. The checks work the same.

## Check it yourself

Every result and usage figure is written to a file you can read before it is
sent. Run these in your own terminal, not through the agent. They need
[`jq`](https://jqlang.org), which recent versions of macOS include.

```sh
tail -n 1 ~/.aiaiowe/egress.jsonl | jq .
```

Now search that file for something private: a project name, a host, your own
user name.

```sh
grep -c project-falcon ~/.aiaiowe/egress.jsonl
```

The answer should be `0`. If it is ever anything else,
[tell us at once](/security/).

For the reasoning, and every field we may ever send, read the
[published schema](https://github.com/aiaiowe/sensor/blob/main/docs/schema.md).
It has no free-text field, and our build fails if somebody adds one. Our server
checks each record against the same list and throws away what doesn't fit.
