---
date: '2026-12-04T00:00:00Z'
draft: false
title: 'Site Reliability Engineering: Simplicity'
translationKey: sre_chapter_09_simplicity
tags: [post, sre, google-sre]
series: SRE
image: /images/sre-09.png
translation:
  url: /posts/sre-chapter-09-simplicity/
  text: Versão em português
---

This is the ninth post in the series on [_Site Reliability Engineering: How Google Runs Production Systems_](https://sre.google/sre-book/table-of-contents/). After covering release engineering, [Chapter 9](https://sre.google/sre-book/simplicity/) opens with a sentence that sums it all up: **the price of reliability is the pursuit of the utmost simplicity** (C.A.R. Hoare). It's the chapter that defends "boring" as a virtue.

## Stability Versus Agility

Software is inherently dynamic and unstable — it could only be perfectly stable in a vacuum. If we stop changing the code, we stop introducing bugs; if we freeze the user base, we don't need to scale. As the chapter puts it, **an SRE's job is to keep agility and stability in balance**.

Sometimes it's worth sacrificing stability for agility. That's the case with *exploratory coding*: writing code with a shelf life, knowing the first attempt exists to understand the problem and then be thrown away. Code with an expiration date can be more liberal with testing, because it will never reach production.

But for most systems, what we want is balance. And Google's experience shows a counterintuitive result: **reliable processes actually increase agility**. Rapid, reliable rollouts make changes easier to observe — a bug that surfaces takes less time to find and fix.

**Reliability and agility aren't opposites; done well, one feeds the other.**

## The Virtue of Boring

Unlike almost everything else in life, "boring" is a compliment in software. We don't want spontaneous, interesting programs; we want them to stick to the script and hit their goal predictably. **Surprises in production are the nemesis of SRE.**

Fred Brooks, in his "No Silver Bullet" essay, separates essential complexity from accidental complexity. Essential complexity is inherent to the problem and can't be removed. Accidental complexity comes from engineering choices and can be eliminated — like writing a web server in Java and having to deal with the impact of garbage collection.

To minimize accidental complexity, SREs should push back when accidental complexity is introduced into their systems, and constantly eliminate complexity in the systems they take on.

**You accept essential complexity; you hunt down and eliminate the accidental kind.**

## Every New Line Is a Liability

Engineers get attached to their own code. "What if we need it later?", "Why not just comment the code out?", or "Why not gate it behind a flag?". The chapter is blunt: these are all terrible ideas. Commented-out code becomes a distraction; dead code gated behind an always-off flag is a time bomb — as in the [Knight Capital](https://www.sec.gov/newsroom/press-releases/2013-222) case.

For a service that needs to stay up 24/7, **every new line of code is a liability**. That's why SRE encourages: making sure all code has an essential purpose, routinely removing dead code, and building bloat detection into testing.

Hence the "negative lines" metric: a smaller project is easier to understand, easier to test, and often has fewer defects. The chapter even jokes that some of the most satisfying coding was deleting thousands of lines that were no longer useful.

**The code you don't write is the bug that doesn't exist.**

*Further reading: the [SEC order](https://www.sec.gov/litigation/admin/2013/34-70694.pdf) details the discontinued code left in the system (Power Peg) and the $460 million loss in 45 minutes; see also the [Wikipedia](https://en.wikipedia.org/wiki/Knight_Capital_Group) article.*

## Minimal APIs and Modularity

Antoine de Saint-Exupéry wrote that perfection is attained not when there's nothing left to add, but when there's nothing left to take away. For APIs, this is literal: **fewer methods and fewer arguments make an API easier to understand** — and the effort that remains goes into making the existing methods excellent.

The same logic applies to distributed systems: loose coupling between binaries (and between binaries and configuration) promotes agility and stability at the same time. A bug in one component can be fixed and shipped without touching the rest. Versioning APIs lets each part evolve at its own pace, instead of forcing a full push with every feature.

The chapter also mentions Google's **protocol buffers**, created precisely to be backward and forward compatible — modularity applied to the data format.

**Less surface, more focus: what you don't expose, you don't have to maintain.**

## Release Simplicity

Simple releases are usually better than complicated ones. It's far easier to measure the impact of a single change than of a hundred changes at once. If performance degrades after a batch of a hundred changes, figuring out which one caused the problem takes far more work.

The chapter's comparison is to gradient descent in machine learning: **take small steps and check whether each step improves or degrades**. With smaller releases, we move faster and with more confidence, because each change is understood in isolation.

**Releases in small batches: each step is understood, and confidence grows along with it.**

## What I take from this chapter

At a large Brazilian retailer, I saw the cost of accidental complexity up close. Production and development shared the same Kubernetes cluster. In theory, it looked efficient: one place to look after. In practice, the two environments fought over the same CPU, memory, and disk — and production paid the price, with reactive incidents and performance degradation.

The solution wasn't sophisticated; it was simple: **separate**. We created a dedicated production cluster (vCenter, virtual machines, and automation with Ansible/Kubespray), leaving development on its own cluster. From then on, each environment had dedicated resources, and a change in one stopped impacting the other.

Looking through the chapter's lens, it was "boring" beating "clever." Sharing everything was accidental complexity; isolating the environments removed that complexity and restored availability. And, as the book says, removing complexity wasn't less innovation — it was more room for it.

**Simplicity isn't doing less; it's removing what didn't need to be there.**

## Next chapters

In the next post, I'll cover **Chapter 10: Practical Alerting**. It's the chapter about when an alert should — and shouldn't — wake a person up.

Follow the series at [/series/sre/](/en/series/sre/).
