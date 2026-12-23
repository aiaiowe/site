---
title: "Set one policy for a team"
linkTitle: "Team policy"
weight: 70
group: team
state: hosted
description: "Write the rules once, approve them with your own passkey, and let every sensor check your signature."
---

A policy is one set of rules for every sensor in your organisation: which
packages, which MCP servers, which hosts. You write it on the dashboard. Your
admins approve it with their passkeys. We add a second signature. A sensor uses
it only if **both** are there.

A policy can say `deny`, `ask`, `record` or `none`. There is no `allow`, so it
can never answer a permission prompt for you. It can't switch off the
[built-in safety rules](https://github.com/aiaiowe/sensor/blob/main/docs/policy.md#precedence).

**Before you start:** at least one connected sensor, and two passkeys on
different devices. If those are new to you, read [Passkeys](/docs/passkeys/)
first.

## 1. Register your admins

On **Policy**, type a name such as "Alice, security key" and press **Register a
passkey**. Do that for each admin, and for each admin's spare.

Then choose how many must approve. With one, a lost or stolen passkey is enough
to matter. With two, nobody can change the rules alone. You need at least one
more passkey than that number, or losing one locks you out.

## 2. Write a draft

Start in `monitor` mode. Nothing on your lists is blocked. The sensors only
write down which of your rules matched. Replace the starter text on the page with
your own version of this:

```json
{
  "packages": {
    "mode": "monitor",
    "default": "none",
    "rules": [
      {"eco": "npm", "name": "left-pad", "action": "ask", "reason": "Use padStart instead"},
      {"eco": "pypi", "name": "requests", "versions": "<2.32.0", "action": "deny", "reason": "Too old"}
    ]
  },
  "rules": {
    "egress_allow": ["github.com", "*.github.com", "registry.npmjs.org", "pypi.org", "files.pythonhosted.org"]
  },
  "claude_code": {}
}
```

`default` is what happens to a package you didn't list.

**Three things catch people out:**

* **`monitor` covers packages and MCP servers only.** Everything under `rules`
  and `claude_code` applies at once.
* **Your `egress_allow` replaces the one on each machine.** Leave it empty and
  every developer is asked about every host, GitHub included, the first time.
* **Leave out the `mcp` section until your list is ready,** then go straight to `enforce`.
  An `mcp` section takes over from each machine's own list of approved servers.
  [Step 6](#6-turn-it-on) shows one.

We can read what you write here, notes included. Don't put secrets in it.

## 3. Read it, then approve

Press **Save draft**. Read the document on the page, then press
**Approve with my passkey**. If two approvals are needed, the second admin does
the same. Any change to the draft clears the approvals.

When there are enough, it is published. Sensors pick it up in about 5 minutes.

## 4. Pin your admins

The **Policy** page now shows an **admin set fingerprint**. Put it in
`~/.aiaiowe/sensor.json` on each machine:

```json
"policy": {"admin_pin": "the 64 characters from the Policy page"}
```

If the file already has a `policy` section, add the line to that.

Now a new sensor accepts its first policy only from your admins. Without the
pin, it trusts whichever admins it is shown first, and it is our server that
shows them. After you change who your admins are, use the new fingerprint for
new machines.

## 5. Check what arrived

Don't rely on the dashboard for this. On one of your machines:

```sh
p=~/.aiaiowe/policy/$(cat ~/.aiaiowe/policy/current)
aiaiowe-sensor verify-policy -tenant t_YOUR_ACCOUNT_ID "$p"
jq '{rules, packages, mcp, claude_code}' "$p/policy.json"
```

The second line checks every signature. The third shows the rules that are
really in force. Your account ID is on the **Account** page.

## 6. Turn it on

Leave the packages in `monitor` for a week or two. On the dashboard, look at the
findings whose names start with `aiw.policy.`, and add what your team needs. Then
change `monitor` to `enforce`.

When you know which MCP servers your team uses, list them by address:

```json
"mcp": {
  "mode": "enforce",
  "default": "deny",
  "servers": [
    {"url": "https://mcp.example.com/*", "action": "none"}
  ]
}
```

A server on the list with `none` is fine to use. Everything else is
stopped, but only because of `"default": "deny"`, so don't leave that line out.
Save, read and approve, as before.

## Good to know

* **A policy lasts 90 days at most.** After that, sensors keep using it and
  report that it is out of date. They never fall back to no policy.
* **Changing the admins takes both groups.** The old admins and the new ones each
  have to approve.
* **Claude Code's own settings need one more step.** To deliver what is under
  `claude_code`, run the installer once on each machine with `-policy-helper`.
* **A developer can make their own rules stricter,** never looser.
* **Packages are checked in install commands.** An edit to `package.json` isn't
  checked yet.

[The full format, and the order in which rules win](https://github.com/aiaiowe/sensor/blob/main/docs/policy.md)

## Send alerts to your own SIEM

This part needs no account and works today. In `sensor.json`:

```json
"siem": {
  "syslog": {"network": "tls", "address": "siem.example.com:6514"},
  "min_score": 40
}
```

Restart the sensor, and findings arrive as CEF. A webhook and OCSF are
[available too](https://github.com/aiaiowe/sensor/blob/main/docs/schema.md#3-siem-export).
Commands and prompts are never sent. Host names and user names are left out
unless you add `"include_local_context": true`.
