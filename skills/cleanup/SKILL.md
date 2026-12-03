---
name: cleanup
description: "Close a work item's Agent Docs state - accept its durable knowledge or abandon it - on the maintainer's explicit request, never automatically."
---

Finished work leaves state behind on its inner branch: the spec that proposed it, the tickets that drove it, the research that fed it, and any glossary or ADR edits made along the way. The durable record is the glossary and the ADRs; the work item's branch holds the rest. This skill closes a work item one of two ways.

Call the Skill tool with "agent-docs" for Agent Docs' location, layout, and mechanics. Every command uses explicit `-C` targeting as defined by the agent-docs skill, so nothing touches the outer repo's tracked tree.

## Accept vs abandon

Accepting means the work is done and the maintainer approves the outer merge: promote the work item's durable knowledge to inner `main`, then discard the branch. Abandoning means the work is dropped: discard the branch whole.

Both are the maintainer's judgment. All tickets resolved is not the test: it means implementation is complete, not that the feature is closed. The work item's branch must survive the gap between the two, because post-implementation review, change requests, and revisits read it.

## Invocation

One mode: standalone, on the maintainer's explicit request (`/cleanup`). List the inner repo's work-item branches, present the candidates oldest first with each one's spec Status line and ticket statuses as context, and wait for the user to pick before closing anything. A wayfinder effort branch carries `map.md` instead of `spec.md`; present its map's Destination and ticket statuses the same way. Nothing is closed without confirmation. Every work item is a candidate - status is context, not a filter - because an abandoned one has tickets that never resolve and still needs a path out of Agent Docs.

Cleanup never runs automatically. The skills that build a feature end at the commit or the PR; the maintainer's explicit request is the only trigger, commonly a final commit before submitting a pull request, or a sweep once the results are accepted.

For each work item the maintainer picks, ask whether to accept or abandon it, then run the matching recipe.

Accept:

```sh
git -C "$agent_docs" switch main
git -C "$agent_docs" checkout "$slug" -- glossary.md adr/
git -C "$agent_docs" diff --cached --quiet || git -C "$agent_docs" commit -m "Promote durable knowledge from $slug"
git -C "$agent_docs" branch -D "$slug"
```

Abandon:

```sh
git -C "$agent_docs" switch main
git -C "$agent_docs" branch -D "$slug"
```

Use `-D` because a closed work item's disposable docs are intentionally discarded: its durable decisions already live on inner `main` when accepted, and nothing is kept when abandoned. Confirm the result: `git -C "$agent_docs" branch --list "$slug"` returns nothing.
