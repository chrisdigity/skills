---
name: implement-serial
description: "Implement the result of /to-spec and /to-tickets in code, one ticket at a time."
---

You have been provided a spec. This spec should have tickets associated with it, describing how to implement the spec.

Call the Skill tool with "agent-docs" for Agent Docs' location, layout, and mechanics; get or create the work item's inner branch through it at session start. The spec is at `dev/<feature>/spec.md` in Agent Docs and its tickets at `dev/<feature>/tickets/`; nothing about the feature is written into the outer repo's tree.

The goal is the entire spec implemented on a single **integration branch**, with every ticket's Status line at `resolved`.

The tickets are not a list of steps. They are a **task graph** with blocking relationships between them. This means there is always a **frontier** of tickets which are ready to be grabbed: tickets whose blockers are all resolved.

Serial is about order, not about one long-lived context: work the tickets one at a time, each in a **fresh implementer subagent**, until the graph is done. One ticket per subagent keeps every context window at the size its ticket was sized for; the spec, the tickets, and the integration branch carry state between subagents. The fresh-per-ticket rule covers implementation only: exploration before it and `code-review` after it may use several subagents.

Communication to and from subagents should be sparse. Communicate primarily through **context pointers**: to the spec, tickets, research notes, and previous commits. Don't duplicate information already available via pointers.

## Steps

1. Read the spec and tickets from Agent Docs to understand the task graph.

2. (optional) Use an **exploration subagent** to conduct any exploration required by the tickets - relevant codebase files or external documentation. The exploration subagent saves its markdown notes as research in Agent Docs, at `dev/<feature>/research/`, where the **implementer subagent** can read them. This lets the implementer focus on implementation rather than exploration.

3. Create the integration branch. If the user asks for a PR, open a draft PR after the first ticket commit in step 4 (a branch with no commits ahead of main can't open one), marked as closing the spec and tickets.

4. For each ticket, dispatch a fresh **implementer subagent** in an outer worktree, working directly on the integration branch - one writer at a time means no merger step in the outer repo: every code commit lands on the integration branch. Reuse one outer worktree for the whole run, and dispatch one implementer at a time, waiting for its report before the next. Name the ticket in the dispatch - take the first frontier ticket in dependency order - and give the implementer context pointers to the spec, the tickets, and any research notes. Each implementer calls the Skill tool with `implement` for its one ticket and owns the loop for it:
   - claims the ticket: sets its Status line to `claimed`, written in the inner repo's checkout and committed on the work branch using explicit `-C` targeting as defined by the agent-docs skill;
   - builds it with `tdd`, running the typechecker and targeted test files regularly and the full test suite once at the end;
   - commits the work on the integration branch;
   - sets the ticket's Status line to `resolved` the same way;
   - reports done, or blocked: a test it cannot fix, work it cannot complete, an ambiguity the spec does not answer.

   When an implementer reports a blocker, unblock it (answer spec ambiguities, add research notes, adjust tickets) and dispatch a fresh implementer for the same ticket.

5. Once every ticket is `resolved`, call the Skill tool with `code-review` on the integration branch. Dispatch a fresh **implementer subagent** to fix the findings on the integration branch.

6. If a draft PR exists, mark it ready for review and report the integration branch.

7. Clean up the implementer subagent outer worktree.

The feature is then ready for the maintainer to review; closing it is the maintainer's judgment.
