---
title: "Install the sensor and check it works"
linkTitle: "Install and check"
weight: 10
group: start
state: now
description: "Ten minutes, one test that cannot hurt you, and a list of everything that changes on your machine."
---

The sensor is a small program that runs on your own machine. Claude Code asks
it about each tool call before running it. The sensor answers "stop", "ask the
person" or nothing at all. It never answers "allow", so Claude Code's own
permission prompts still apply.

You don't need an account. Without one, the sensor sends us no results and no
usage figures.

## Before you start

* macOS 13 or later, Linux, or Windows with WSL2 (Ubuntu, with systemd on)
* Claude Code 2.1.295 or later: check with `claude --version`
* An administrator password for the machine
* On Linux and WSL2: `curl` and OpenSSH 8.2 or later

**Know this first.** Once it is installed, Claude Code runs only the sensor's
hooks. Your own hooks, plugin hooks and status line stop working, and so does
`/goal`. That is on purpose: an agent can write a hook, so a hook must not be
able to stand in for the checks. If you depend on your own hooks, wait.

## 1. Install it

**On a Mac with Homebrew:**

```sh
brew install aiaiowe/tap/aiaiowe-sensor && aiaiowe-install
```

Use the full name, `aiaiowe/tap/aiaiowe-sensor`. Homebrew refuses the short one
on a machine that has not seen it before. The first command only downloads. The
second one installs.

**On Linux, WSL2, or a Mac without Homebrew:**

```sh
curl -fsSLO https://github.com/aiaiowe/sensor/releases/latest/download/install.sh
less install.sh
sh install.sh
```

Please do read it. Piping a script from the internet straight into a shell is
one of the things the sensor blocks.

## 2. Read what it will change, then decide

Before anything changes, the installer checks our signature on the files and
shows you a short list:

```term
It checks each command Claude Code wants to run, and stops the dangerous ones.

This will:
  1  put the sensor in /usr/local, owned by root, so an agent cannot change it
  2  keep it running in the background, as you
  3  keep its settings, keys and log in ~/.aiaiowe
  4  download a signed list of known-bad hosts every 15 minutes
     (our server sees your internet address, nothing about your work)
  5  connect Claude Code to it, in ~/.claude/settings.json and
     '/Library/Application Support/ClaudeCode/managed-settings.json'

What you will notice in Claude Code:
  -  your own hooks, plugin hooks and status line stop working, and so does /goal
  -  if the sensor is not running, shell, web and MCP calls are refused
```

Then it asks `[Y]es, [n]o, or [w]hy`. Press `w` to see every file, with the
reason for each. `n` changes nothing.

The sensor also connects to Anthropic's own addresses every 15 minutes, to
[check that they are genuine](https://github.com/aiaiowe/sensor/blob/main/docs/endpoints.md).
`-no-feed` doesn't stop that. To turn it off, set `"disabled": true` in the
`endpoint` section of `~/.aiaiowe/sensor.json` and restart the sensor.

What it did is written to `/var/log/aiaiowe-changes.log`. You can read that
file, and so can an agent, but only an administrator can change it.

| Option | What it does |
| --- | --- |
| `-dry-run` | Checks the signature, shows the full list and stops |
| `-no-feed` | Doesn't download the list of known-bad hosts and packages |
| `-no-managed` | Leaves Claude Code's managed settings alone. You connect it yourself |
| `-code CODE` | Connects the sensor to a dashboard. You need an account for this |

Options work the same with `aiaiowe-install` and `sh install.sh`.

## 3. Check it

```sh
aiaiowe-sensor check
```

The sensor is asked about a command it must refuse. Nothing is run.

```term
\e[1;32mRUNNING\e[0m  aiaiowe-sensor 0.7.5 on http://127.0.0.1:47811

\e[1;30;43m CANARY TEST \e[0m  Asking the sensor about a harmless command. Nothing is run.
\e[1;31mBLOCKED\e[0m  echo rm -rf ~
         Recursive delete of a home, system or whole project folder is blocked by AIAIOWE policy. [aiw.bash.destructive]
\e[1;30;42m CANARY TEST PASSED \e[0m  The sensor refused it, as it should.

\e[1;32mWIRED\e[0m    Claude Code sends tool calls to this sensor. The setting is in this file:
         '/Library/Application Support/ClaudeCode/managed-settings.json'
```

You want to see both `CANARY TEST PASSED` and `WIRED`. If it says `Claude Code
is not covered`, the sensor runs but Claude Code is not asking it anything.

## 4. See it in Claude Code

Restart any open Claude Code sessions, then ask Claude to run exactly this:

```
echo rm -rf ~
```

It should be refused with `aiw.bash.destructive`. The word `echo` matters: if
the sensor were not working, the command would print some text and delete
nothing. **Never test a guard with a command you would regret.**

## If something goes wrong

* **"managed-settings.json is not ours".** Your machine already has managed
  settings, probably from your IT team. The installer leaves them alone and
  tells you which file to merge in by hand.
* **Claude Code refuses every shell command.** The sensor is not running. Run
  the installer again: it finds what is wrong and offers to put it right.
* **You want it gone.** See [upgrade, repair or remove](/docs/upgrade-and-remove/).

## What it does not cover

* **Claude in the cloud.** Tasks that run on Anthropic's machines don't read
  the settings on yours. That includes new Cowork tasks on Pro, Max and Ultra.
* **Every trick.** The sensor reads commands. It is a tripwire, not a sandbox.
  Use it together with Claude Code's own
  [sandbox](https://code.claude.com/docs/en/sandboxing), from sensor version
  0.13.1. With an older version, leave that sandbox off: it cuts the sensor
  off, so files are read unchecked and every command is refused. We publish
  [what it catches and what it doesn't](https://github.com/aiaiowe/sensor/blob/main/docs/detection.md).
