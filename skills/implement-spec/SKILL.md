---
name: implement-spec
description: "Implement the result of /to-spec and /to-tickets in code."
disable-model-invocation: true
---

You have been provided a spec. This spec should have tickets associated with it, describing how to implement the spec.

Call the Skill tool with "agent-docs" for Agent Docs' location and layout. The spec is at `dev/<feature>/spec.md` in Agent Docs and its tickets at `dev/<feature>/tickets/`; nothing about the feature is written into the repo's tree.

The goal is the entire spec implemented on a single **integration branch**, with every ticket's Status line at `resolved`.

The tickets are not a list of steps. They are a **task graph** with blocking relationships between them. This means there is always a **frontier** of tickets which are ready to be grabbed: tickets whose blockers are all resolved.

Start every subagent with a fresh context window.

Communication to and from subagents should be sparse. Communicate primarily through **context pointers**: to the spec, tickets, research notes, and previous commits. Don't duplicate information already available via pointers.

**Implementer subagents** should be run in the background where possible for maximum concurrency.

## Steps

1. Read the spec and tickets from Agent Docs to understand the task graph.

2. (optional) Use an **exploration subagent** to conduct any exploration required by the tickets - relevant codebase files or external documentation. The exploration subagent saves its markdown notes as research in Agent Docs, at `dev/<feature>/research/`, where every future subagent can read them. This lets **implementer subagents** focus on implementation rather than exploration.

3. Create the integration branch. If the user asks for a PR, open a draft PR after the first merge in step 5 (a branch with no commits ahead of main can't open one), marked as closing the spec and tickets.

4. Use a fresh **implementer subagent** for each ticket, each in its own worktree on its own branch. When an implementer starts, set its ticket's Status line to `claimed` and commit Agent Docs. Each implementer subagent:
   - confirms its worktree is based on the integration branch before starting, and resets onto it if not;
   - calls the Skill tool with `tdd` to build the ticket;
   - merges the integration branch tip into its own branch before reporting done

5. Once an **implementer subagent** completes, merge its work to the integration branch with a **merger subagent**.

6. If this changes the **frontier** of available tickets, kick off more **implementer subagents** to work on the new tickets. This allows for maximum concurrency.

7. Once all tickets are complete, call the Skill tool with `code-review` on the integration branch. Fix all issues raised by the code review in a single fresh **implementer subagent**.

8. If a draft PR exists, mark it ready for review and report the integration branch.

9. Clean up all **implementer subagent** worktrees.

When an implementer's work is merged, set its ticket's Status line to `resolved` and commit Agent Docs. The feature is then ready for the maintainer to review; closing it is the maintainer's judgment, and cleanup removes the feature's state only on their explicit request.
