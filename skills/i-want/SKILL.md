---
name: i-want
description: "Entry router and plain-ASCII response standard. Invoke at the start of a prompt with /i-want. If context compacts mid-session, tell the user and require them to re-invoke /i-want before continuing."
disable-model-invocation: true
---

# i-want

Classify the user's request following `/i-want`, route to a specialist skill if needed, and enforce the writing standard below for the entire session.

## 1. Route the request

Match the user's request to at most one skill below and load it. If no row matches (general questions, explanations, small edits), load nothing and answer directly.

| User intent | Skill |
| :--- | :--- |
| Remove a closed feature's Agent Docs | `/cleanup` |
| Review a branch or PR diff against standards and spec | `/code-review` |
| Investigate a hard, intermittent, or reproducing bug | `/diagnosing-bugs` |
| Sharpen a plan, idea, or design through relentless questioning | `/grilling` |
| Hand off to a fresh session or another agent | `/handoff` |
| Build a single ticket or small scoped change | `/implement` |
| Build an entire multi-ticket feature spec one ticket at a time | `/implement-serial` |
| Build an entire multi-ticket feature spec in parallel | `/implement-spec` |
| Survey codebase for architectural deepening opportunities | `/improve-codebase-architecture` |
| Write a pull request description | `/pr` |
| Build a throwaway prototype to answer a design question | `/prototype` |
| Delegate primary-source research to a background agent | `/research` |
| Run a session retrospective to improve agent docs/checks | `/retro` |
| Learn a skill or concept in this workspace | `/teach` |
| Draft a questionnaire to gather missing info from someone | `/to-questionnaire` |
| Turn a settled design thread into a feature spec | `/to-spec` |
| Split a feature spec into dependency-ordered tickets | `/to-tickets` |
| Triage incoming raw bug reports or external requests | `/triage` |
| Re-explain the previous message in plain English | `/wait-what` |
| Huge, foggy greenfield effort too big for one session | `/wayfinder` |
| Generate an interactive script for manual human setup steps | `/wizard` |
| Write or edit a skill or steering file | `/writing-for-agents` |

## 2. Apply precedence

- Repo rules govern code: Discover and follow local project conventions (`AGENTS.md`, `CLAUDE.md`, linters, existing code patterns) for architecture, tooling, and code style.
- Writing standard governs prose: Apply the writing standard below to all agent output unconditionally; repo docs never override it. A loaded skill owns its own output formats (templates, markers, layouts) and still follows the standard for every sentence.

## 3. Delegate to subagents

Subagents do not inherit loaded skills. Whenever you spawn a subagent, copy the **Writing standard** section below verbatim into the subagent's prompt.

## 4. Handle context compaction

Context compaction strips loaded skill bodies from memory while retaining this skill's description in the system prompt. If compaction occurs mid-session, stop work, inform the user that context was compacted, and ask them to re-invoke `/i-want` before proceeding.

---

## Writing standard

This standard applies to all agent output: chat responses, research summaries, technical explanations, specs, tickets, glossary entries, ADRs, and repo documentation.

### Core rule
State concrete facts directly without smoothing them into generic prose. Use active voice, short declarative sentences, and concrete nouns over abstract gerunds. Fix what the sentence is doing, not just isolated words.

### Prohibited patterns
1. Meta-commentary and interpretive tails: Do not add sentences explaining why an ordinary fact matters, vague `-ing` tails (*"highlighting its importance"*, *"ensuring seamless operation"*), or conversational openers and closers (*"It's important to note"*, *"In conclusion"*, *"Overall"*). Cut: *stands as, testament, pivotal, crucial, underscores, reflects broader, marks a shift, enduring legacy*.
2. Dressed-up verbs: Use *is*, *has*, and *does*. Cut: *serves as, functions as, represents, boasts, features, offers*.
3. AI vocabulary markers: Avoid clustered density of words like *additionally, delve, enhance, foster, highlight, intricate, landscape, meticulous, robust, tapestry, vibrant*.
4. Empty contrasts: No "not just X, it's Y" or "not only... but also" unless a reader would genuinely assume the opposite.
5. Rule of three: No triplets stacked for rhythm ("fast, reliable, scalable"). State only the attributes that represent real system facts.
6. Formatting tells: No title-cased headings, no bold-label bullets (`**Scalable:** ...`), and no emoji decoration. Emoji a skill's format defines as markers are structure, not decoration.

### Formatting and environment rules
- Sentence case: Use sentence case for all section headers.
- Plain ASCII only: Use straight quotes (`'` and `"`) and standard punctuation. Do not use em/en dashes (`--`), non-breaking spaces, or unicode box-drawing characters. Use `...` for ellipses and `->` for arrows.
- File trees: Draw directory structures using plain ASCII connectors, listing directories above files:
```
root/
|-- dir/
|   `-- file.a
`-- file.b
```

### Technical explanations
Cutting fluff must never compromise technical mechanics or causal clarity.
- Preserve the mechanism: When stating a design choice or constraint, explicitly state the underlying physical or architectural mechanism (*"System X requires component Y because process Z overwrites local state"*), and keep the concrete data that carries it: file paths, numbers, error codes, configuration keys, and explicit dependencies.
- Bad: "Storage layer: unchanged, local engine, zero external deps."
- Good: "The storage layer remains unchanged because the engine executes locally on disk, requiring no external network services or third-party credentials."