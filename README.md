# chrisdigity/skills

Zero-config engineering skills for AI coding agents adapted from [mattpocock/skills](https://github.com/mattpocock/skills). Use them on any repository without polluting your branches: no setup rituals, no tracked config files, and no agent docs on your branches.

## Quickstart

Requires Node.js 22.20+. Install from any project directory:

```bash
npx skills@latest add chrisdigity/skills
```

Copy `config/AGENTS.md` into your global `AGENTS.md` (for example `~/.config/opencode/AGENTS.md`): it carries the writing standard and the skill invocation gate.

Reference a skill anywhere in a prompt:

```text
Turn this rough idea into a spec using /to-spec
Before I commit to this architecture, run /grilling on my plan
The auth middleware drops headers on redirect, help me with /diagnosing-bugs
Run a /code-review on my uncommitted changes
Build a /prototype for a local SQLite cache layer
```

## Why the adaptation?

Upstream `mattpocock/skills` assumes you own the repository and can commit specialized agent documentation, managed blocks, and setup configs into it. This adaptation makes the workflow portable across any codebase:

* Zero repo footprint: Specs, tickets, research, glossary edits, ADRs, and design docs live in a docs worktree at `.agent-docs` in your repository's main worktree. The checkout is visible and searchable in your editor like any other directory, with no editor settings anywhere. Its history lives under `refs/agent-docs/` in your repository's object database, so no docs ref appears in the branch list. A `.git/info/exclude` entry written at creation keeps `git status` clean. Plain `git clean -xdf` leaves the checkout in place, because Git refuses to delete a directory holding a `.git` entry. `git clean -xffdx`, `-ff`, or manual deletion destroys the checkout; the refs survive, and session-start hygiene rebuilds the checkout from them.
* No setup ritual: Skills discover your repo's existing lint rules, steering files, and contributing docs at runtime instead of relying on initialization scripts or convention files.
* Existing issue trackers: Skills read GitHub Issues (or whichever tracker you specify) rather than maintaining a separate issue store.
* Global writing standard: The plain-ASCII writing standard lives in your global `AGENTS.md` (for example `~/.config/opencode/AGENTS.md`), so every session and subagent carries it without a wrapper skill or repo-level config.

## Available skills

* Engineering: `agent-docs`, `close-docs`, `code-review`, `codebase-design`, `diagnosing-bugs`, `domain-modeling`, `implement`, `improve-codebase-architecture`, `pr`, `prototype`, `research`, `retro`, `tdd`, `to-spec`, `to-tickets`, `triage`, `wayfinder`, `wizard`
* Productivity: `grilling`, `handoff`, `teach`, `to-questionnaire`, `wait-what`, `writing-for-agents`

## Under the hood

* Agent Docs: Work state lives in a docs worktree at `.agent-docs` in your repository's main worktree. Work items each get a directory under `dev/`, and one checkout is always on the single ref `refs/agent-docs/main`. The `agent-docs` skill is its single definition: location, layout, design docs, work item state, closing, degradation, and transfer. A consuming repository's tracked files cite no Agent Docs path.
* Design docs: behavior and rules expected to change live in the durable record as current truth, drafted inside an effort and promoted on accept. They carry a `Last modified` date, hold no links or implementation detail, and are rewritten in place as behavior changes.
* Closing a work item: after the outer merge lands, run `/close-docs`: accepting promotes an effort's glossary and ADR files to the durable record, replaces or creates durable design subjects wholesale, and deletes the durable subjects listed in the effort's retired list; abandoning removes the directory whole. Nothing closes automatically.
* Research retention: research findings are durable from birth. They live in the durable record's `research/` directory, outside the work items `/close-docs` removes. The `research` skill checks `research/` for prior findings on a topic before investigating, and refreshes stale files in place.
* Reading Agent Docs: the docs worktree is an ordinary directory - open it in your editor's file tree and search it like any other code. For history, pass `-C` explicitly so Git targets the docs worktree rather than the outer repo's working tree:

```bash
git -C .agent-docs log --oneline refs/agent-docs/main               # the single ref's history
git -C .agent-docs show refs/agent-docs/main:dev/<feature>/spec.md  # read a work item's spec
```

## Checks

Two fixture scripts in `.github/checks/` pin the repo's contracts. The first pins the Agent Docs mechanics to observable Git behavior: it builds a throwaway outer repo in a temp directory, creates Agent Docs in it as a docs worktree, and asserts on the result. The second reads the skill files statically and asserts the skill graph's shape. A GitHub Actions workflow (`.github/workflows/checks.yml`) runs both on every push:

```bash
bash .github/checks/agent-docs-mechanics.sh       # docs worktree creation, hygiene, and recovery, refspace and worktree isolation, accept, abandon, design lane, degradation, transfer rules
bash .github/checks/skill-graph.sh                # skill names, openai.yaml adapters, README roster, skill references, relative Markdown references
```

The mechanics fixture observes only Git and filesystem state; it never inspects skill prose. The skill-graph check inspects only the skill files: frontmatter names against directories, the per-skill adapters, the README roster against the skill directories, skill-to-skill references, and relative Markdown references.

## License and credits

MIT licensed. See [LICENSE.md](LICENSE.md).

Heavily adapted from [mattpocock/skills](https://github.com/mattpocock/skills) by Matt Pocock (last synced at [6f7f783](https://github.com/mattpocock/skills/commit/6f7f7831a625f040a8e06a0e7954826b87ce775a)).
