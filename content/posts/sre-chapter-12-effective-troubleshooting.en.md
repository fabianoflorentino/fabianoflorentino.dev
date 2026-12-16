---
date: '2026-12-16T00:00:00Z'
draft: false
title: 'Site Reliability Engineering: Effective Troubleshooting'
translationKey: sre_chapter_12_effective_troubleshooting
tags: [post, sre, google-sre]
series: SRE
image: /images/sre-12.png
translation:
  url: /posts/sre-chapter-12-effective-troubleshooting/
  text: Versão em português
---

This is the twelfth post in the series on [_Site Reliability Engineering: How Google Runs Production Systems_](https://sre.google/sre-book/table-of-contents/). [Chapter 12](https://sre.google/sre-book/effective-troubleshooting/) is about the most underestimated skill in operations: **effective troubleshooting**. If Chapter 11 was about who answers the page, this one is about what happens once the investigation starts — and why method beats instinct.

## Method, not a gift

Troubleshooting is often treated as an innate talent: you either have it or you don't. The chapter disagrees. It is **learnable and teachable** — it only looks like magic because those who do it for years have internalized the process, like someone who learned to ride a bike and can no longer explain how.

Formally, the process is the **hypothetico-deductive method**: from observations of the system and an understanding of how it should work, you form hypotheses about the cause and test them, iterating until you find the root cause. There are two ways to test: compare the observed state against your theory, or actively **treat** the system in a controlled way and watch the result.

**Troubleshooting isn't a gift; it's the scientific method applied to a broken system.**

## The classic traps

If the method is simple, what gets in the way is reasoning. The chapter lists the classic traps:

- **Looking at the wrong symptom**: chasing an irrelevant metric into a wild goose chase.
- **Blaming the past**: assuming that because it failed once for a reason, it must be the same reason again.
- **Spurious correlation**: mistaking coincidence for cause. Correlation is not causation.

The doctors' rule applies to SRE: **when you hear hoofbeats, think horses, not zebras**. And all else being equal, prefer the simpler explanation.

**Before chasing the rare cause, rule out the common one.**

## First, stop the bleeding

Every problem starts with a **report**: the expected behavior, the actual behavior, and, if possible, how to reproduce it. At Google, every issue becomes a bug — even the ones that arrive by chat — to create a searchable log of the investigation.

But the first instinct — hunting for the root cause as fast as possible — is the wrong one. The priority is to **make the system work as well as it can under the circumstances**: divert traffic, disable subsystems, lighten the load. Novice pilots are taught: **first, fly the airplane**.

**Stopping the bleeding comes before finding the culprit.**

## Examine and diagnose

To investigate, you need to see what each component is doing. Three tools: **metrics** (time-series to find where the problem began), **logs** (what the process was doing at a given moment), and **current state** (endpoints that expose calls, error rates, and latency).

With visibility, diagnosis follows three generic techniques: **simplify and reduce** (divide and conquer, or bisect in half), **ask what, where, and why** (the "five whys"), and **what touched it last** (a system in motion tends to stay in motion — until someone changes something).

The chapter's case study is exemplary: **App Engine** — Google Cloud's platform-as-a-service — got slow, and the indexing theory looked obvious, until tracing showed that even static content was slow. The correlation was **spurious**. The real cause: a security scanner created thousands of whitelist objects that the app started checking on every request.

**The obvious cause is the first one to be ruled out.**

## Negative results are magic

Testing hypotheses is, in practice, ruling out the wrong ones. A **negative result** — the experiment that didn't work as expected — isn't failure: it's a certainty. It tells you what the system is **not**, and that's gold for whoever comes next.

That's why the chapter insists: **publish your negative results**. Microbenchmarks, documented antipatterns, and postmortems that say "we tried X and it didn't work" speed up the whole industry. A design document that never mentions failure is either over-filtered or wasn't written rigorously.

**Learning what doesn't work is also progress.**

## What I take from this chapter

Troubleshooting, for me, was always the most artisanal part of operations: it felt like instinct, not method. The chapter showed me that instinct, at its core, is internalized method — and that it can be written down.

The case that echoes this chapter most is the healthcare platform I helped stabilize. I participated in a **cross-functional investigation** — operations, networking, DBA, application, and account — to restore stability to a platform serving about **13 million beneficiaries**, under **HIPAA** and budget constraints.

The chapter warns that correlation is not causation, and that real systems usually have several causes stacked together, not a single one. That's exactly what the team found there: there wasn't one culprit, there were three. A legacy process with a **memory leak**; **TCP keepalive** configured on the load balancer; and leftover development code calling a nonexistent local service, causing **2.4-second timeouts**. The discovery was only possible because of the **monitoring I deployed together with the team** — the live view the investigation needed.

Eliminating the three, one at a time, was the chapter's "simplify and reduce" in practice: split the problem and attack each cause separately. The result came in numbers — error rate from **43.6% to 0.2%** and transaction success from **55.45% to 99.5%**, with **2,900 calls per minute** and **181 ms** average response time.

The chapter gave me the vocabulary for something I used to do by instinct — the hypothetico-deductive method, "first stop the bleeding", and the honesty of recording what didn't work. What I still lack is the discipline of a documented **blameless postmortem**. That's the next step, and I keep developing tools to apply the knowledge and keep the concept clear until I get there.

**I treated troubleshooting as instinct; the chapter shows me that instinct is method not yet written down.**

## Next chapters

In the next post, I'll cover **Chapter 13: Emergency Response**. That's where an incident gains command, roles, and discipline.

Follow the series at [/series/sre/](/series/sre/).
