# chrisdigity skills

Language for this repository: a fork of Matt Pocock's engineering skills, reworked so the skills run zero-config with per-repo work state in Agent Docs, and this repository's committed docs carry the durable record.

## Work in Agent Docs

**Agent Docs**:
Planned work - feature specs, tickets, and research - held at .git/agent-docs, a worktree checkout of branch agent-docs that every linked worktree of the repo shares, until cleanup or rejection. Planned work lives here; raw intake does not.
_Avoid_: work tracker, store, scratchpad, wip, tracker, fallback root, fallback tracker, disposable docs

**issue tracker**:
The system where incoming issues are received and managed: GitHub Issues, another hosted tracker, or a local issue store the user already keeps - whatever the prompt designates; a project may have several. Not set up by this skill set, and skills never create issues unless explicitly asked, with the details supplied by the user. Issues are raw problems and requests, never planned work; an issue that needs fleshing out moves into Agent Docs as a spec, and an issue addressable as-is is handled in conversation and stored nowhere.
_Avoid_: backlog

**feature spec**:
The proposal document at dev/<feature>/spec.md in Agent Docs, written by to-spec; it describes one feature's problem, user stories, and implementation decisions, and is removed by cleanup when the maintainer closes the feature.
_Avoid_: wip spec, spec

**ticket**:
One tracer-bullet slice of a feature, with declared blocking edges, at dev/<feature>/tickets/NN-slug.md in Agent Docs.
_Avoid_: task, issue

**wayfinding**:
The map-and-ticket system wayfinder runs over Agent Docs: a map file with one child ticket per question, claimed and resolved by status, with the frontier listing open, unblocked, unclaimed tickets.

**feature closed**:
The maintainer's judgment that a feature is done: reviewed and accepted, with no further changes coming, its Agent Docs state eligible for removal. Asserted by including the feature in a cleanup request; not derivable from ticket status, which only says implementation is complete.
_Avoid_: done, finished

**cleanup**:
The skill that removes closed work's state from Agent Docs on the maintainer's explicit request, never automatically: a feature directory removed wholesale, its research included; the agent-docs branch's history retains what Agent Docs drops.
_Avoid_: archive

## Reference docs

**research doc**:
A point-in-time, cited findings file in Agent Docs. Research not yet attached to a feature lives at dev/<topic>.md; research a feature consumes moves into dev/<feature>/research/ and is removed with the feature's state. Durable documents receive distilled findings, never research paths.

**rejected request**:
A feature spec labeled out-of-scope in Agent Docs: the problem as requested, and the reason it was rejected, kept for dedup. Triage reads existing out-of-scope specs before evaluating new requests; a rejection whose reasoning passes the ADR bar graduates to adr/. Cleanup never removes one; only an explicit maintainer request does.
_Avoid_: rejected-request KB, out-of-scope directory, divergence list

## Distribution

**zero-config**:
The property of a skill that runs correctly in any repository with no setup step and no setup-written configuration files: the skill discovers at runtime whatever it needs (repo standards, Agent Docs' location) instead of reading managed config. Per-repo state still exists - glossary, ADRs, work items - it lives in Agent Docs, which the skill locates at runtime, not in configuration. _Avoid_: stateless (ambiguous), unconfigured.

**promotion**:
The agent's move of the glossary or ADRs from Agent Docs into the repo's committed docs/, made when the agent judges the repo wants them. The promoted location is authoritative from then on, and Agent Docs' copy yields to it.

**upstream**:
Matt Pocock's original skill set, from which these skills derive; this fork's design has since diverged fundamentally. A README line records the last date upstream was reviewed, and new upstream checks are ordinary research requests, not an import process.

**fork**:
A derived, independently maintained copy of upstream; updates flow from upstream into it, never back. This repository is the fork, installed into projects with npx skills add chrisdigity/skills.
_Avoid_: template repo

**steering file**:
The repo's own agent instruction file: AGENTS.md, or CLAUDE.md where that is what already exists. Read at runtime for the repo's rules when present; never written by this skill set except as an optional one-line pointer the user adds themselves. A repo may have none - the writing standard then governs alone.

**writing standard**:
The standard governing how all agent output reads; carried inline in the i-want skill so it loads with the router at the start of a session, applied on top of any repo's own prose rules.
