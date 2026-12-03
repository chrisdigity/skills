# chrisdigity/skills

Zero-config engineering skills for AI coding agents adapted from [mattpocock/skills](https://github.com/mattpocock/skills). Use them on any repository without polluting the working tree: no setup rituals, no tracked config files, and no agent docs committed to repos you don't own.

## Quickstart

Requires Node.js 22.20+. Install from any project directory:

```bash
npx skills@latest add chrisdigity/skills
```

Invoke a skill directly by name:

```text
/to-spec to turn this rough idea into a spec
/diagnosing-bugs to find why the auth middleware drops headers on redirect
/code-review on my uncommitted changes
/prototype for a local SQLite cache layer
```

## Why the adaptation?

Upstream `mattpocock/skills` assumes you own the repository and can commit specialized agent documentation, managed blocks, and setup configs into it. This adaptation makes the workflow portable across any codebase:

* Zero repo footprint: Specs, tickets, research, glossary edits, and ADRs live in a standalone inner Git repo inside `.git`, with one inner branch per work item and one checkout always on the active work item. Nothing appears in `git status`, nothing gets wiped by `git clean`, and the inner repo's branches never appear in the outer repo.
* No setup ritual: Skip initialization scripts and convention files. Skills discover your repo's existing lint rules, steering files, and contributing docs at runtime.
* Uses your existing tracker: Reads GitHub Issues (or whatever tracker you specify) rather than maintaining a separate issue store.
* One writing standard: The plain-ASCII writing standard lives in your global `AGENTS.md` (for example `~/.config/opencode/AGENTS.md`), not in any repo, so every session and subagent carries it without a wrapper skill.

## Available skills

- Engineering: `agent-docs`, `cleanup`, `code-review`, `codebase-design`, `diagnosing-bugs`, `domain-modeling`, `implement`, `implement-serial`, `implement-spec`, `improve-codebase-architecture`, `pr`, `prototype`, `research`, `retro`, `tdd`, `to-spec`, `to-tickets`, `triage`, `wayfinder`, `wizard`
- Productivity: `grilling`, `handoff`, `teach`, `to-questionnaire`, `wait-what`, `writing-for-agents`

## Under the hood

* Agent Docs layout: Work state lives in a standalone inner repo inside `.git`, with one inner branch per work item and one checkout always on the active work item's branch. Inner `main` holds only the durable record (`glossary.md` and `adr/`); each work item's branch adds `dev/<feature>/spec.md`, `dev/<feature>/tickets/NN-slug.md`, and research notes. A work item's glossary and ADR edits are provisional: they live on its branch and reach `main` only when the work is accepted. Specs and tickets track state via inline status lines (`ready-for-agent`, `claimed`, `resolved`) and explicit blocking edges.
* Closing a work item: Accept promotes a work item's glossary and ADR edits to inner `main`, then discards the branch; abandon discards the branch whole. Both run only on the maintainer's explicit request through `/cleanup`.
* Reading Agent Docs: IDE file trees hide `.git`, but the inner repo holds ordinary files. Pass `-C` explicitly so Git never targets the outer repo. From the repo root:

```bash
git -C .git/agent-docs branch --list                          # inner main and each work item
git -C .git/agent-docs show <slug>:dev/<feature>/spec.md      # read a work item's spec
```

* Browsing in VS Code: add this to your user `settings.json` (not a repo's `.vscode/`), so the inner repo shows in the Explorer while the rest of `.git` stays hidden:

```json
"files.exclude": {
    "!.git/agent-docs": true
}
```

## Checks

A fixture script in `.github/checks/` pins the Agent Docs mechanics to observable Git behavior: it builds a throwaway outer repo with an inner Agent Docs repo in a temp directory and asserts on the result. A GitHub Actions workflow (`.github/workflows/checks.yml`) runs it on every push as the final check:

```bash
bash .github/checks/inner-repo-mechanics.sh       # inner repo, branch and checkout isolation, accept, abandon, degradation, transfer rules
```

The script observes only Git and filesystem state; it never inspects skill prose.

## License and credits

MIT licensed. See [LICENSE.md](LICENSE.md).

Heavily adapted from [mattpocock/skills](https://github.com/mattpocock/skills) by Matt Pocock (last synced at [6f7f783](https://github.com/mattpocock/skills/commit/6f7f7831a625f040a8e06a0e7954826b87ce775a)).
