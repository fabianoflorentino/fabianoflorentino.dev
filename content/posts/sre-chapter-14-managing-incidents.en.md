---
date: '2026-12-23T00:00:00Z'
draft: false
title: 'Site Reliability Engineering: Managing Incidents'
tags: [post, sre, google-sre]
series: SRE
image: /images/sre-14.png
---

This is the fourteenth post in a series about [_Site Reliability Engineering: How Google Runs Production Systems_](https://sre.google/sre-book/table-of-contents/). [Chapter 14](https://sre.google/sre-book/managing-incidents/) is about how to manage an incident — and why the command structure, more than technical skill, decides whether the response contains or amplifies the damage.

## The unmanaged incident

The chapter opens with Mary, the on-call engineer at 2 p.m. on a Thursday. The pager fires: a datacenter has stopped serving traffic. Minutes later a second one falls — and soon the third of five. The rollback doesn't help; the engineer who wrote the code is woken at 3:30 a.m.; colleagues start "just looking"; executives demand an ETA and suggest things like "increase the page size." Amid the chaos, someone makes a change on their own that takes down whatever was left.

Nobody there was acting in bad faith — everyone was doing what they saw as their job. What was missing was **structure**, and the chapter points to three hazards:

- **Sharp focus on the technical problem**: the on-call was so deep in the fix that she lost the big picture.
- **Poor communication**: nobody knew what their coworkers were doing.
- **Freelancing**: changes made in parallel, without coordination, that make the incident worse.

**An unmanaged incident isn't a lack of skill — it's a lack of structure.**

## Roles that grant autonomy

Google's incident management is based on the **Incident Command System (ICS)**, an emergency command model known for its clarity and scalability. The central principle is a **recursive separation of responsibilities** into distinct roles:

- **Command**: the incident commander holds the high-level state and structures the task force, delegating according to priority.
- **Operational work**: the Ops lead applies the operational tools — and is the only group allowed to modify the system during the incident.
- **Communication**: the public face, responsible for updating the team and stakeholders.
- **Planning**: handles the longer-term — filing bugs, arranging handoffs, tracking how the system has diverged from normal.

The counterintuitive part is that separating roles **grants more autonomy**, not less. Each person acts within their scope without second-guessing what the others are doing.

**A clear role is what frees you — not what boxes you in.**

## Command post and live document

Stakeholders need to know **where** to interact with the commander. Sometimes that means a physical war room; other times everyone works from their desk, following a central channel — at Google, **IRC**, which doubles as a record of the incident's communication.

The commander's most important job is keeping a **live incident state document**, editable by several people at once. It can be messy, but it must be functional — with the most important information at the top. That document is kept for the postmortem.

And command needs a **clear handoff**: at shift change, the new commander only takes over after an explicit acknowledgment — "you're now the incident commander, okay?".

**The command must be visible, and the state must be written down.**

## When to declare an incident

Better to declare early and close simply than to spin up the framework hours after the problem has grown. The chapter gives three questions to decide:

- Do you need to involve a second team?
- Is the outage visible to customers?
- Is the issue still unsolved after an hour of concentrated analysis?

If any of these is true, it's an incident. And proficiency **atrophies** when it's not used — which is why the framework should be exercised in day-to-day changes and in disaster-recovery testing.

**Declare early and close simply beats declaring late and scrambling.**

## The command muscle

The chapter ends with short practices: **prioritize** (stop the bleeding, restore service, preserve the evidence), **prepare** (document the process in advance), **trust** (full autonomy within the role), **introspect** (if panic sets in, ask for support), **consider alternatives** (re-evaluate whether the current path still makes sense), and **practice** (use the process until it becomes second nature).

And the last one: **change it around**. Were you the commander last time? Be operations or communication this time. Everyone needs to learn each role.

**Incident command is a muscle — without practice, it atrophies.**

## What I take from this chapter

In fourteen years of operations, I responded to incidents and managed ticket queues — but I never set up a command structure. At a monitoring consultancy, I cut the ticket queue by more than 60% and cleared the delivery backlog. That was **queue management, not incident management**: there was no commander, no separate roles, no live document, no explicit handoff. In a crisis, everyone was "just looking" at the same terminal — the exact portrait of the unmanaged incident that opens the chapter.

What I recognized most was *freelancing*: the change made in parallel, with the best of intentions, that makes everything worse. I've seen it happen, and the chapter nails the diagnosis — the problem isn't the person, it's the absence of clear roles.

What I still haven't had is the discipline the chapter lays out: the three questions to declare an incident, the four roles, the live document. It's what I study to apply — and I keep practicing response scenarios in tools I develop, to train command before I truly need it.

**I managed the queue; commanding the incident is what's next.**

## Next chapters

In the next post, I'll cover **Chapter 15: Postmortem Culture: Learning from Failure**. That's where the incident turns into learning — and where mistakes stop being grounds for blame and become a source of improvement.

Follow the series at [/series/sre/](/series/sre/).
