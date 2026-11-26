---
name: research
description: Investigate a question against high-trust primary sources and capture the findings as a Markdown file. Use when the user wants a topic researched, docs or API facts gathered, or reading legwork delegated to a background agent.
---

Spin up a **background agent** to do the research, so you keep working while it reads. Start it with a fresh context window.

Its job:

1. Investigate the question against **primary sources** (official docs, source code, specs, first-party APIs), not a secondary write-up of them. Follow every claim back to the source that owns it.
2. Write the findings to a single Markdown file, citing each claim's source, and date it.
3. Call the Skill tool with "agent-docs" for Agent Docs' location and layout, and save the file in Agent Docs, where its consumer lives: research a feature or effort already in Agent Docs consumes goes into that directory's `research/` subdirectory as `<topic>.md`; research tied to nothing yet goes at `dev/<topic>.md`, attached to no feature. Nothing is written into the repo's tree. Say where you saved it: the findings are point-in-time, so a reader knows to re-verify them before relying on them.
4. Anything a durable document (the glossary, an ADR) needs from the findings is distilled into that document; durable documents never reference research by path. Research left at `dev/<topic>.md` waits in Agent Docs: when a feature consumes it, to-spec moves it into `dev/<feature>/research/<topic>.md` at publish time, and cleanup removes it with the feature's state. Findings nothing ever consumes stay in Agent Docs until the maintainer asks for their removal.
