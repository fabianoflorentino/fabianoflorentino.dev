---
date: '2026-12-08T00:00:00Z'
draft: false
title: 'Site Reliability Engineering: Practical Alerting'
translationKey: sre_chapter_10_practical_alerting
tags: [post, sre, google-sre]
series: SRE
image: /images/sre-10.png
translation:
  url: /posts/sre-chapter-10-practical-alerting/
  text: Versão em português
---

This is the tenth post in the series on [_Site Reliability Engineering: How Google Runs Production Systems_](https://sre.google/sre-book/table-of-contents/). After covering simplicity, the book moves into Part III — the practices — and [Chapter 10](https://sre.google/sre-book/practical-alerting/) opens with a traditional SRE blessing: **may the queries flow, and the pager stay silent**.

## The silent pager is the goal

The phrase is more than a wish: it's an engineering goal. An alerting system that works well barely fires — it only calls someone when there's something real, new, and actionable. A pager going off all the time isn't operations, it's noise, and noise stops being heard very quickly.

The chapter ties alerting back to monitoring. Monitoring is the foundation of the [Hierarchy of Production Needs](https://sre.google/sre-book/monitoring-distributed-systems/); alerting is the tip of it — the decision to wake a human. And that decision, badly calibrated, is expensive.

**A silent pager isn't broken alerting; it's alerting that only fires when it has to.**

## Alert on the service, not the machine

In a large system, being alerted to a single-machine failure is unacceptable: that data is too noisy to be actionable. That's why Google's systems were designed to **aggregate signals and prune outliers** — instead of watching piece by piece, you monitor the service.

The chapter tells this story through the evolution of **Borgmon**, the monitoring and alerting system born alongside [Borg](https://sre.google/sre-book/production-environment/), Google's job scheduler. Instead of check scripts, it collects **time-series** — labeled metrics over time — and evaluates rules over them. The core idea: you can alert on the **high-level service objective** while still keeping the granularity to inspect a specific component when you need to.

**Aggregate to decide, drill down to investigate.**

## Three outputs, three destinations

The chapter splits what comes out of monitoring into three lanes:

- **Page**: the alert that wakes the on-call rotation. Only for what's urgent and actionable.
- **Ticket**: what matters, but can wait — it lands in a queue.
- **Log**: everything else, kept for later analysis.

The separation sounds bureaucratic, but it's what keeps the pager from becoming a dumpster. Without it, everything becomes a page — and then no page is worth anything.

**If everything is urgent, nothing is.**

## Let the alert mature

Alerts "flap": they toggle state too quickly. A one-minute spike trips a rule, it recovers, it trips again — and a human gets a burst of messages about something that's already gone.

The defense is simple and shows up in the rule syntax itself: require a **minimum duration**. An alert only fires if the condition holds for a period — typically at least two evaluation cycles. In the chapter's example, the rule waits for the error rate to exceed **1% for two minutes** before waking anyone.

There's a second filter in that same example: beyond the error ratio, the rule requires a **minimum volume** of errors. That's the difference between "it's getting worse" and "it's getting worse in a way that matters".

**A good alert has a minimum duration and a threshold that filters out the transient.**

## Who receives what

Firing the alert is only half the journey. **Alertmanager** — the central service that receives Borgmon's alerts — handles routing: **inhibiting** one alert when a more important one is already active, **deduplicating** the same problem arriving from different sources, and **fanning out or grouping** notifications based on labels.

All of this answers the question that runs through the chapter: every notification should go to the right destination — page to on-call, ticket to a queue, and the rest to a dashboard, bothering no one.

And this model didn't stay locked inside Google: [**Prometheus**](https://prometheus.io) was born as the open-source heir to Borgmon, with the same idea of time-series as a source of alerts.

**Alerting without routing becomes a storm; with routing, it becomes a contract.**

## What I take from this chapter

At a large client, I built a **Zabbix + Grafana** dashboard in containers to give a "live" view of the environment. The goal was exactly the proactive half of that blessing: act before the problem turns into an alert or a ticket. And it worked — on an **Oracle** database, the problem was spotted on the panel before it even generated an alert and a change request.

That's a silent pager earned the hard way: the more you see early and fix at the source, the less the notification ever needs to fire. The chapter gives me a name and a structure for something I was doing by intuition.

But the other half — the alert itself — I always treated more simply. My alerts were **thresholds over resources** (CPU, memory, disk), closer to "cause" than to "symptom". There was no per-service aggregation, no deliberate minimum duration, and no formal routing between page and ticket. The alerting engineering the chapter describes is, for me, a road still under construction — which is why I keep developing tools to practice threshold calibration and keep the concept clear, without bothering anyone for real.

**I already knew how to act before the alert; the chapter teaches me to make the alert worth it when it does need to exist.**

## Next chapters

In the next post, I'll cover **Chapter 11: Being On-Call**. It's the chapter about the human side of the pager — how to organize on-call without burning out the team.

Follow the series at [/series/sre/](/series/sre/).
