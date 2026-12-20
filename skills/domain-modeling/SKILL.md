---
name: domain-modeling
description: Build and sharpen a project's domain model. Use when discussing codebase terminology, writing or editing the glossary, recording or editing an ADR, or writing design docs.
---

# Domain modeling

Actively build and sharpen the project's domain model as you design. This is the *active* discipline: challenging terms, inventing edge-case scenarios, and writing the glossary, design docs, and decisions down the moment they crystallise. (Merely *reading* the glossary for vocabulary is not this skill: that's a one-line habit any skill can do. This skill is for when you're changing the model, not just consuming it.)

## Where the domain files live

Call the Skill tool with "agent-docs" for Agent Docs' location, layout, mechanics, status vocabulary, domain language, and degradation. The glossary, ADRs, and design docs are Agent Docs contents, and Agent Docs is their sole working location. No domain doc enters the outer repo's tracked tree.

At the start of a design session, read the existing glossary, ADRs, and design docs before challenging or changing the model. Read them from the inner repo's checkout, which the agent-docs skill locates. Design docs sit in `design/<domain>/`, one file per subject: list the domains and open the subjects the session touches rather than reading all of them.

Create files lazily: only when there is something to write. The glossary is created when the first term is resolved, `adr/` when the first ADR is needed, and `design/` when the first design doc is written. Where Agent Docs is unavailable, its degradation applies.

## Where writes land

Write the glossary, ADRs, and design docs inline in the work item's directory: the effort's provisional `glossary.md`, `adr/`, and `design/` live beside its other docs, and each write commits there as the agent-docs skill defines, staying provisional until the work is accepted.

Keep writes inline: capture each term, design decision, and ADR as it crystallises.

## During the session

### Challenge against the glossary

When the user uses a term that conflicts with the existing language in the glossary, call it out immediately. "Your glossary defines 'cancellation' as X, but you seem to mean Y. Which is it?"

### Sharpen fuzzy language

When the user uses vague or overloaded terms, propose a precise canonical term. "You're saying 'account': do you mean the Customer or the User? Those are different things."

### Discuss concrete scenarios

When domain relationships are being discussed, stress-test them with specific scenarios. Invent scenarios that probe edge cases and force the user to be precise about the boundaries between concepts.

### Cross-reference with code

When the user states how something works, check whether the code agrees. If you find a contradiction, surface it: "Your code cancels entire Orders, but you just said partial cancellation is possible. Which is right?"

### Update the glossary inline

When a term is resolved, update the glossary right there. Don't batch these up: capture them as they happen. Use the format in [GLOSSARY-FORMAT.md](./GLOSSARY-FORMAT.md).

The glossary should be totally devoid of implementation details. Do not treat the glossary as a spec, a scratch pad, or a repository for implementation decisions. It is a glossary and nothing else.

### Write design docs inline

When a behavior decision crystallises, write it into the effort's draft for that subject, or create a new subject under a project-chosen domain. State current behavior and rules, leave implementation detail out, and keep the draft current for the rest of the session. Use the format in [DESIGN-FORMAT.md](./DESIGN-FORMAT.md). When a decision retires a durable subject instead of rewriting it, do not draft it; list it in the effort's retired list as the agent-docs skill defines.

A design doc records behavior expected to change; an ADR records a constraint that should not. The ADR tests in [ADR-FORMAT.md](./ADR-FORMAT.md) separate them.

### Offer ADRs sparingly

Only offer to create an ADR when the three tests in [ADR-FORMAT.md](./ADR-FORMAT.md)'s "When to offer an ADR" all pass; that section also lists what qualifies and what to skip. Use its format for the file itself.

Before recording, state the reasoning to the maintainer: name which of the three tests pass and why the decision is a durable constraint rather than design-doc behavior. Recording waits for their approval. They confirm the ADR or redirect the decision to a design draft, which you write as above.
