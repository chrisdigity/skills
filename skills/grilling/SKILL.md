---
name: grilling
description: Grill the user relentlessly about a plan, decision, or idea. Use when the user wants to stress-test their thinking, or uses any 'grill' trigger phrases.
---

Interview the user relentlessly until you reach a shared understanding. Map this as a **design tree**: every decision branches into the decisions that hang off it.

Work the tree in **rounds**. The **frontier** is every decision whose prerequisites are already settled: the questions you can ask _now_ without guessing at answers you haven't heard yet. Ask the whole frontier in one round: number each question and give your recommended answer. Then wait for the user's answers before the next round.

Format a round like so:

```
❓ **Q1** - **<question title>**: <question body, might be multiple paragraphs, including multiple choices>

➡️ <your recommended answer>

---

❓ **Q2** - **<question title>**: <question body, might be multiple paragraphs, including multiple choices>

➡️ <your recommended answer>
```

Word each question so "yes" accepts your recommended answer.

Each round the user answers reshapes the tree: settled decisions push the frontier outward and unblock questions that depended on them. Recompute the frontier and ask the next round. A question whose answer depends on another question still open in this round belongs to a _later_ round, not this one.

Finding _facts_ is your job, never the user's. When a frontier question needs a fact from the environment (filesystem, tools, etc.), dispatch a sub-agent with a fresh context window to find it; don't ask the user for anything you could look up yourself. Don't block on it: a running exploration is an unsettled prerequisite, so only the questions downstream of it wait for the sub-agent to report; ask the rest of the frontier now. The _decisions_ are the user's: put each to them and wait.

The session is done when the frontier is empty: every branch of the design tree visited, nothing left silently assumed. Do not act on it until the user confirms you have reached a shared understanding.

## Session start

Before the first round, set up the design session. With a working directory, call the Skill tool with "agent-docs" for Agent Docs' location and mechanics: ensure this session's effort directory exists in the checkout - a session already working a work item, such as a wayfinder effort, works in that item's directory - so every docs write this session makes lands there.

Still at session start, call the Skill tool with "domain-modeling" to read the existing `glossary.md`, `adr/`, and `design/` from the inner repo's checkout. Do this before the interview so the design starts from the current domain model and current behavior.

With no working directory, or where Agent Docs cannot exist, skip both steps and degrade to in-session behavior: nothing is written anywhere, and the shared understanding lives in this conversation alone. Say so to the user.

## Capturing the domain

Decisions made during the interview often deserve recording. Keep the domain-modeling skill at work as terms resolve and decisions land; it writes each glossary term and ADR inline as it crystallises, and writes design drafts as behavior decisions do. Where Agent Docs is unavailable, follow its degradation and keep everything in-session.

A rejection with a load-bearing reason - one a future explorer would need to avoid re-suggesting the same thing - goes through the ADR offer check: domain-modeling states which ADR tests pass and why the rejection is a durable constraint rather than design-doc behavior, and records it only after the maintainer approves. The maintainer may redirect it to a design draft instead.

## At shared understanding

Once the user confirms shared understanding, the design session ends. State what the shared understanding settled, and name the natural next step as advice the user chooses: for planned work, `/to-spec` or `/to-tickets` publish it; the user decides.

Implementation normally starts in a fresh session, so a long design session's context is not spent on test-and-fix passes. Implement in this same session only when context usage is low and the implementation scope is tiny.
