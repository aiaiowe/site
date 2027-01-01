---
title: "Privacy notice: the AIAIOWE service"
draft: true
---

> **Review:** draft for legal review. Fill in the operator and ICO number,
> and check the edge-server log retention before launch. Confirm whether
> the passkey cookie counts as strictly necessary under the UK cookie rules
> (PECR regulation 6) or needs consent.

This notice covers the AIAIOWE community edition service at
`metrics.aiaiowe.uk`. For this website and the
sensor's weekly count of installs, see [Privacy](/privacy/).

## The short version

* **We never receive your prompts, code, file paths or names.** Your
  sensors send counts, timings and keyed hashes only. The published
  [egress contract](https://github.com/aiaiowe/sensor/blob/main/docs/schema.md)
  lists every field.
* **We do not store your email address.** We keep a keyed hash of it
  (HMAC-SHA-256 under a server secret), which lets us recognise the address
  when you type it to sign in, and nothing else. So we cannot email you
  unless you ask for a link.
* **We keep who invited whom for 30 days only**, to remove fake accounts,
  and then delete it.
* **Passkeys: we hold the public key and the name you give it.** The
  private key, and any fingerprint, face or PIN check, never reach us.
* Two cookies at most: one keeps you signed in, and one remembers which
  passkey you last used in that browser. No tracking, no analytics, no
  advertising, no sale of data, no AI training on your data.

## Who is responsible

* For your **account** (organisation name, keyed hash of your email,
  sign-in records): **[Operator]** is the controller.
* For the **metrics your sensors send**: your organisation is the
  controller and we are its processor, under the [data processing
  terms](/legal/terms/#data-processing).

ICO registration: [number].

## What we hold, why, and for how long

| Data | Why | Lawful basis | Kept |
| --- | --- | --- | --- |
| Organisation name | To show your account | Contract | Until you delete the account |
| Keyed hash of the sign-up email | To find your account when you ask for a sign-in link | Contract | Until you delete the account |
| Second keyed hash, of the mailbox without any `+tag` | To stop one mailbox opening several accounts. It never signs anyone in | Legitimate interests (preventing abuse) | Until you delete the account |
| Who invited whom (account IDs) | To find and remove groups of fake accounts | Legitimate interests (preventing abuse) | 30 days. If an account is deleted sooner, its ID goes at once, and accounts it invited are linked to its own inviter for the rest of the 30 days |
| Your count of invite codes used, and unused codes as hashes | To apply the invite limits | Contract | Count: until you delete the account. Codes: 7 days |
| Email address | To send the one link you asked for | Contract | Not stored: used once, in memory, then discarded |
| Sign-in cookie | To keep you signed in | Strictly necessary | 12 hours |
| Passkey cookie: your account ID and the ID of the sign-in passkey you last used or added in that browser | To ask for the right passkey next time. It cannot sign anyone in | [To confirm: convenience] | 180 days after you last use it. Signing out does not remove it. Deleting the account removes it from the browser you delete it in, and you can clear it in your browser at any time |
| Sign-in passkeys: the name you give each one, its ID and public key, and the date added | To sign you in without a link | Contract | Until you remove the passkey or delete the account |
| Policy service, if switched on for you: admin passkeys (name, ID, public key, date added), your draft and published policies, and their approvals | To check who approved a policy and send it to your sensors | Contract | Until you delete the account. A passkey you remove goes from your key list at once, but stays in policies already published |
| Sensor IDs and public keys | To check that uploads come from your sensors | Contract | Until revoked or the account is deleted |
| Metrics from sensors (processor) | To show your dashboards | Your instructions | 400 days, or until the account is deleted |
| IP address | Rate limits on sign-up and sign-in, attack protection | Legitimate interests (security) | In memory only, at most 1 hour |
| Edge server access logs | Attack protection and fault finding | Legitimate interests (security) | [N] days |
| Encrypted backups | Recovery | Legitimate interests | 35 days |

A tamper-evident control log records that an account ID was created and,
later, deleted. It holds no name, email hash or invite.

## Who we share it with

Only the [sub-processors](/legal/subprocessors/) that host and run the
service, under contract, all in the United Kingdom. We share nothing else
unless the law requires it, and we will publish any such request we are
allowed to.

## Your rights

You can ask for access to, correction of, or deletion of your data, object
to processing, and ask us to restrict it. Most of this is self-service:
the **Account** page shows what we hold and deletes everything. For anything
else, contact us as below. You can also complain to the [Information
Commissioner's Office](https://ico.org.uk/make-a-complaint/).

Developers whose employer runs AIAIOWE: your employer is the controller of
the metrics about you. Ask them first; we will help them answer.

## Contact

[Operator contact address].
