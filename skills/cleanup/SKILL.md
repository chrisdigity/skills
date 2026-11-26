---
name: cleanup
description: "Remove closed features' state from Agent Docs - the feature directory with its spec, tickets, and research - on the maintainer's explicit request, never automatically."
---

Finished work leaves state behind: the spec that proposed it, the tickets that drove it, the research that fed it. The durable record is the glossary and the ADRs written along the way; the agent-docs branch's history retains whatever Agent Docs drops. This skill removes the state.

Call the Skill tool with "agent-docs" for Agent Docs' location and layout. The agent-docs branch keeps Agent Docs' history, so a removal is committed to Agent Docs and remains recoverable from the branch's past; nothing about the removal touches the repo's tree.

## What it removes

A closed feature's directory under `dev/`, wholesale: `spec.md`, `tickets/`, `research/`, everything in it.

## What it protects

Never removed: the glossary, the ADRs, and feature specs whose Status line reads `out-of-scope` - rejected requests persist for dedup. These exist to persist and steer future agents. Anything a durable document needs from the state being removed must already be distilled into it; if it is not, surface that instead of deleting.

## What closed means

Ticket status lines are Agent Docs' fact; feature closed is the maintainer's judgment. A feature is closed when the maintainer closes it - reviewed and accepted, with no further changes coming - and closure is asserted by including the feature in a cleanup request. All tickets resolved is not the test: it means implementation is complete, not that the feature is closed, and Agent Docs must survive the gap between the two, because post-implementation review, change requests, and revisits to earlier sessions all read it.

## Invocation

One mode: standalone, on the maintainer's explicit request (`/cleanup`). Scan `dev/` for feature directories, present the candidates oldest first with each one's spec Status line and ticket statuses as context, and wait for the user to pick before removing anything. A wayfinder effort directory carries `map.md` instead of `spec.md`; present its map's Destination and ticket statuses the same way. Nothing is deleted without confirmation. Out-of-scope specs are not presented for removal. Every other directory is a candidate - status is context, not a filter - because an abandoned feature has tickets that never resolve and still needs a path out of Agent Docs.

Cleanup never runs automatically. The skills that build a feature end at the commit or the PR; the maintainer's explicit request is the only trigger, commonly a final commit before submitting a pull request, or a sweep once the results are accepted.

For every removal:

1. Containment check: nothing outside the directory may reference anything inside it. Scan the glossary, the ADRs, the steering file, the other `dev/` directories, and any research outside the directory for references into it. If one is found, surface it and stop; the removal does not proceed until the reference is resolved.
2. Remove the directory and commit Agent Docs. The agent-docs branch's history retains it.
