---
name: implement
description: "Implement a piece of work based on a spec or set of tickets."
disable-model-invocation: true
---

Implement the work described by the user in the spec or tickets.

Call the Skill tool with "work-tracker" for the store's location and layout; specs and tickets live in the store, never in the repo's tree.

If the user passes a ticket reference, read it from the store (`dev/<feature>/tickets/NN-slug.md`) and state its title before starting. If the reference is ambiguous, ask.

Set the ticket's Status line to `claimed` when you start and `resolved` when the work is done and committed; commit the store with each change.

Call the Skill tool with "tdd" where possible, at pre-agreed seams.

Run typechecking regularly, single test files regularly, and the full test suite once at the end.

Once done, call the Skill tool with "code-review" to review the work.

Commit your work to the current branch.
