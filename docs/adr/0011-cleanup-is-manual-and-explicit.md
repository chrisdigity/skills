# Cleanup is manual and explicit

Cleanup's inline mode - implement and implement-spec invoking it as their last step - is removed. The mode conflated two distinct states: implementation complete (every ticket resolved) and feature closed (the maintainer has reviewed the output, requested any changes, and accepted the result). Removing the work-tracker state at implementation-complete deleted the material the review window needs: post-implementation change requests, style or mechanical rework, and returns to earlier sessions to squash erroneous commits or do other task work all read the feature's spec, tickets, comments, and research.

The decision: cleanup runs only on the maintainer's explicit request, standalone, with confirmation. Feature closed is the maintainer's judgment, asserted by including the feature in a cleanup request, and is not derivable from ticket status. In the sweep, ticket status is context rather than a filter: every feature directory is a candidate, because an abandoned or wontfix feature has tickets that never resolve and still needs a path out of the work tracker. The common timings are a final commit before submitting a pull request - so the merge that lands the feature also lands the cleanup - and a sweep once the maintainer is happy with the results.

Supersedes the timing in ADR 0008 ("removed ... once all its tickets resolve"); ADR 0008's other decisions carry forward unchanged: promotion and subsystem specs stay removed, cleanup stays the owner of state removal, and the containment invariant is unchanged. The glossary gains feature closed, and the cleanup and feature spec entries state the maintainer's closure instead of the all-tickets-resolved condition.

## Consequences

- implement and implement-spec end at the commit or the PR, with no cleanup step.
- Work-tracker state outlives the build by design: a feature directory survives until the maintainer's explicit request, however many sessions pass in between.
- The finish condition is a judgment call, so nothing in the work tracker records it: no status line, no marker, no skill inference.

Amended 2026-11-26: the artifact this record calls the work tracker is now named Agent Docs (ADR 0012's amendment); the timing decision stands.
