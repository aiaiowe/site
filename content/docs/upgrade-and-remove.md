---
title: "Upgrade, repair or remove"
weight: 25
group: start
state: now
description: "One command for each, what is kept, and what happens if an upgrade fails."
---

The sensor never upgrades itself. A new version runs only after you install it.
To see which version is running, use `aiaiowe-sensor check`.

## Upgrade

With Homebrew:

```sh
brew update && brew upgrade aiaiowe-sensor && aiaiowe-install
```

Without it:

```sh
curl -fsSLO https://github.com/aiaiowe/sensor/releases/latest/download/install.sh
less install.sh
sh install.sh
```

You see what will change and are asked first, as on the first install. The new
version is tested before it replaces the old one. If it doesn't start, the old
one is put back.

For a second or two, while the sensor restarts, Claude Code refuses shell, web
and MCP calls. Try again and carry on.

**Why does Homebrew need a second command?** Homebrew's folders belong to you, so
an agent running as you can write to them. The copy that runs has to be one the
agent can't change. So Homebrew only downloads, and `aiaiowe-install` checks our
signature and puts the sensor where only an administrator can touch it.

## Go back to the version before

```sh
aiaiowe-install -rollback
```

Without Homebrew, it is `sh install.sh -rollback`.

## Repair

Run the installer again: `aiaiowe-install`, or `sh install.sh` without Homebrew. If the same version is running and every file is as it
should be, it says so and changes nothing. If not, it lists what is wrong and
offers to put it right. Add `-repair` to put every file back anyway.

## Remove

With Homebrew:

```sh
aiaiowe-uninstall
brew uninstall aiaiowe-sensor
```

Keep that order. `brew uninstall` on its own removes the download and leaves the
sensor running.

Without Homebrew:

```sh
sh /usr/local/libexec/aiaiowe/uninstall.sh
```

If that file isn't there, you have an older version. Download the script instead:

```sh
curl -fsSLO https://github.com/aiaiowe/sensor/releases/latest/download/uninstall.sh
less uninstall.sh
sh uninstall.sh
```

It shows what it will remove and asks. Your own Claude Code hooks and status line
start working again.

**Your log and keys are kept**, in `~/.aiaiowe`. Add `-purge` to delete them too.
That can't be undone.

If you had an account, delete it on the dashboard, under **Account**. That erases
your figures there and then. Encrypted backups of them are gone within 35 days.

## If an upgrade goes badly wrong

If neither version will start, the installer disconnects Claude Code from the
sensor, so that you can keep working. It tells you that **no checks are
running**. Fix the cause and run the installer again.

[Everything the installer touches](https://github.com/aiaiowe/sensor/blob/main/docs/upgrade.md)
