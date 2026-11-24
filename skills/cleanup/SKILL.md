---
name: cleanup
description: Remove features' local tracker state - the feature directory with its spec, tickets, comments, and research - when the maintainer closes them. Runs only on the maintainer's explicit request, never automatically; commonly as a final commit before submitting a PR, or as a sweep when the results are accepted.
---

Finished work leaves state behind: the spec that proposed it, the tickets that drove it, the comments and research that fed it. The durable record is the glossary and the ADRs written along the way; git history retains whatever the workspace drops. This skill removes the state.

The issue tracker config should have been provided to you (the repo's `docs/agents/issue-tracker.md` or the conversation). If not, use the **fallback root**: a stand-in repository root in the OS temp directory at `%TEMP%/<repo-slug>/` (`$TMPDIR`, else `/tmp`; `%TEMP%` on Windows; the slug is `<owner>-<repo>` from the git remote when one exists, else the checkout directory's name), with a local markdown tracker under it at `docs/tasks/`. Every `docs/` convention reads under the fallback root; write nothing into the real repo. State the fallback path to the user. The fallback root is disposable - the OS may clear it, so confirm it exists at session start; its state is outside git, so removal there is final, guarded by the containment check and the confirmation. On a hosted tracker (GitHub, GitLab, ...) the tracker's state lives on the host and there is no local state to remove: report that and stop.

## What it removes

A feature's directory under the tracker path, wholesale: `spec.md`, `issues/`, `research/`, comments, everything in it. Wayfinder effort maps too: a map directory the maintainer closes, its `research/` included.

## What it protects

Never removed: the glossary, the ADRs, and the rejected-request KB. These exist to persist and steer future agents. Anything a durable document needs from the state being removed must already be distilled into it; if it is not, surface that instead of deleting.

## What finished means

Ticket status is the tracker's fact; finished is the maintainer's judgment. A feature is finished when the maintainer closes it - reviewed and accepted, with no further changes coming - and closure is asserted by including the feature in a cleanup request. All tickets resolved is not the test: it means implementation is complete, not that the feature is closed, and the tracker state must survive the gap between the two, because post-implementation review, change requests, and revisits to earlier sessions all read it. A wayfinder effort is finished the same way.

## Invocation

One mode: standalone, on the maintainer's explicit request (`/cleanup`). Scan the tracker path for feature directories and effort maps, present the candidates oldest first with each one's ticket status as context, and wait for the user to pick before removing anything. Nothing is deleted without confirmation. Every directory is a candidate - ticket status is context, not a filter - because an abandoned or wontfix feature has tickets that never resolve and still needs a path out of the tracker.

Cleanup never runs automatically. The skills that build a feature end at the commit or the PR; the maintainer's explicit request is the only trigger, commonly a final commit before submitting a pull request, or a sweep once the results are accepted.

For every removal:

1. **Containment check.** Nothing outside the directory may reference anything inside it. Scan the glossary, the ADRs, the steering file, the other tracker directories, and any research outside the directory for references into it. If one is found, surface it and stop; the removal does not proceed until the reference is resolved.
2. **Remove the directory.** Git history retains it. On a project without git the deletion is final: the containment check and the confirmation are the only guards.
