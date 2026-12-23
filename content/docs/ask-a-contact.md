---
title: "Ask someone you trust"
weight: 50
group: how
state: now
description: "The sensor stopped something and you're not sure why. Show that one call to a person you trust. We never see it."
---

You can show one blocked call to a friend or colleague and get their opinion.
It goes in a file that only they can open. You send the file yourself, by mail
or chat. No server of ours carries it or knows about it.

Here, Alice asks Sam.

## Once: become contacts (5 minutes)

**1. You both make a card** and send it to each other.

```sh
aiaiowe-sensor contact card > alice.card
```

It also prints four words. Keep them on screen:

```term
Send that card to your contact. Then, on a call, read them these four words:

  unawake catfight detoxify ongoing
```

**2. Call each other.** Use a number you already had. Each of you adds the
other's card, and types in the four words the other one reads out.

```sh
aiaiowe-sensor contact add sam sam.card
```

```term
Type the four words: pension oppressor gone dyslexic
\e[1;32mADDED\e[0m  sam is a contact. They must add your card too.
```

**Don't skip the call.** Somebody who can change your mail could swap Sam's card
for their own. They can't make their card produce Sam's four words. That is why
the command never shows the words it expects: you can only get them from Sam.

## Ask

```sh
aiaiowe-sensor ask last
```

It takes the last blocked call. You pick who to ask and type a question. The
command or file path is left out unless you choose to add it. Then you see
everything that will be sent, before it is written:

```term
This is everything sam will see. Once sent, you cannot take it back.
  Decision  | deny
  Rule      | aiw.secret.path_access (severity 85)
            Access to credential files is blocked by AIAIOWE policy.
  Tool      | Read
  File      | ~/.ssh/id_ed25519
  Question  | The agent says it needs this to deploy. Is that normal?
  Sensor    | 0.7.5 on linux
```

Type `yes`, and it writes a file such as `ask-40c03b29-sam.aiaiowe`. Send that
to Sam.

## Answer

Sam runs:

```sh
aiaiowe-sensor answer ask-40c03b29-sam.aiaiowe
```

Sam picks "looks fine", "looks bad" or "not sure", adds a line, and sends the
answer file back. Alice reads it:

```sh
aiaiowe-sensor ask reply answer-40c03b29.aiaiowe
```

```term
sam says: \e[1;31mLOOKS BAD\e[0m
  | No. ssh reads the key itself. Nothing else needs to open it.

This is an opinion. The call is still blocked, and nothing on this machine changed.
```

## Good to know

* **An answer changes nothing.** The call stays blocked whatever Sam says. You
  decide.
* **Read the command before you add it.** Known kinds of secret are taken out,
  but the sensor can't know that a project's name is confidential.
* **If it happened at work,** ask a colleague, and follow your employer's rules
  on sharing.
* **Keep the agent out of it.** It is not allowed to run these commands. Don't
  paste an answer into it either.
* **A new machine means a new card.** The old one is not updated for you. Remove
  the contact, find out why the card changed, and make the call again.
* **Files stop working after 7 days.**

The encryption has had no outside review yet.
[How it works, field by field](https://github.com/aiaiowe/sensor/blob/main/docs/ask-a-contact.md)
