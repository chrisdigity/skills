---
name: research
description: Investigate a question against high-trust primary sources and capture the findings as a Markdown file. Use when the user wants a topic researched, docs or API facts gathered, or reading legwork delegated to a background agent.
---

Spin up a **background agent** to do the research, so you keep working while it reads. Start it with a fresh context window.

Its job:

1. Investigate the question against **primary sources** (official docs, source code, specs, first-party APIs), not a secondary write-up of them. Follow every claim back to the source that owns it.
2. Write the findings to a single Markdown file, citing each claim's source, and date it.
3. Call the Skill tool with "agent-docs" for Agent Docs' location, layout, and mechanics. Save the file in the work item's `research/` subdirectory as `<topic>.md`, written on the work item's branch as the agent-docs skill defines. If no work item is active, follow Agent Docs' degradation: the findings stay in-session, stated to the user. Say where you saved it: the findings are point-in-time, so a reader knows to re-verify them before relying on them.
4. Anything a durable document (the glossary, an ADR) needs from the findings is distilled into that document; durable documents never reference research by path.
