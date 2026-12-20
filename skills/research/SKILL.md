---
name: research
description: Investigate a question against high-trust primary sources and capture the findings as a Markdown file. Use when a topic needs researching, or docs and API facts gathered.
---

If you are the user's main session, spin up a **background agent** for the legwork, so you keep working while it reads. If you are already a dispatched subagent, do the research in this context.

Its job:

1. Call the Skill tool with "agent-docs" for Agent Docs' location, layout, mechanics, status vocabulary, domain language, and degradation. Research needs no work item: findings are durable from birth, saved to the durable record's `research/` directory.
2. Check `research/` for prior findings on the topic. If a file covers it, say so and work from it: refresh stale content in place, renaming the file to the new capture date, or extend it with a dated section. Write a new file only when the topic is genuinely new; the inner repo's history keeps any replaced version.
3. Investigate the question against **primary sources** (official docs, source code, specs, first-party APIs), not a secondary write-up of them. Follow every claim back to the source that owns it.
4. Write the findings to a single Markdown file, citing each claim's source. The caller names the file; the default is `YYYY-MM-DD-<topic>.md`, where the date is the capture date: it makes staleness visible at a glance and gives same-topic findings from different days distinct names. Say where you saved it: the findings are point-in-time, so a reader knows to re-verify them before relying on them.
5. Anything a durable document (the glossary, an ADR, a design doc) needs from the findings is distilled into that document; durable documents never reference research by path.
