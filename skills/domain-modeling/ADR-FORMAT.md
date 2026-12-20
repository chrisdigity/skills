# ADR format

ADRs are markdown files in Agent Docs' `adr/` directory, their sole working location. They use sequential numbering: `0001-slug.md`, `0002-slug.md`, etc.

Create the `adr/` directory lazily: only when the first ADR is needed.

## Template

```md
# {Short title of the decision}

{1-3 sentences: what's the context, what did we decide, and why.}
```

That's it. An ADR can be a single paragraph. The value is in recording *that* a decision was made and *why*, not in filling out sections.

## Optional sections

Only include these when they add genuine value. Most ADRs won't need them.

- **Status** frontmatter (`proposed | accepted | deprecated | superseded by ADR-NNNN`): useful when decisions are revisited
- **Considered Options**: only when the rejected alternatives are worth remembering
- **Consequences**: only when non-obvious downstream effects need to be called out

## Numbering

Append the next number at the end of the sequence: scan Agent Docs' `adr/` directory for the highest existing number and add one. Never renumber existing ADRs. Existing numbers stay stable.

## Similar and conflicting ADRs

When a new ADR resembles an existing one, keep both. Flag them for maintainer review and write a summary of how they differ, so the maintainer can decide whether to consolidate them.

When two ADRs record conflicting decisions, flag them for maintainer review. Do not silently pick one, rewrite the older decision, or merge the two.

## When to offer an ADR

All three of these must be true:

1. Would changing it later be an exception, not normal iteration? A durable constraint stays put as the work goes on; behavior expected to change under normal iteration belongs in a design doc.
2. Is it surprising without context? A future reader will look at the code and wonder "why on earth did they do it this way?"
3. Is it the result of a real trade-off? There were genuine alternatives and you picked one for specific reasons

If a decision would change under normal iteration, it is design-doc behavior, not an ADR. If it's not surprising, nobody will wonder why. If there was no real alternative, there's nothing to record beyond "we did the obvious thing."

### What qualifies

- **Architectural shape.** "We're using a monorepo." "The write model is event-sourced, the read model is projected into Postgres."
- **Integration patterns between contexts.** "Ordering and Billing communicate via domain events, not synchronous HTTP."
- **Technology choices that carry lock-in.** Database, message bus, auth provider, deployment target. Not every library: just the ones that would take a quarter to swap out.
- **Boundary and scope decisions.** "Customer data is owned by the Customer context; other contexts reference it by ID only." The explicit no-s are as valuable as the yes-s.
- **Deliberate deviations from the obvious path.** "We're using manual SQL instead of an ORM because X." Anything where a reasonable reader would assume the opposite. These stop the next engineer from "fixing" something that was deliberate.
- **Constraints not visible in the code.** "We can't use AWS because of compliance requirements." "Response times must be under 200ms because of the partner API contract."
- **Rejected alternatives when the rejection is non-obvious.** If you considered GraphQL and picked REST for subtle reasons, record it; otherwise someone will suggest GraphQL again in six months.

## Before recording an ADR

Run the ADR offer check in the domain-modeling skill before recording; see [SKILL.md](./SKILL.md#offer-adrs-sparingly).
