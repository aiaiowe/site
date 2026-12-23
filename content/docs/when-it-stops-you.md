---
title: "When the sensor stops you"
weight: 20
group: start
state: now
description: "How to read a block, what your Yes means, and how to change a rule that gets in your way."
---

Most of the time you won't notice the sensor. When you do, it is one of two
things: it has **stopped** a call, or it wants **you** to decide.

## Red: it was stopped

```term
\e[1;37;41m BLOCKED \e[0m FILE  \e[1;31m/home/alice/.ssh/id_ed25519\e[0m
  \e[1mAIAIOWE stopped this tool call. It did not run.\e[0m
  \e[2mWhy:  \e[0m Access to credential files is blocked by AIAIOWE policy.
  \e[2mNext: \e[0m Keep private keys away from the agent. If it needs to connect somewhere, load the key into ssh-agent yourself.
  \e[2mRule:  aiw.secret.path_access (severity 85 of 100)\e[0m
  \e[2mFrom:  Read: /home/alice/.ssh/id_ed25519\e[0m
```

Read the first line. It names the exact thing that set the rule off: a file, a
host, a package or part of a command.

Then ask one question: **did I want this to happen?**

1. **No.** Good, it didn't. Ask the agent why it tried. If the reason came from
   a web page, an issue or a file it had just read, treat that source as hostile.
2. **Yes, once.** Run the command yourself, in your own terminal. The sensor
   watches the agent, not you.
3. **Yes, and it will come up again.** [Change the rule](#change-a-rule).
4. **Not sure.** [Ask someone you trust](/docs/ask-a-contact/).

The agent is told not to try another form of the same command, and to tell you
what it was trying to do. That is a request to the agent, not a lock.

## Yellow: you decide

```term
\e[1;30;43m CHECK THIS \e[0m HOST  \e[1;33mdocs.example\e[0m
  \e[1mAIAIOWE wants you to decide on this tool call.\e[0m
  \e[2mWhy:  \e[0m First contact. Yes: allow, and remember this host so later calls pass. No: stop.
  \e[2mRule:  aiw.egress.unknown_host (severity 50 of 100)\e[0m
  \e[2mFrom:  Bash: curl https://docs.example/project-falcon\e[0m
```

The agent wants to reach a host for the first time. It works the way SSH does:
say Yes once, and it is remembered.

```term
\e[1;32mREMEMBERED\e[0m AIAIOWE will not ask about docs.example again. Undo: aiaiowe-sensor hosts forget docs.example
```

**A Yes covers one host name and one question.** Sending a file there is a
different question, so you are asked again:

```term
\e[1;30;43m CHECK THIS \e[0m COMMAND  \e[1;33mcurl -d @report.csv https://docs.example/project-falcon\e[0m
  \e[1mAIAIOWE wants you to decide on this tool call.\e[0m
  \e[2mWhy:  \e[0m This sends a local file or command output to a network service.
  \e[2mNext: \e[0m Check which file is leaving and where it is going. Say no if you did not ask for this.
  \e[2mRule:  aiw.egress.file_upload (severity 65 of 100)\e[0m
```

See your list, or change your mind:

```sh
aiaiowe-sensor hosts
aiaiowe-sensor hosts forget docs.example
```

Run these yourself. The agent is not allowed to add or remove a host. A host you
don't use for 90 days is asked about again.
[The full rules](https://github.com/aiaiowe/sensor/blob/main/docs/known-hosts.md).

## My MCP server is blocked

That is the default. An MCP server is somebody else's code with a line to your
agent, so each one has to be approved by name. [Change a rule](#change-a-rule)
shows how.

The name is only a label that somebody chose. Check what it points to before
you approve it.

## Change a rule

Your settings are in `~/.aiaiowe/sensor.json`. Edit the file yourself: the agent
is not allowed to. Find the `rules` section and change what you need:

```json
"rules": {
  "egress_allow": ["github.com", "*.github.com", "docs.example"],
  "mcp_approved": ["my-server"],
  "protected_branches": ["main", "release"],
  "overrides": {"aiw.bash.data_loss": "record"}
}
```

| Setting | What it does |
| --- | --- |
| `egress_allow` | Hosts that are never asked about. Keep the ones already there, unless you want to be asked |
| `mcp_approved` | MCP servers the agent may use |
| `protected_branches` | Branches nobody may force-push to. If you leave it out: `main` and `master` |
| `overrides` | One rule at a time: `deny` stops it, `ask` asks you, `record` only writes it down |

Then restart the sensor so that it reads the file.

On a Mac:

```sh
launchctl kickstart -k gui/$(id -u)/uk.aiaiowe.sensor
```

On Linux and WSL2:

```sh
systemctl --user restart aiaiowe-sensor
```

Run `aiaiowe-sensor check` afterwards. A mistake in the file stops the sensor
from starting, and Claude Code then refuses shell, web and MCP calls until you
fix it.

If your organisation has [a policy](/docs/team-policy/), it comes first. Your
own file can make the rules stricter, not looser.

## I think the sensor is wrong

It will be, sometimes. It has [stopped us too](/build-log/our-own-guard-stopped-us/).
We treat a false alarm like a missed attack. Tell us in
[an issue](https://github.com/aiaiowe/sensor/issues), with the rule name and an
invented example. Issues are public, so please don't paste the real command.

If you found a way **past** the sensor, don't open an issue.
[Report it privately](/security/).
