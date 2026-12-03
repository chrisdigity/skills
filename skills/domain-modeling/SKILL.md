---
name: domain-modeling
description: Build and sharpen a project's domain model. Use when discussing codebase terminology, writing or editing the glossary, or recording or editing an ADR.
---

# Domain modeling

Actively build and sharpen the project's domain model as you design. This is the *active* discipline: challenging terms, inventing edge-case scenarios, and writing the glossary and decisions down the moment they crystallise. (Merely *reading* the glossary for vocabulary is not this skill: that's a one-line habit any skill can do. This skill is for when you're changing the model, not just consuming it.)

## Where the domain files live

Call the Skill tool with "agent-docs" for Agent Docs' location, layout, and degradation. The glossary and ADRs are Agent Docs contents: `glossary.md` and `adr/`, and Agent Docs is their sole working location. No domain doc enters the outer repo's tracked tree.

At the start of a design session, read the existing `glossary.md` and `adr/` before challenging or changing the model. Read those files from the inner repo's checkout, which the agent-docs skill locates.

Create files lazily: only when there is something to write. The glossary is created when the first term is resolved, and `adr/` when the first ADR is needed. Where Agent Docs is unavailable, follow its degradation: everything stays in-session, stated to the user.

## Where writes land

Write the glossary and ADRs inline on the work item's branch: write files in the inner repo's checkout and commit them with explicit `-C` targeting as the agent-docs skill defines. The checkout is on the work's inner branch, so each write lands there and stays provisional until the work is accepted.

Keep writes inline: capture each term and ADR as it crystallises.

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

### Offer ADRs sparingly

Only offer to create an ADR when all three are true:

1. **Hard to reverse**: the cost of changing your mind later is meaningful
2. **Surprising without context**: a future reader will wonder "why did they do it this way?"
3. **The result of a real trade-off**: there were genuine alternatives and you picked one for specific reasons

If any of the three is missing, skip the ADR. Use the format in [ADR-FORMAT.md](./ADR-FORMAT.md).
