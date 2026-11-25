# The writing standard travels in the i-want router, not the steering file

The writing standard previously shipped as a managed block that the setup skill wrote into the steering file and update replaced in place (ADR 0001), on the theory that only inline-in-steering delivery reached the agent on turn one. Zero-config deletes the setup skill and stops writing steering files, so that delivery path no longer exists. The standard now travels inline in i-want, the entry skill the user invokes at the start of a prompt: i-want applies the standard to everything the session produces, includes it verbatim in every subagent dispatch prompt so delegated work returns in the same voice, and asks the user to re-invoke /i-want after compaction.

The steering file changes role from written to read: skills discover it at runtime for the repo's own rules - alongside lint configs, contributing docs, and the conventions the code shows - and never write it. Repo standards govern repo artifacts whenever the repo expresses them; the writing standard governs how agent output reads, unconditionally, on top of any repo's prose rules.

Supersedes ADR 0001 (the writing standard ships as a managed steering-file block), which keeps its original wording as a dated record.

## Consequences

- Coverage now depends on the user invoking /i-want; the post-compaction reminder exists because compaction drops the standard mid-session, and it announces the gap instead of hiding it.
- The approved-change-list process for the block's wording (ADR 0001's consequence) is gone with the block; wording changes are ordinary skill changes, shipped through the skill set's own review.
- A repo that expresses no prose standard gets no announcement: the writing standard applies and work proceeds.
