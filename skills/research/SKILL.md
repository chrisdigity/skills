---
name: research
description: Investigate a question against high-trust primary sources and capture the findings as a Markdown file. Use when a topic needs researching, or docs and API facts gathered.
---

If you are the user's main session, spin up a **background agent** for the legwork, so you keep working while it reads. If you are already a dispatched subagent, do the research in this context.

Its job:

1. Investigate the question against **primary sources** (official docs, source code, specs, first-party APIs), not a secondary write-up of them. Follow every claim back to the source that owns it.
2. Write the findings to a single Markdown file, citing each claim's source, and date it. The caller names the file; default to `<topic>.md`.
3. Call the Skill tool with "agent-docs" for Agent Docs' location, layout, mechanics, status vocabulary, domain language, and degradation. Save the file in the work item's `research/` subdirectory, written in the work item's directory as the agent-docs skill defines. If no work item is active, the degradation applies. Say where you saved it: the findings are point-in-time, so a reader knows to re-verify them before relying on them.
4. Anything a durable document (the glossary, an ADR) needs from the findings is distilled into that document; durable documents never reference research by path.
