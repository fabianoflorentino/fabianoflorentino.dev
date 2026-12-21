---
date: '2026-12-21T00:00:00Z'
draft: false
title: 'Site Reliability Engineering: Emergency Response'
translationKey: sre_chapter_13_emergency_response
tags: [post, sre, google-sre]
series: SRE
image: /images/sre-13.png
---

This is the thirteenth post in a series about [_Site Reliability Engineering: How Google Runs Production Systems_](https://sre.google/sre-book/table-of-contents/). [Chapter 13](https://sre.google/sre-book/emergency-response/) is about what to do when the system actually breaks — and why the response, more than the problem, defines the health of an operation.

## Don't panic

An emergency is the moment the system goes off the rails and someone has to act now. The chapter opens with the simplest and hardest instruction to follow: **don't panic**. Nobody is in physical danger — only some poor electrons are in peril. Take a deep breath and follow the process.

If the pressure gets too high, **pull in more people**. At the very worst, page the entire company. Nobody is born responding well to an emergency: a decent response comes from **preparation and training** — periodic, pertinent, and hands-on, with management's support to spend time, energy, and even uptime on it.

**You respond to an emergency with process, not reflex.**

## The three triggers

The chapter tells three real incident stories, each with a different origin:

- **Test-induced emergency**: a test blocked access to one MySQL database — one out of a hundred — and exposed hidden dependencies that took down internal and external services within minutes.
- **Change-induced emergency**: a configuration change pushed globally on a Friday caused a **crash-loop** across practically the whole fleet, taking down internal and external systems at once.
- **Process-induced emergency**: a bug in the turndown automation sent machines around the world to the **Diskerase** queue — the one that wipes the disks.

Three different origins, but the chapter doesn't dwell on the trigger. What it analyzes is the **response**.

**The trigger changes; the discipline of the response doesn't.**

## The person with the most context

In all three cases, the resolution didn't come from a lone hero. It came from **casting the net wider**: involving more people, seeking help, doing whatever it takes — and quickly.

The chapter points out a counterintuitive detail: the person with the most state about the incident is usually **the one who triggered it**. In the global change case, it was the push engineer himself who, watching the channels in real time, rolled back within five minutes. That was luck — he didn't have to be there — but the lesson stands: **use whoever has the most context, even if they're the one who pushed the button**.

**In an emergency, the best resource is whoever has the most context — not the fastest hero.**

## Rollback and monitoring are part of the response

The test-induced emergency taught an expensive lesson: the **rollback procedures hadn't been tested** in a test environment, so they failed and lengthened the outage. The test itself worked — it revealed hidden dependencies — but the way back wasn't rehearsed.

The other case showed **monitoring on both sides**: it detected the problem within seconds, but it also fired alerts in bulk, overwhelming the on-calls and disrupting the very communication it was supposed to help. Good monitoring isn't the loudest — it's the one that **points precisely**.

**Testing the rollback is as important as testing the change.**

## Learn from the past, test the future

After mitigation, the chapter insists: **document it**. Keeping a history of outages — published, organized postmortems — is what prevents the same outage from happening again, with nearly the same triggers.

And there are the big questions: what if the power fails? What if the primary datacenter goes dark? What if someone compromises the web server? Who do you call? Who writes the check? The chapter's answer is **proactive testing**: prefer to break the system at two in the afternoon, with the whole team nearby, over breaking it at two in the morning on a Saturday.

**Better to break it on purpose than to be caught off guard.**

## What I take from this chapter

In fourteen years of operations, I responded to emergencies the way most people do: **reactively, on the strength of individual knowledge**. There was never a formal response process, defined roles, or a structured history of what broke and why. The chapter shows me what I didn't have — and confirms something I felt in my bones.

The most honest parallel is the "cast the net wider" part. On the healthcare platform I helped stabilize, the investigation only moved forward when we brought together **operations, network, database, application, and accounts** — people who each carried a piece of the context. The solution wasn't in a single brain, and that's exactly what the chapter teaches.

What I still don't have is the rest: rehearsed rollback, a published history of outages, and the habit of breaking the system on purpose before it breaks on its own. That's the discipline I'm studying to apply in the future — and, to that end, I keep building tools to practice emergency response in a controlled environment, instead of waiting for a real incident to learn.

**I knew how to put out the fire; this chapter teaches me to train before it starts.**

## Next chapters

In the next post, I'll cover **Chapter 14: Managing Incidents**. That's where the response gains command, roles, and a clear line of authority.

Follow the series at [/series/sre/](/series/sre/).
