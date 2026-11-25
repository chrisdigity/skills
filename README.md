# chrisdigity/skills

Engineering skills for AI coding agents, adapted from [mattpocock/skills](https://github.com/mattpocock/skills). The skills run zero-config: no setup step, no configuration files written into your repo - per-repo work state lives in the work tracker, a hidden store inside `.git` that every linked worktree shares. This repository demonstrates the design it ships: its glossary and ADRs are promoted into the committed `docs/` directory, which is the authoritative location.

Derived from [mattpocock/skills](https://github.com/mattpocock/skills); last reviewed upstream: 2026-11-26.

## Install

The skills CLI requires Node.js 22.20 or later. From any project:

```bash
npx skills@latest add chrisdigity/skills
```

## Skills

27 skills: an entry skill that routes, specialists that do the work, and a store reference. Start a prompt with `/i-want` and the request in plain English; it applies the writing standard for the session and loads the one skill that matches the request.

- Engineering: ask-skills, cleanup, code-review, codebase-design, diagnosing-bugs, domain-modeling, implement, implement-spec, improve-codebase-architecture, i-want, pr, prototype, research, retro, tdd, to-spec, to-tickets, triage, wayfinder, wizard, work-tracker
- Productivity: grilling, handoff, teach, to-questionnaire, wait-what, writing-for-agents

Three fork-authored skills ship with the set: `i-want` is the entry skill, `work-tracker` is the work tracker store's single definition (the mechanics every store-using skill invokes instead of carrying its own), and `cleanup` removes closed features' state from the store on the maintainer's explicit request. `ask-skills` is the manual step-through variant, kept until `i-want` proves itself.

Each skill folder holds its SKILL.md plus its reference files, scripts, and agent metadata. Skill descriptions live in each SKILL.md.

### Simplified visual guide

The whole flow on one canvas, from idea to committed work.

```mermaid
flowchart TD
    subgraph WORKFLOW["Engineering Skills Workflow"]
        START(["/i-want + request in plain English"])
        START --> ROUTE{"i-want routes"}

        ROUTE -->|"Small request"| ANSWER(["Answered directly"])
        ROUTE -->|"Shaping work"| GRILLING
        ROUTE -->|"Raw issue"| TRIAGE

        ISSUES(["External issue tracker<br/>(designated in the prompt)"]) --> TRIAGE

        TRIAGE["triage"] --> POLISH{"Needs fleshing out?"}
        POLISH -->|"Yes"| TOSPEC
        POLISH -->|"No"| IMPL

        GRILLING["grilling<br/>(with domain-modeling<br/>when a store exists)"]
        GRILLING --> SHARED

        DM["domain-modeling"] --> DOCS[("Glossary + ADRs<br/>(promoted to committed docs/<br/>in this repository)")]

        SHARED(["Shared understanding"]) --> TOSPEC
        RESEARCH["research"] -.-> STORE

        TOSPEC["/to-spec"] --> SPEC
        SPEC[("Work tracker: .git/agent-docs<br/>dev/<feature>/spec.md")]
        SPEC -->|"Single ticket scope"| IMPL
        SPEC --> TOTICKETS

        TOTICKETS["/to-tickets"] --> TICKETS[("dev/<feature>/tickets/NN-slug.md")]
        TICKETS --> IMPL
        TICKETS --> IMPLSPEC

        IMPL["/implement"] --> TDD
        IMPLSPEC["/implement-spec<br/>(subagents)"] --> IMPLSUBS["implement + tdd<br/>(per ticket)"]
        IMPLSUBS -.-> INTEG[("Integration branch<br/>merges resolved tickets")]
        INTEG -.-> IMPLSUBS

        TDD["tdd<br/>(agreed seams)"] --> CR
        CR["code-review<br/>(Standards axis + Spec axis)"] --> COMMIT(["Commit to current branch"])
        CR -.-> FIX(["Fix findings"])
        FIX -.-> CR

        COMMIT -.-> CLEANUP["cleanup<br/>(explicit request only)"]
        CLEANUP --> REMOVED[("Feature state removed from the store;<br/>glossary and ADRs persist")]

        STORE[("Store: .git/agent-docs<br/>worktree of branch agent-docs<br/>shared by all linked worktrees")]
    end

    classDef user fill:#dbeafe,stroke:#1d4ed8,color:#1e3a8a
    classDef auto fill:#fef9c3,stroke:#a16207,color:#713f12
    classDef artifact fill:#dcfce7,stroke:#15803d,color:#14532d
    classDef decision fill:#f3e8ff,stroke:#7e22ce,color:#581c87
    classDef situation fill:#f1f5f9,stroke:#64748b,color:#0f172a

    class START,IMPL,IMPLSPEC,TOSPEC,TOTICKETS user
    class GRILLING,DM,RESEARCH,TRIAGE,TDD,CR,FIX,IMPLSUBS,CLEANUP auto
    class SPEC,TICKETS,DOCS,INTEG,STORE,REMOVED,COMMIT,ANSWER artifact
    class ROUTE,POLISH decision
    class ISSUES,SHARED situation
```

## Upstream

Derivation from upstream is one-directional: updates flow from Matt's repository into this one, never back. The marker line at the top records when upstream was last reviewed; a fresh review is an ordinary research request, not an import process.

## License

This repository is MIT licensed; see [LICENSE.md](LICENSE.md). The copyright line credits Matt Pocock, whose skill set this repository adapts.
