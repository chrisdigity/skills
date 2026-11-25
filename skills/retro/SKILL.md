---
name: retro
description: "Conduct a retrospective on a coding session."
disable-model-invocation: true
---

The user has asked for a **retrospective**. You are suggesting improvements to the coding agent's **environment** to improve future runs. The environment is the skill set itself: the skills' folders, the i-want router that routes by their descriptions and carries the writing standard inline, and the repo's own guardrails. An improvement lands in a skill, in the router, or in a check the repo runs; repo artifacts follow the repo's own standards (see Precedence below).

## Steps

1. Call the Skill tool with `writing-for-agents` for the writing style guide.

2. Read the primary sources for the session the user specifies. This may mean searching through session logs on this machine. If the user doesn't specify a session, default to the current one.

3. Look for candidates for improvement in these categories.

- **Routing**: did the agent load the wrong skill, miss the right one, or hand-do a specialist's work? A skill's description is its routing surface: i-want routes by reading descriptions and carries no copy of the map, so a routing fix is a description fix. Sharpen the wording per writing-for-agents' context-pointer rules, or split a skill whose description triggers on two unrelated branches. _Use when_ the session routed wrong or skipped a skill it should have loaded.
- **Writing standard**: did output violate the standard i-want carries, or does one of its rules never change behavior? Propose the wording fix in i-want's standard itself; per writing-for-agents, a rule too weak to beat the default gets a stronger word, and a sentence that changes nothing is deleted. _Use when_ agent prose drifted from the standard.
- **Automated checks**: are there automated checks that could catch errors the agent made? Linting, typing, tests, filesystem linters? Read the repo's own check command first (its `package.json`/build-tool `lint`/`check` scripts, its CI workflow), so a check that already exists but sits unwired or silently broken is the finding, not a reinvention. A repo with no **guardrail** (no pre-commit hook and no CI job running its lint/typecheck/test command) is itself a finding: an un-linted repo is a standing missed opportunity, not a neutral default. _Use when_ the agent made a mistake an automated check could have caught, or the repo has no guardrail at all.
- **Coding standards**: a **mechanical** violation (a fixed syntactic pattern, a banned API, an import shape, a file-location rule) gets a deterministic check in the repo's own linter, a pre-commit hook, or a CI job, whichever the repo's language and existing guardrail make cheapest. Default to building the check over writing the rule. A genuine **judgement call** (cross-file consistency, "matches the surrounding style", anything no guardrail could substitute for) is made discoverable at its primary source, a contributing-doc line or a comment where the convention lives: code-review reads standards from primary sources at runtime, so a rule recorded nowhere it would look is a rule it never applies. _Use when_ the reviewer agent failed to catch a mistake.
- **Skill content**: did a skill's body carry stale guidance, sediment, or no-ops the session obeyed or ignored? Propose the prune per writing-for-agents (single source of truth, relevance, the no-op test), and point duplicated meanings at their one home: the work-tracker skill for store mechanics, i-want for the writing standard. _Use when_ a used skill's instructions no longer match the design or repeat another skill's.
- **Navigation**: how easy was it for the agent to find the right files? Are there hidden dependencies between skills? Would a **navigation pointer** make it easier: a pointer whose wording names the condition for reaching the material, per writing-for-agents? _Use when_ the session took a long time to find a piece of information.
- **Tool economy**: did the agent make expensive tool calls that could be streamlined? Is there any custom tooling (CLIs, MCPs) that is particularly token-inefficient? _Use when_ the agent made an expensive tool call.
- **Information access**: look for opportunities to increase the agent's access to information. Teeing dev server logs, readonly access to third-party services. _Use when_ a crucial piece of information was not available to the agent.

4. Present these candidates to the user, in order of severity.

## Reference

### Implementation vs Review

Remember that all work goes through two stages: implementation and review. The implementation agent has the most **context pressure**. They are responsible for exploration, writing code, and debugging failures.

The review agent has the least context pressure - it receives a diff, so no exploration needed. It often does not need to write code or debug.

This means that the review agent should be responsible for imposing coding standards, not the implementation agent.

### Where an improvement lands

- **A skill** (`skills/<name>/`): routing fixes go in the description, content fixes in the body. Every skill edit follows the `writing-for-agents` skill.
- **The router** (`skills/i-want/`): writing-standard, precedence, and subagent-dispatch fixes land in its inline sections. The router stays lightweight: a fix that belongs to one specialist skill goes to that skill, not the router.
- **The repo's guardrails** (`package.json` scripts, CI workflows, pre-commit hooks, the repo's linter config): deterministic checks live here, expressed the way this repo already expresses them.
- **The glossary and ADRs** in the work-tracker store, or their promoted committed copies: domain-language and decision gaps land there through `domain-modeling`, not in a new standards document.

### Precedence

Repo standards govern repo artifacts; the skill set's writing standard governs agent output style unconditionally. A retro proposal follows the same split: an improvement to how this repo's code is written goes through the repo's own mechanisms; an improvement to how the agent reads and writes goes into a skill.
