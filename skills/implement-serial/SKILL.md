---
name: implement-serial
description: "Implement the result of /to-spec and /to-tickets in code, one ticket at a time."
disable-model-invocation: true
---

You have been provided a spec. This spec should have tickets associated with it, describing how to implement the spec.

Call the Skill tool with "agent-docs" for Agent Docs' location and layout. The spec is at `dev/<feature>/spec.md` in Agent Docs and its tickets at `dev/<feature>/tickets/`; nothing about the feature is written into the repo's tree.

The goal is the entire spec implemented on a single **integration branch**, with every ticket's Status line at `resolved`.

The tickets are not a list of steps. They are a **task graph** with blocking relationships between them. This means there is always a **frontier** of tickets which are ready to be grabbed: tickets whose blockers are all resolved.

Run the whole implementation through **one implementer subagent** that works the frontier in sequence - `implement` applied per ticket until the graph is done. The single-implementer rule covers implementation only: exploration before it and `code-review` after it may use several subagents.

Communication to and from subagents should be sparse. Communicate primarily through **context pointers**: to the spec, tickets, research notes, and previous commits. Don't duplicate information already available via pointers.

## Steps

1. Read the spec and tickets from Agent Docs to understand the task graph.

2. (optional) Use an **exploration subagent** to conduct any exploration required by the tickets - relevant codebase files or external documentation. The exploration subagent saves its markdown notes as research in Agent Docs, at `dev/<feature>/research/`, where the **implementer subagent** can read them. This lets the implementer focus on implementation rather than exploration.

3. Create the integration branch. If the user asks for a PR, open a draft PR after the first ticket commit in step 4 (a branch with no commits ahead of main can't open one), marked as closing the spec and tickets.

4. Start one **implementer subagent** in the background, in its own worktree, working directly on the integration branch. One writer means no merger step: every ticket commit lands on the integration branch. The implementer owns the whole loop:
   - works the frontier one ticket at a time, in dependency order;
   - sets each ticket's Status line to `claimed` when it starts and `resolved` when the work is done and committed, committing Agent Docs with each change;
   - calls the Skill tool with `tdd` to build each ticket;
   - runs the typechecker and targeted test files regularly while working, and the full test suite once at the end of each ticket;
   - moves straight to the next frontier ticket after each commit;
   - reports when every ticket is `resolved`, or as soon as it is blocked: a test it cannot fix, a ticket it cannot complete, an ambiguity the spec does not answer.

   Keep this subagent session for the whole feature so it holds the codebase in context across tickets and review fixes. If the session ends with tickets still open, start a fresh implementer on the same worktree; ticket statuses tell it where the frontier is. When the implementer reports a blocker, unblock it (answer spec ambiguities, add research notes, adjust tickets) and tell it to resume.

5. Once every ticket is `resolved`, call the Skill tool with `code-review` on the integration branch. Send all review fixes to the implementer subagent from step 4, starting a fresh one on the same worktree if its session has ended.

6. If a draft PR exists, mark it ready for review and report the integration branch.

7. Clean up the implementer subagent worktree.

The feature is then ready for the maintainer to review; closing it is the maintainer's judgment, and cleanup removes the feature's state only on their explicit request.
