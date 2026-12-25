---
title: "Community edition terms"
draft: true
---

> **Review:** draft for legal review. The build refuses to publish any page
> that still contains a review note. Operator identity, liability cap and
> the data processing terms need a lawyer's eye before launch.

Version 1, effective [launch date]. Plain English first; the numbered terms
are what bind us both.

## In short

* The community edition is free for up to 5 active sensors per account.
* The sensor runs on your machines and is open source (AGPL-3.0). These
  terms cover the hosted service at `metrics.aiaiowe.uk` and the threat
  feed, not the sensor's source code.
* Your sensors send us counts, timings and keyed hashes. They never send
  prompts, code, file paths or names. The [egress contract](https://github.com/aiaiowe/sensor/blob/main/docs/schema.md)
  lists every field, and the sensor refuses to send anything else.
* It is a free, early service. We work hard to keep it up and safe, but we
  make no promises of uptime, and you should not rely on it alone.
* You can delete your account and data at any time from the dashboard.

## 1. Who we are

1.1 The service is provided by **[Operator]** ("AIAIOWE", "we").

> **Review:** until the company is incorporated the operator is the founder
> as an individual trading as AIAIOWE. Decide whether to launch before
> incorporation (personal liability) and then name the operator, registered
> address and ICO registration number here.

1.2 Contact: through [GitHub](https://github.com/aiaiowe/sensor/issues) for
the service, and as in our [security policy](/security/) for security
issues.

## 2. The service

2.1 "Service" means the hosted metrics dashboards, the sign-up and sign-in
system, the ingest API and the community threat-intel feed, as offered at
`metrics.aiaiowe.uk` and `feed.aiaiowe.uk`.

2.2 The sensor software is licensed separately under the GNU Affero General
Public License v3.0 only. Nothing in these terms limits your rights under
that licence.

2.3 The community edition is free. We may change its features or limits,
or end it, with at least 30 days' notice on our [build log](/build-log/),
except where we must act sooner for security or legal reasons.

## 3. Your account

3.1 You must be at least 18 and sign up on behalf of an organisation (which
may be you as a sole trader) that accepts these terms. The person who signs
up confirms they may bind it.

3.2 Sign-in is by single-use links sent to the email address you give. Keep
access to that mailbox secure: anyone who can read it can sign in.

3.3 Keep your enrolment codes private. Revoke any sensor you no longer
control from the Sensors page.

## 4. Acceptable use

You must not:

* attack, probe or load-test the service beyond what our [security policy](/security/)
  allows;
* try to read another account's data, or to re-identify people from hashed
  values;
* send data that the sensor would not send, for example by modifying it to
  upload content, personal data or anything you have no right to share;
* resell the service, or use it to build a competing hosted service;
* use it in breach of law, including export control and sanctions law.

We may suspend an account that breaks these rules or puts the service or
other users at risk. Where we can, we tell you first and give you the
chance to fix it.

## 5. Your data

5.1 You keep all rights in the data your sensors send ("Customer Data").
You give us the right to host, process and display it to provide the
service to you, and nothing else.

5.2 We do not sell Customer Data, use it for advertising, or use it to
train AI models.

5.3 Customer Data may relate to your developers through keyed hashes. For
that data you are the controller and we are your processor. The [data
processing terms](#data-processing) below apply.

5.4 We keep metrics for 400 days, then delete them. Deleting your account
deletes your metrics at once; encrypted backups age out within 35 days.

## 6. Threat-intel feed

6.1 The [AIAIOWE Feed Licence](/legal/feed-licence/) covers the feed. Where it
and these terms differ about the feed, the Feed Licence wins.

6.2 In short: use it with the AIAIOWE sensor to protect your organisation, and
do not redistribute it. Third-party records keep their own licences.

6.3 The feed flags destinations and packages that we believe are hostile.
It will have false positives and false negatives. A sensor's "deny" or "ask"
is advice for a human to act on, not a guarantee.

## 7. No warranty

The service is provided "as is" and "as available". To the extent the law
allows, we exclude all warranties, conditions and terms not set out here,
including fitness for a particular purpose. The service is one layer of
defence; it does not make your systems secure on its own.

## 8. Liability

8.1 Nothing in these terms limits liability for death or personal injury
caused by negligence, for fraud, or for anything else the law does not
allow us to limit.

8.2 Subject to 8.1, neither party is liable for loss of profits, revenue,
business, goodwill or data, or for any indirect or consequential loss.

8.3 Subject to 8.1, each party's total liability under these terms in any
12 months is limited to **£100**.

> **Review:** a free security product needs a firm cap; confirm £100 and
> whether 8.2 needs carving out for data-protection breaches by us as
> processor.

## 9. Ending

9.1 You may stop at any time by deleting your account.

9.2 We may end your account on 30 days' notice, or at once if you
materially break these terms.

9.3 Sections 5.2, 7, 8 and 11 survive.

## 10. Changes

We may update these terms. We publish each version, with a dated summary of
changes, in the [site repository](https://github.com/aiaiowe/site). Material
changes take effect 30 days after publication; continuing to use the
service after that means you accept them.

## 11. Law

These terms are governed by the law of England and Wales. The courts of
England and Wales have exclusive jurisdiction.

## Data processing {#data-processing}

These terms apply where we process personal data for you as your processor
(UK GDPR Article 28).

1. **Subject matter and duration:** hosting and displaying metrics from your
   sensors, for as long as your account exists, then deletion as in 5.4.
2. **Nature and purpose:** storage, aggregation and display to you.
3. **Data:** keyed hashes of your developers' operating-system user names,
   sensor IDs, timings, token counts and cost estimates, decisions and rule
   IDs. No content, names or email addresses of your developers.
4. **Data subjects:** your developers.
5. We process only on your documented instructions (these terms and your
   use of the dashboard), and tell you if we believe an instruction breaks
   the law.
6. Everyone who can access the data is bound by confidentiality.
7. We apply the security measures described in our public [security
   architecture](https://github.com/aiaiowe/sensor/blob/main/docs/threat-model.md)
   and [trust center](/trust/).
8. You authorise the [sub-processors](/legal/subprocessors/). We give 30
   days' notice of any new one on that page; you may object by closing your
   account.
9. We help you answer data-subject requests and meet your Articles 32 to 36
   duties, as far as the data we hold allows.
10. We tell you without undue delay, and within 48 hours, after becoming
    aware of a personal data breach affecting your data.
11. When your account ends we delete the data as in 5.4.
12. We make available the information needed to show compliance, mainly
    through our public architecture and trust center, and allow a
    reasonable audit no more than once a year at your cost.
13. We keep the data in the United Kingdom. A transfer outside the UK needs
    an adequacy regulation or the UK International Data Transfer Agreement.
