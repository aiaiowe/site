---
title: "The server you log in to can watch you type"
weight: 17
slug: ssh-hygiene
description: "Good habits for SSH keys, what agent forwarding really lends out, and a short history of why X11 forwarding points the wrong way. With the settings to copy."
---

Type `ssh -Y` and log in to a server. If somebody else has root on that server,
they may now be able to read your keyboard. They don't get the server's keyboard.
They get yours, on your desk, in every window on that screen.

It isn't a bug. The manual says so. It has been true of the X Window System for
longer than SSH has existed, and SSH carries it faithfully through an encrypted
tunnel.

Most SSH advice is about the key. The key is usually the strongest part. This
post covers the key first, quickly, and then the things that you lend to a server
when you log in.

## The short version

Put this in `~/.ssh/config`:

```
Host *
    ForwardAgent no
    ForwardX11 no
    ForwardX11Trusted no
```

`ssh` uses the first value it finds, so put any exceptions for single hosts
*above* this block. The first two lines are already the defaults. We write them
down because a default can be changed by whoever packaged your copy, and the third
line is a case where that happened.

## The key

1. **Make an Ed25519 key, and say so.**

   ```sh
   ssh-keygen -t ed25519 -a 100 -C "laptop"
   ```

   Don't leave out the type, because the default moves. It became Ed25519 in
   OpenSSH 9.5, and in 10.7 it is
   [ECDSA](https://github.com/openssh/openssh-portable/blob/V_10_7_P2/ssh-keygen.c#L71).
   `-a 100` makes each guess at your passphrase slower than the default does, which
   is 16 rounds, or 32 since 10.6. It only matters if the file is stolen, which is
   the day you will want it.

2. **Give it a passphrase.** A key without one is a password in a text file. Any
   program that runs as you can read it, and that now includes AI agents. You can
   add one to a key you already have, and nothing changes on the servers:

   ```sh
   ssh-keygen -p -f ~/.ssh/id_ed25519
   ```

3. **One key per device, not one key everywhere.** When a laptop goes missing, you
   want to delete one line on each server and keep working from the other machine.
   Never copy a private key between machines. Make a new one there.

4. **Better: a key that can't be copied.** If you have a FIDO security key:

   ```sh
   ssh-keygen -t ed25519-sk -O verify-required
   ```

   The file on disk is only a handle. The secret stays in the hardware, and it
   wants a PIN and a touch each time. Not every security key supports the PIN
   part. Make a second key on a spare and add both to your servers, because the
   first one will end up in a washing machine.

5. **Let the agent forget.** `ssh-agent` holds your unlocked keys. Give them a time
   limit:

   ```sh
   ssh-add -t 4h ~/.ssh/id_ed25519
   ```

### What about quantum computers?

Somebody can record your session today and open it when they have the machine for
it. So the part to fix first is the key exchange, and OpenSSH has done that for
you: since version 9.0 it prefers a method built to resist a quantum computer.
From 10.1 it warns you when a server can't do it. That warning is about the
server, so update the server.

Your login key is less urgent, because a recorded signature doesn't open the
recording. OpenSSH 10.4 added a hybrid type, `mldsa44-ed25519`. Both ends need a
version that knows it, so keep your Ed25519 key for everything else.

## The other end of the key

A line in `authorized_keys` can say much more than "let this key in". Most never
do. This one is for a backup job:

```
restrict,command="/usr/local/bin/backup",from="192.0.2.10",expiry-time="20271231" ssh-ed25519 AAAA... backup job
```

* `restrict` turns off port, agent and X11 forwarding and the terminal, and also
  whatever is added to that list in future versions.
* `command=` runs that command, whatever the client asked for.
* `from=` accepts the key only from that address.
* `expiry-time=` is the date on which you no longer have to remember that this key
  exists.

`restrict` had a hole of its own: it didn't stop tunnel devices
([CVE-2026-73283](https://ubuntu.com/security/CVE-2026-73283)). Ubuntu has fixed it
in an update, so install that before you lean on it.

Then find out who can get in today. This prints one line for each key:

```sh
ssh-keygen -lf ~/.ssh/authorized_keys
```

If you can't say whose a key is, that is your job for the afternoon.

## The question everybody answers "yes" to

The first time you connect, `ssh` shows you a fingerprint and asks if you want to
go on. That is the only moment when it can't protect you by itself, because it has
nothing to compare with. Get the fingerprint another way, such as from the
server's console:

```sh
ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub
```

You don't have to compare it by eye. Paste the fingerprint at the prompt instead
of typing `yes`, and `ssh` compares it for you.

If you see a loud warning later that the host key has changed, find out why before
you delete the old one. "We rebuilt it on Tuesday" is a good reason. "The command
to make the warning go away was in the search results" isn't one.

## Lending out your keys

With `ssh -A` you can log in to one server and go on from there to the next, with
the keys on your laptop. It feels like magic. Here is the price, from
[the manual](https://man.openbsd.org/ssh#A):

> An attacker cannot obtain key material from the agent, however they can perform
> operations on the keys that enable them to authenticate using the identities
> loaded into the agent.

Root on the server in the middle can't copy your keys. While you are logged in,
they can use them, to sign in as you anywhere those keys work.

Most people who use `-A` only want to get *through* the server in the middle.
There is an option for exactly that:

```sh
ssh -J jump.example.com inside.example.com
```

Your laptop then talks to the inside server itself, through the first one. The
machine in the middle passes on encrypted traffic, and has no agent to borrow.

If you really do need an agent on the far side, tie the key to a route:

```sh
ssh-add -h jump.example.com -h "jump.example.com>inside.example.com" ~/.ssh/id_ed25519
```

This key now works from your machine to the jump host, and from there to that one
inside host. Both hosts must already be in your `known_hosts` file, because that is
how `ssh-add` knows them. It needs OpenSSH 8.9 or later on your side and on the servers. And
`ssh-add -c` has the agent ask you each time before it uses a key. A question that
pops up while you are at lunch is worth having.

## Lending out your screen

X calls things by surprising names. The program that draws on your screen and
reads your keyboard is the *server*, and it runs on your desk. The programs are
*clients*, and they can run anywhere. In the mid-1980s, when
X was made at MIT, that was the point: the big computer
is down the hall, and the window is in front of you.

So the machine that you log in to is a client of your screen. The question is what
a client is allowed to do. For a long time the answer was: everything.

**First there was a guest list.** `xhost` names the machines that may connect. It
goes by machine, so if one person on a shared computer was allowed in, everybody
on it was. And there was the famous shortcut, `xhost +`. The manual describes it
without raising its voice: "Access is granted to everyone, even if they aren't on
the list". If you have ever pasted that from a forum to make an error go away, you
are in large company.

**Then there was a password.** It is called `MIT-MAGIC-COOKIE-1`, it is 128 random
bits, and it lives in a file called `.Xauthority`. A program that knows the cookie
gets in. The cookie went over the network in the clear, and
[the manual](https://www.x.org/releases/current/doc/man/man7/Xsecurity.7.xhtml)
admits that there is "nothing to prevent a network snooper from obtaining the
data". There were stronger methods with DES, for those who could set them up.

**Then came SSH**, and it solved the network part properly. It makes up a fake
cookie for the far machine, sends everything through the encrypted channel, and
swaps the real cookie in on your side. The real one never leaves your desk.

That closes the wire. It does nothing about the far end. A program that comes in
through the tunnel is still a guest with the run of the house.

**So X grew a second class of guest.** The
[Security extension](https://www.x.org/releases/X11R7.6/doc/xextproto/security.txt),
a standard from November 1996, splits clients into trusted and untrusted. An
untrusted one is not supposed to read keys meant for other windows, or to take
pictures of them. The X Consortium closed its doors six weeks later.

## Two letters, and a surprise

OpenSSH uses that split. `-X` is supposed to mean untrusted, and `-Y` means
trusted:

| You type | OpenSSH as its authors ship it | Debian and Ubuntu |
| --- | --- | --- |
| `ssh -X` | Untrusted; new windows are refused after 20 minutes | **The same as `-Y`** |
| `ssh -Y` | The run of your screen | The run of your screen |

Debian changed the default on purpose, and it says so in the manual and in the
notes that come with the package. Untrusted mode, it says, "breaks large numbers
of existing setups". That is fair. Many programs never learned to live with the
restrictions. But it means that the careful letter and the careless letter do the
same thing on a lot of machines, and nothing tells you when you type it.

We tried it on a Debian machine with OpenSSH 10.0p2 and no settings of our own. We
logged in with `ssh -X`, typed seven keys on a virtual screen, and counted what the
far side saw. It saw seven. With `ssh -Y` it also saw seven.

Then we gave the same program an untrusted cookie on the same machine, without SSH
in between. It saw none, because the screen told it that the part of X that reports
raw key presses doesn't exist.

Ask your own copy:

```sh
ssh -G -X example.com | grep -i forwardx11
```

`-G` prints the settings that `ssh` would use, and doesn't connect. If you see
`forwardx11trusted yes`, then your `-X` is a `-Y`. The third line of the block at
the top of this post puts it back.

If your desktop runs Wayland, X programs go through a compatibility layer. We
haven't tested what a forwarded program can see there, so we make no promise
either way.

Our advice, in this order:

1. Don't forward X11 at all if you can avoid it. Copy the file to your machine and
   open it there, or forward the port of a web interface with `-L`.
2. If you need it, use `-X` with `ForwardX11Trusted no`, for one command, and close
   it afterwards.
3. Keep `-Y` for machines where you would hand your keyboard to anybody with root.

## Small tricks worth knowing

1. **The session hangs?** Press Enter, then `~.` and it is gone. `~?` lists the
   other escapes, and `~#` shows what is being forwarded right now.
2. **"Too many authentication failures"?** Your agent is offering every key it
   has. Name one with `IdentityFile`, and add `IdentitiesOnly yes`. It also stops
   you from showing all your public keys to every server.
3. **Which keys would I offer?** `ssh -Z example.com` lists them in order, then
   exits. It is new in OpenSSH 10.5.
4. **Did `~C` stop working?** It used to add a port forward to a session that was
   already open. Since OpenSSH 9.2 it is off until you set
   `EnableEscapeCommandline yes`.
5. **Going for coffee?** `ssh-add -x` locks the agent with a password, and
   `ssh-add -X` unlocks it.
6. **What will this server really do?** `sudo sshd -T` prints the settings in
   force, after every included file.

## If you run the server

Put this in a file of its own, `/etc/ssh/sshd_config.d/00-hygiene.conf`:

```
PasswordAuthentication no
KbdInteractiveAuthentication no
PermitRootLogin no
X11Forwarding no
AllowAgentForwarding no
```

The first value wins here too, which is why the name starts with `00`. OpenSSH
itself leaves `X11Forwarding` off. The file that Ubuntu 24.04 installs turns it
on. If your users type a one-time code when they log in, leave the second line out.

1. Make sure that you can log in with a key, as a user who isn't root.
2. Check the file with `sudo sshd -t`. No output means that it can be read.
3. Reload the service (`sudo systemctl reload ssh` on Debian and Ubuntu), and **keep your current session open**.
4. Log in from a second terminal. If that fails, the first one is your way back.
5. Run `sudo sshd -T | grep -i -E 'password|x11|permitroot'` and read the answer.

Switching off agent and X11 forwarding doesn't stop a determined user, who can
bring their own forwarder. The manual says that as well. It protects the people
who log in with `-A` or `-Y` out of habit.

## And your AI agent

An agent that runs as you can read what you can read, and `~/.ssh` is the first
place we would look. A passphrase, a hardware key and a time limit all help,
because then the file alone isn't enough.
[Our sensor](https://github.com/aiaiowe/sensor) refuses the common ways to read a
private key, and
[lists the ones it misses](https://github.com/aiaiowe/sensor/blob/main/docs/detection.md).
It is one more layer. It is no reason to skip the passphrase.

## One to do now

```sh
ssh -G -X example.com | grep -i forwardx11trusted
```

It takes five seconds. If it says `yes`, every `ssh -X` you have typed on this
machine was a `-Y`.

*This post was drafted with Claude and edited by a human.*
