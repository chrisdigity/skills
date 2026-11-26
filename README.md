# chrisdigity/skills

Engineering skills for AI coding agents. The skills run zero-config: no setup step, no configuration files written into your repo - per-repo work state lives in Agent Docs, a hidden worktree checkout inside `.git` that every linked worktree shares.

Derived from [mattpocock/skills](https://github.com/mattpocock/skills); last reviewed upstream at [6f7f783](https://github.com/mattpocock/skills/commit/6f7f7831a625f040a8e06a0e7954826b87ce775a) (2026-11-25).

## How it works

Start every prompt with `/i-want` and the request in plain English. It applies the writing standard for the whole session, routes to the one skill that matches, and answers directly when no specialist is needed. The routing table in `skills/i-want/SKILL.md` is the flow, kept current by the same review that keeps the skills themselves honest.

The mechanics underneath:

- Agent Docs hold all work state: feature specs at `dev/<feature>/spec.md`, tickets at `dev/<feature>/tickets/NN-slug.md`, research findings, and the glossary and ADRs while they live uncommitted. Nothing work-related lands in the repo tree, and Agent Docs survives `git clean` because it lives inside `.git`.
- Specs and tickets carry status lines (`ready-for-agent`, `claimed`, `resolved`) instead of configured labels; blocked work declares its blocking edges.
- Skills discover repo standards at runtime (steering file, lint configs, contributing docs) and follow them for code and docs; the writing standard governs agent prose unconditionally on top.
- Glossary and ADRs start in Agent Docs; when a repo wants them committed, they are promoted into `docs/` and the promoted copy becomes authoritative. This repository runs promoted.

## Skills

26 skills. The routing table in `skills/i-want/SKILL.md` is the index; each skill's SKILL.md describes when to use it.

- Engineering: agent-docs, cleanup, code-review, codebase-design, diagnosing-bugs, domain-modeling, implement, implement-spec, improve-codebase-architecture, i-want, pr, prototype, research, retro, tdd, to-spec, to-tickets, triage, wayfinder, wizard
- Productivity: grilling, handoff, teach, to-questionnaire, wait-what, writing-for-agents

## Differences from upstream

- No setup ritual: no setup skill, no managed blocks, no docs conventions to populate before the first useful command.
- One entry point routes: upstream skills are each invoked directly; here `/i-want` classifies the request and loads the single best match.
- Work state lives inside `.git` on branch `agent-docs`, invisible to `git status` and `git clean`, rather than tracked files in the repo.
- Issues stay in your existing tracker (GitHub Issues or anything else you designate); the skills read them and never create an issue store.
- Upstream updates flow one way, never back; a fresh upstream review is an ordinary research request, recorded by updating the marker line's commit.

## Install

The skills CLI requires Node.js 22.20 or later. From any project:

```bash
npx skills@latest add chrisdigity/skills
```

## License

This repository is MIT licensed; see [LICENSE.md](LICENSE.md). The copyright line credits Matt Pocock, whose skill set this repository adapts.
