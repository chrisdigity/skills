---
name: close-docs
description: "Close a work item's Agent Docs state - accept its durable knowledge or abandon it - on the maintainer's explicit request, never automatically."
---

Finished work leaves state behind in its effort directory: the spec that proposed it, the tickets that drove it, and its provisional glossary, ADR, and design files. The durable record is the top-level glossary, ADRs, design docs, and research; the effort directory holds the rest. This skill closes a work item one of two ways.

Call the Skill tool with "agent-docs" for Agent Docs' location, layout, mechanics, status vocabulary, domain language, and degradation; its targeting keeps every command off the outer repo's tracked tree.

## Accept vs abandon

Accepting means the work is done and the maintainer approves the outer merge: promote the effort's durable knowledge to the durable record, then discard the directory. Abandoning means the work is dropped: discard the directory whole.

Both are the maintainer's judgment. All tickets resolved is not the test: it means implementation is complete, not that the feature is closed. The effort directory must survive the gap between the two, because post-implementation review, change requests, and revisits read it.

## Invocation

One mode: standalone, on the maintainer's explicit request (`/close-docs`). List the docs worktree's work items - the directories under `dev/` - present the candidates oldest first with each one's spec Status line and ticket statuses as context, and wait for the user to pick before closing anything. A work item may carry a map, a spec, or both: a wayfinder effort presents its map's Destination and decision-ticket statuses; a planning-and-build item presents both. Nothing is closed without confirmation. Every work item is a candidate - status is context, not a filter - because an abandoned one has tickets that never resolve and still needs a path out of Agent Docs.

Cleanup never runs automatically. The skills that build a feature end at the commit or the PR; the maintainer's explicit request is the only trigger, commonly a final commit before submitting a pull request, or a sweep once the results are accepted.

For each work item the maintainer picks, ask whether to accept or abandon it, then run the matching recipe as the agent-docs skill defines. Accept promotes the effort's glossary, ADRs, and design subjects to the durable record, deletes the durable design subjects listed in the effort's retired list, and removes the effort directory; abandon removes the directory whole after the citation grep. Disposal is intentional: accept promotes durable knowledge first, and an abandoned directory is gone from the current tree. Confirm the result: the checkout no longer contains `dev/$slug`.
