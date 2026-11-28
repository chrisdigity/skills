# chrisdigity/skills

Zero-config engineering skills for AI coding agents adapted from [mattpocock/skills](https://github.com/mattpocock/skills). Use them on any repository without polluting the working tree: no setup rituals, no tracked config files, and no agent docs committed to repos you don't own.

## Quickstart

Requires Node.js 22.20+. Install from any project directory:

```bash
npx skills@latest add chrisdigity/skills
```

Start any prompt with `/i-want` followed by your request in plain English:

```text
/i-want to turn this rough idea into a spec and tickets
/i-want to diagnose why the auth middleware drops headers on redirect
/i-want a code review on my uncommitted changes
/i-want a prototype for a local SQLite cache layer
```

`/i-want` classifies your request, loads the single best match from the available skills, injects the session writing standard, and gets to work. If no specialist skill fits, it answers directly.

## Why the adaptation?

Upstream `mattpocock/skills` assumes you own the repository and can commit specialized agent documentation, managed blocks, and setup configs into it. This adaptation makes the workflow portable across any codebase:

* Zero repo footprint: Specs, tickets, and research live on an isolated `agent-docs` branch checked out inside `.git`. Nothing appears in `git status`, nothing gets wiped by `git clean`, and every linked worktree shares the same state.
* One entry point: Instead of memorizing individual slash commands, `/i-want` routes your plain-English intent automatically (see `skills/i-want/SKILL.md`).
* No setup ritual: Skip initialization scripts and convention files. Skills discover your repo's existing lint rules, steering files, and contributing docs at runtime.
* Uses your existing tracker: Reads GitHub Issues (or whatever tracker you specify) rather than maintaining a separate issue store.

## Available skills

- Engineering: `agent-docs`, `cleanup`, `code-review`, `codebase-design`, `diagnosing-bugs`, `domain-modeling`, `implement`, `implement-serial`, `implement-spec`, `improve-codebase-architecture`, `i-want`, `pr`, `prototype`, `research`, `retro`, `tdd`, `to-spec`, `to-tickets`, `triage`, `wayfinder`, `wizard`
- Productivity: `grilling`, `handoff`, `teach`, `to-questionnaire`, `wait-what`, `writing-for-agents`

You can invoke any skill directly (like `/code-review` or `/tdd`), though starting with `/i-want` is recommended. Individual skills only carry task instructions, whereas `/i-want` acts as the session wrapper that loads the plain-ASCII writing standard, propagates it to spawned subagents, and notes mid-session context compaction.

The plain-ASCII writing standard prioritizes direct, natural-sounding technical prose so engineering docs and agent output remain unambiguous and complete. The trade-off is that `/i-want` intentionally suppresses stylistic formatting, making it ill-suited for drafting decorative READMEs, marketing copy, or rich unicode layouts. For those tasks, invoke the underlying skill directly or run without `/i-want`.

## Under the hood

* Agent Docs layout: Work state lives inside `.git` (`dev/<feature>/spec.md`, `dev/<feature>/tickets/NN-slug.md`, research notes, and drafts). Specs and tickets track state via inline status lines (`ready-for-agent`, `claimed`, `resolved`) and explicit blocking edges.
* Promoting docs: Glossaries and ADRs live in Agent Docs; when a repo wants them versioned visibly, promotion copies them to tracked `docs/` and the promoted copy becomes authoritative. This repository keeps them in Agent Docs.
* Upstream syncs: Changes flow one-way from `mattpocock/skills`. Syncing is handled as a standard research task and tracked via the commit hash below.
* Reading Agent Docs: IDE file trees hide `.git`, but the checkout holds ordinary files. In a terminal, from the repo root:

```bash
git ls-tree -r agent-docs --name-only         # everything Agent Docs tracks
git show agent-docs:dev/<feature>/spec.md     # read a spec before approving it
code .git/agent-docs                          # open the whole store as a folder
```

## License and credits

MIT licensed. See [LICENSE.md](LICENSE.md).

Heavily adapted from [mattpocock/skills](https://github.com/mattpocock/skills) by Matt Pocock (last synced at [6f7f783](https://github.com/mattpocock/skills/commit/6f7f7831a625f040a8e06a0e7954826b87ce775a)).
