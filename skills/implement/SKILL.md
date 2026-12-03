---
name: implement
description: "Implement a piece of work based on a spec or set of tickets."
---

Implement the work described by the user in the spec or tickets.

Call the Skill tool with "agent-docs" for Agent Docs' location, layout, and mechanics; get or create the work item's inner branch through it at session start. Specs and tickets live in Agent Docs, never in the repo's tree.

If the user passes a ticket reference, read it from Agent Docs (`dev/<feature>/tickets/NN-slug.md`) and state its title before starting. If the reference is ambiguous, ask.

Set the ticket's Status line to `claimed` when you start and `resolved` when the work is done and committed. Write each status change in the inner repo's checkout and commit it on the work branch using explicit `-C` targeting as defined by the agent-docs skill. Never commit docs to the outer repo's current branch.

Call the Skill tool with "tdd" where possible, at pre-agreed seams.

Run typechecking regularly, single test files regularly, and the full test suite once at the end.

Once done, call the Skill tool with "code-review" to review the work.

Commit your work to the current branch.
