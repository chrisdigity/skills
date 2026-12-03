---
name: implement-spec
description: "Implement the result of /to-spec and /to-tickets in code."
---

You have been provided a spec. This spec should have tickets associated with it, describing how to implement the spec.

Call the Skill tool with "agent-docs" for Agent Docs' location, layout, and mechanics; get or create the work item's inner branch through it at session start. The spec is at `dev/<feature>/spec.md` in Agent Docs and its tickets at `dev/<feature>/tickets/`; nothing about the feature is written into the outer repo's tree.

The goal is the entire spec implemented on a single **integration branch**, with every ticket's Status line at `resolved`.

The tickets are not a list of steps. They are a **task graph** with blocking relationships between them. This means there is always a **frontier** of tickets which are ready to be grabbed: tickets whose blockers are all resolved.

Start every subagent with a fresh context window.

Communication to and from subagents should be sparse. Communicate primarily through **context pointers**: to the spec, tickets, research notes, and previous commits. Don't duplicate information already available via pointers.

**Implementer subagents** should be run in the background where possible for maximum concurrency.

## Steps

1. Read the spec and tickets from Agent Docs to understand the task graph.

2. (optional) Use an **exploration subagent** to conduct any exploration required by the tickets - relevant codebase files or external documentation. The exploration subagent saves its markdown notes as research in Agent Docs, at `dev/<feature>/research/`, where every future subagent can read them. This lets **implementer subagents** focus on implementation rather than exploration.

3. Create the integration branch. If the user asks for a PR, open a draft PR after the first landing in step 5 (a branch with no commits ahead of main can't open one), marked as closing the spec and tickets.

4. Use a fresh **implementer subagent** for each ticket, each in its own outer worktree on its own outer branch. When an implementer starts, set its ticket's Status line to `claimed` in the inner repo's checkout and commit it on the work branch using explicit `-C` targeting as defined by the agent-docs skill. The orchestrator, not the implementers, writes the statuses: implementers run concurrently, and the inner repo's single checkout has one index, so only the orchestrator commits to it.

   Each implementer subagent:
   - confirms its worktree is based on the integration branch before starting, and resets onto it if not;
   - calls the Skill tool with `tdd` to build the ticket;
   - commits its work on its own branch and reports done; it does not merge the integration tip into its own branch - the merger reconciles at landing

5. Once an **implementer subagent** completes, land its work on the integration branch with a **merger subagent**: squash-merge the implementer branch (`git merge --squash`) as one commit named for the ticket. The integration branch then reads as a linear commit sequence, one commit per ticket, with no merge bubbles from the implementation flow; a regular merge is justified only when the user asks to preserve the branch's own history. The implementer does not sync the integration tip into its own branch, so conflicts from a moved tip surface at landing, where the merger resolves them. Every landing in this flow happens in the outer repo.

6. If this changes the **frontier** of available tickets, kick off more **implementer subagents** to work on the new tickets. This allows for maximum concurrency.

7. Once all tickets are complete, call the Skill tool with `code-review` on the integration branch. Fix all issues raised by the code review in a single fresh **implementer subagent**.

8. If a draft PR exists, mark it ready for review and report the integration branch.

9. Clean up all **implementer subagent** outer worktrees and delete their branches: a squash-merged branch is fully absorbed into its landing commit.

When a merger lands an implementer's work, set its ticket's Status line to `resolved` in the inner repo's checkout and commit it as in step 4. The feature is then ready for the maintainer to review; closing it is the maintainer's judgment.
