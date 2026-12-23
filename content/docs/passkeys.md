---
title: "Passkeys: you hold the keys, we don't"
linkTitle: "Passkeys"
weight: 60
group: team
keepTables: true
state: hosted
description: "Why there is no password, why there are two kinds of passkey, how to set them up, and what happens if you lose one."
---

There is no password on an AIAIOWE account. There is nothing for you to
remember, and nothing for a thief to steal from us and use elsewhere.

## What a passkey is

A passkey is a pair of keys. The **private** half stays with you: in your
laptop, phone, password manager or security key. We get the **public** half,
which can only check a signature, not make one.

When you use it, your device asks for your fingerprint, face or PIN, and then
signs a one-time message from our site. Your fingerprint never leaves the
device. A copy of our site at another address gets nothing, because your browser
won't use the passkey there.

## Why there are two kinds

| | Sign-in passkey | Policy approval passkey |
| --- | --- | --- |
| What it does | Opens the dashboard | Approves the rules your sensors follow |
| Where you add it | **Account** | **Policy** |
| Name in your browser | "Sign in: *your organisation*" | "Policy approval: *your organisation*" |
| Can it do the other job? | No | No |
| Who checks it | Our server | Every sensor, on your own machines |

They are apart on purpose. You sign in often and without much thought. You
approve a policy rarely, and it changes what every developer's machine will do.
One tap that you make half awake must never be able to do both.

The last row is the unusual part. When an admin approves a policy, the approval
goes to your sensors along with the policy, and **each sensor checks the
signature itself**. Our server delivers it. It doesn't get to decide.

## Set up sign-in (2 minutes)

1. Open the sign-in link you were sent. It works once.
2. Go to **Account** and find **Sign-in passkeys**.
3. Type a name you will recognise, such as "Alice, MacBook", and press **Add a
   sign-in passkey**.
4. Your device asks for your fingerprint, face or PIN.
5. Sign out, then press **Sign in with passkey**. You should be straight back in.

**Then add a second one**, on something you keep somewhere else. A security key
is ideal. You can have up to 10.

If you are told that your phone already has the passkey, it probably does:
iCloud and Google copy passkeys between your devices.

To approve policies as well, see [set one policy for a team](/docs/team-policy/).

## If you lose one

**A sign-in passkey.** Sign in with another one, or with a new sign-in link.
Then remove the lost one on **Account**. It stops working at once, but a session
that is already open can last up to 12 hours.

**A policy approval passkey, and you have enough others.** Remove it on
**Policy**, then approve a new policy with the ones you still have. Until you do
that, your sensors still accept the old one.

**All of your policy approval passkeys.** Your sensors keep the policy they
have, and they will refuse any new one, including one from us. **We can't reset
this for you.** You would have to clear the stored policy on every machine and
start again. A reset button for you would be a way in for somebody else, so we
didn't build one. Register at least two, on different devices.

## What if somebody breaks into AIAIOWE?

| They could | They could not |
| --- | --- |
| Read the figures on your dashboard, and any policy you wrote | Read your prompts, code or commands. We don't have them |
| Copy your public keys, which are no use for signing in | Sign in as you anywhere else |
| Stop the service, delete your figures, or hold back new policies | Turn your sensors off. They carry on with the policy they have |
| Write a policy of their own | Get your sensors to accept it without your admins' passkeys |

Two things make the last row true, and both are up to you:

* **Tell each sensor who your admins are.** This is called pinning. Without it, a
  new sensor trusts the first set of admins it is shown.
  [How to pin](/docs/team-policy/#4-pin-your-admins).
* **Check what arrived.** The page where you read and approve a policy comes from
  our server. After an important change, read the policy on one of your own
  machines. [One command does it](/docs/team-policy/#5-check-what-arrived).

## Questions

**Can AIAIOWE staff sign in as me?** Not with your passkey. We run the server, so
we can see what is on it: the figures, not your work. That is why we hold so
little.

**Is a passkey in iCloud or Google good enough?** To sign in, yes. To approve
policies, it is as safe as that Apple or Google account. A hardware security key
is stronger, because the private half can't be copied off it.

**Why does the sign-in page know my passkey?** A cookie remembers which one you
last used in that browser. It can't sign anyone in. On a shared computer, clear
it when you are done, because it shows your passkey's name.

**Does it need JavaScript?** Only the pages that use a passkey. It is
[one short script](https://metrics.aiaiowe.uk/static/passkey.js) that you can
read.
