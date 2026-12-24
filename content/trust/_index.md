---
title: "Trust center"
description: "How AIAIOWE maps to ISO 27001, NIST SP 800-53B and Cyber Essentials today, with the evidence and the gaps."
---

This is where we show how our security maps to ISO/IEC 27001:2022, the
NIST SP 800-53B Low and Moderate baselines, and Cyber Essentials and Cyber
Essentials Plus. **We hold no certificates.** Everything here is our own
self-assessment: we say a control *maps to* a framework, never that we are
compliant.

We are a pre-release company of one person working with AI agents, so most
controls are not in place yet. We show those gaps rather than hide them.
Where a control is in place, it links to evidence you can open or run
yourself, usually code, a CI job or a signature you can check from the
[front page](/#verify).

## Scope

This assessment covers how we build and ship AIAIOWE:

- the source code, build and release pipeline of the
  [sensor](https://github.com/aiaiowe/sensor), this
  [website](https://github.com/aiaiowe/site) and our
  [key registry](https://github.com/aiaiowe/trust);
- the cloud services we use to do that (code hosting and CI, website hosting,
  and the AI coding service our agents run on);
- our own devices and hardware signing keys.

The SaaS that will receive customer signals is not built, so it is out of
scope until it is.

## How to read it

Each framework page lists every control, its status, and links to the
[evidence](/trust/evidence/). Common security questionnaire answers are on
the [questions](/trust/questions/) page. If a claim here does not match its
evidence, the evidence wins, and we want to hear about it through
[private vulnerability reporting](https://github.com/aiaiowe/sensor/security).

This trust center was drafted with AI assistance and reviewed by a person
before it was signed into this site's history.
