---
name: implement
description: "Implement a single ticket or all of a spec's tickets on an integration branch. Use when the user asks to implement a ticket, a spec, or its tickets."
---

# Implement

You have been provided a ticket or a spec. A spec comes with tickets that describe how to implement it.

Call the Skill tool with "agent-docs" for Agent Docs' location, layout, mechanics, status vocabulary, domain language, and degradation; ensure the work item's directory exists through it at session start. Specs and tickets live in Agent Docs, never in the repo's tree.

## Design truth

Design docs hold the current behavior and rules for one subject. Read the matching subjects for the area you work in, alongside the glossary and ADRs, before the first ticket.

For every ticket that changes behavior, update the effort's affected design draft, or add a retired subject to the effort's retired list, as the agent-docs skill defines. Write drafts and retired-list entries only; durable design changes only at close-docs accept, never from an implement run. A ticket that only refactors code without changing behavior leaves the drafts alone.

The domain-modeling skill owns the content rules for a design doc.

## Scope

If the user passed a ticket reference, read that ticket from Agent Docs and state its title before starting; if the reference is ambiguous, ask. Otherwise, implement the spec's whole ticket graph.

## The ticket graph

The tickets are not a list of steps. They are a **task graph** with blocking relationships between them. This means there is always a **frontier** of tickets ready to be worked: unresolved tickets whose blockers are all resolved.

The goal is the entire scope implemented on a single **integration branch**, with every ticket's Status line at `resolved`.

## Before the first ticket

Settle two things before the first dispatch, and state them:

- The **seams** the tests will use, per the tdd skill: take them from the spec's Testing Decisions; when the source has none, derive them at the highest existing seam.
- The **fixed point** code-review will diff against at the end: the branch the integration branch forked from.

Create the integration branch. If the user asks for a PR, open a draft PR after the first landing (a branch with no commits ahead of main can't open one), marked as closing the spec and tickets.

Check the working tree is clean. If it is not, ask: stash the changes, work in a fresh session, or work in an outer worktree.

## Per-ticket loop

Take the first frontier ticket in dependency order, then:

1. Claim it: set its Status line to `claimed` in the docs worktree and commit it on the single ref `refs/agent-docs/main`, as the agent-docs skill defines.
2. Dispatch a fresh **implementer subagent**, and wait for its report before the next ticket. Name the ticket in the dispatch and give the implementer context pointers to the spec, the tickets, the settled seams, the fixed point, and any research notes. Don't duplicate information the pointers already carry.
3. When the implementer reports done, resolve it: set the Status line to `resolved` the same way.

One writer at a time: the implementer works directly on the integration branch in this session's checkout, so every code commit lands there and no merger step exists.

Each implementer:

- confirms the checkout is on the integration branch before starting, and switches onto it if not;
- calls the Skill tool with `tdd` to build the ticket at the settled seams, running the typechecker and targeted test files regularly and the full test suite once at the end;
- updates the effort's affected design draft or retired list when the ticket changes behavior, as the Design truth section defines;
- commits the work on the integration branch;
- reports done, or blocked: a test it cannot fix, work it cannot complete, an ambiguity the spec does not answer.

An implementer never prompts for a user: the dispatch context carries everything, and questions come back in its report.

When an implementer reports a blocker, unblock it (answer spec ambiguities, add research notes, adjust tickets) and dispatch a fresh implementer for the same ticket.

## After the graph

1. Once every ticket is `resolved`, call the Skill tool with `code-review` on the integration branch against the settled fixed point. Dispatch a fresh implementer subagent to fix the findings on the integration branch.
2. If a draft PR exists, mark it ready for review and report the integration branch.

The feature is then ready for the maintainer to review; closing it is the maintainer's judgment.

## Parallel mode

When the user explicitly asks for parallel implementation and the graph has independent tickets, run several implementers concurrently. The deltas from the serial loop:

- Each implementer works in its **own outer worktree** on its **own branch** forked from the integration branch: two concurrent writers cannot share one checkout or index.
- Status writes move to **you**, the orchestrator, for the whole run: implementers run concurrently, and the docs worktree's single checkout has one index, so only the orchestrator commits status changes. Claim each ticket when its implementer starts; resolve it when its work lands.
- Land each completed implementer's branch with a **merger subagent**: squash-merge (`git merge --squash`) as one commit named for the ticket. The integration branch reads as one commit per ticket, with no merge bubbles; a regular merge is justified only when the user asks to preserve the branch's history. The implementer does not sync the integration tip into its own branch, so conflicts from a moved tip surface at landing, where the merger resolves them.
- When a landing changes the frontier, dispatch implementers for the newly available tickets.
- After the end-of-run code-review and the fix pass, clean up every implementer worktree and delete its branch: a squash-merged branch is fully absorbed into its landing commit.
