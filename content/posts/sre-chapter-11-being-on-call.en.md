---
date: '2026-12-13T00:00:00Z'
draft: false
title: 'Site Reliability Engineering: Being On-Call'
translationKey: sre_chapter_11_being_on_call
tags: [post, sre, google-sre]
series: SRE
image: /images/sre-11.png
translation:
  url: /posts/sre-chapter-11-being-on-call/
  text: Versão em português
---

This is the eleventh post in the series on [_Site Reliability Engineering: How Google Runs Production Systems_](https://sre.google/sre-book/table-of-contents/). [Chapter 11](https://sre.google/sre-book/being-on-call/) is about the **human side of the pager**: being on-call. If Chapter 10 taught how to calibrate the alert, this one is about who answers it — and how to organize on-call without burning out the team.

## On-call as engineering

Being on-call isn't exclusive to IT: doctors, engineers, and pilots live on call. In operations, though, on-call historically fell to dedicated **Ops** teams — people whose job was to keep the service healthy. At Google, that responsibility belongs to **SREs**, and the difference comes down to a simple rule: at least **50% of an SRE's time** goes to engineering, not to fighting fires.

On-call is necessary, but it's a means, not an end. Engineering is what keeps on-call from becoming unsustainable.

**On-call that lasts is on-call surrounded by engineering on every side.**

## Life of an on-call engineer

When on-call, the engineer responds to pages within **minutes** — in times agreed with the team: **5 minutes** for critical user-facing services, **30 minutes** for less sensitive systems. Response time isn't arbitrary: it derives from the availability you promised.

The chapter gives a direct example: a service that needs **99.99%** availability can only be down **~13 minutes per quarter** (see the [table of nines](https://sre.google/sre-book/availability-table/)). If that's the SLO, reaction time has to be on the order of minutes. For systems with looser SLOs, reaction can be on the order of tens of minutes.

Once a page is received, the engineer **triages** and works toward resolution, pulling in others and escalating as needed. Many teams run **primary and secondary** rotations: the primary handles the pages, the secondary covers what the primary misses or the non-urgent events.

**On-call response time is a function of the availability you promised — not of the urgency of the moment.**

## Balanced on-call

The hardest part of the chapter is the math of balance. On-call load has **quantity** and **quality**, and managers must hold both:

- **Quantity**: at most **25%** of time on-call, up to **25%** on other operational work, and **50%** on engineering. That math sets the minimum team size: **eight engineers** for a single-site team, **six** for a multi-site team.
- **Quality**: an incident costs on average **6 hours** (root-cause analysis, remediation, postmortem). So the ceiling is **2 incidents per 12-hour shift** — and the ideal page distribution is near zero on most days.

There's also **compensation**: time off or cash, capped as a proportion of salary. The cap isn't bureaucracy — it's a practical limit on how much on-call any one person takes on.

**On-call without a cap becomes burnout; with a cap, it becomes sustainable.**

## Feeling safe

An incident is no time to improvise. The research cited in the chapter separates two modes of thinking: the **intuitive and automatic**, and the **rational and deliberate**. In the middle of an outage in a complex system, the second yields better results — but stress pushes you toward the first.

Stress hormones like **cortisol** favor immediate action and the abuse of **heuristics**: if the same page fired four times this week and three were from the same external system, it's tempting to assume the fourth is the same. That's **confirmation bias** — and it leads an engineer to chase a wrong hypothesis from the start.

The chapter's defense is institutional, not individual: **clear escalation paths**, **well-defined incident-management procedures**, and a **blameless postmortem culture**. It's not courage that holds the on-call engineer up — it's structure.

**Under stress, the engineer leans on structure, not intuition.**

## The operational load of both extremes

On-call has two opposite risks. **Overload** happens when operational work exceeds the limit — and a classic cause is **misconfigured monitoring**: too many pages, duplicated, not actionable. The goal is to get close to a **1:1 alert-to-incident ratio**. When the team can't take it, there's even the radical option of **"giving back the pager"** to the development team until the service becomes sustainable again.

**Underload** is the silent risk: an on-call that's too quiet, and the engineer loses touch with production. The defense is to size the team so everyone is on-call **once or twice a quarter**, and to train with exercises like the **"Wheel of Misfortune"** and Google's annual disaster recovery event, **DiRT**.

**As dangerous as being woken up constantly is never being woken up at all.**

## What I take from this chapter

The on-call I knew over fourteen years of operations was the traditional kind: being on standby, answering whatever came up, with no formal rotation, no SLO-tied response time, and none of the balance math this chapter does. It ran on willpower — and willpower has a limit.

What struck me most was the **50% engineering** rule. Without knowing to call it that, it's exactly what I did when I replaced manual work with **Puppet** and **Ansible**: cut toil to free up engineering time. Days became minutes and the ticket queue dropped **60%** — in practice, I was shrinking the operational load of on-call without naming it.

The "feeling safe" part also hit home: I've lived the impulse to repeat the last solution that worked instead of stopping to reason. The chapter gives me the missing tool — **structure, not intuition** — and shows me what I still don't have: a balanced rotation, response times derived from SLOs, and the concept of giving back the pager. These are disciplines I'm studying to apply in the future. To that end, I keep developing tools that help me apply the knowledge and keep the concept clear — like training incident drills in the "Wheel of Misfortune" style without waiting for a real incident.

**I knew how to endure on-call; the chapter teaches me how to size it.**

## Next chapters

In the next post, I'll cover **Chapter 12: Effective Troubleshooting**. It's the chapter that turns incident investigation into a method.

Follow the series at [/series/sre/](/series/sre/).
