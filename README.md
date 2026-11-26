# chrisdigity/skills

Engineering skills for AI coding agents. The skills run zero-config: no setup step, no configuration files written into your repo - per-repo work state lives in Agent Docs, a hidden worktree checkout inside `.git` that every linked worktree shares.

Derived from [mattpocock/skills](https://github.com/mattpocock/skills); last reviewed upstream at [6f7f783](https://github.com/mattpocock/skills/commit/6f7f7831a625f040a8e06a0e7954826b87ce775a) (2026-11-25).

## How it works

Start every prompt with `/i-want` and the request in plain English. It applies the writing standard for the whole session, routes to the one skill that matches, and answers directly when no specialist is needed. The canvas below is the whole flow, idea to committed work.

```mermaid
flowchart TD
    subgraph WORKFLOW["Engineering Skills Workflow"]
        START(["/i-want + request in plain English"])
        START --> ROUTE{"i-want routes"}

        ROUTE -->|"Small request"| ANSWER(["Answered directly"])
        ROUTE -->|"Shaping work"| GRILLING
        ROUTE -->|"Raw issue"| TRIAGE
        ROUTE -->|"Open question"| RESEARCH
        ROUTE -->|"Huge, foggy effort"| WAYFINDER

        TRIAGE["triage<br/>(reads your existing issue tracker)"] --> POLISH{"Needs fleshing out?"}
        POLISH -->|"Yes"| GRILLING
        POLISH -->|"No"| IMPL

        GRILLING["grilling"] -->|"glossary + ADRs"| AGENTDOCS
        GRILLING --> SHARED
        SHARED(["Shared understanding"]) --> TOSPEC

        WAYFINDER["/wayfinder"] --> MAP[("Map: dev/effort/map.md<br/>decisions so far + tickets")]
        MAP -->|"Open questions"| RESEARCH
        RESEARCH["research"] -->|"findings"| AGENTDOCS
        RESEARCH -.->|"feeds decisions"| MAP
        RESEARCH -->|"raises questions"| GRILLING
        MAP -.->|"decisions"| TOSPEC
        MAP -.->|"task tickets"| IMPL

        TOSPEC["/to-spec"] --> SPEC
        SPEC[("Agent Docs: .git/agent-docs<br/>dev/feature/spec.md")]
        SPEC -->|"Single ticket scope"| IMPL
        SPEC --> TOTICKETS

        TOTICKETS["/to-tickets"] --> TICKETS[("dev/feature/tickets/")]
        TICKETS --> IMPL
        TICKETS --> IMPLSPEC

        IMPL["/implement"] --> TDD
        IMPLSPEC["/implement-spec<br/>(subagents)"] --> IMPLSUBS["implement + tdd<br/>(per ticket)"]
        IMPLSUBS --> INTEG[("Integration branch<br/>merges resolved tickets")]
        INTEG --> CR

        TDD["tdd<br/>(agreed seams)"] --> CR
        CR["code-review<br/>(Standards axis + Spec axis)"] --> COMMIT(["Commit to current branch"])
        CR -.-> FIX(["Fix findings"])
        FIX -.-> CR

        COMMIT -.-> CLEANUP["/cleanup"]
        CLEANUP --> REMOVED[("Feature state removed from Agent Docs;<br/>glossary and ADRs persist")]

        AGENTDOCS[("Agent Docs: .git/agent-docs<br/>worktree of branch agent-docs<br/>shared by all linked worktrees")]
    end

    classDef user fill:#dbeafe,stroke:#1d4ed8,color:#1e3a8a
    classDef auto fill:#fef9c3,stroke:#a16207,color:#713f12
    classDef artifact fill:#dcfce7,stroke:#15803d,color:#14532d
    classDef decision fill:#f3e8ff,stroke:#7e22ce,color:#581c87
    classDef situation fill:#f1f5f9,stroke:#64748b,color:#0f172a

    class START,IMPL,IMPLSPEC,TOSPEC,TOTICKETS,CLEANUP,WAYFINDER user
    class GRILLING,RESEARCH,TRIAGE,TDD,CR,FIX,IMPLSUBS auto
    class SPEC,TICKETS,MAP,INTEG,AGENTDOCS,REMOVED,COMMIT,ANSWER artifact
    class ROUTE,POLISH decision
    class SHARED situation
```

The mechanics the diagram leans on:

- Agent Docs hold all work state: feature specs at `dev/<feature>/spec.md`, tickets at `dev/<feature>/tickets/NN-slug.md`, research findings, and the glossary and ADRs while they live uncommitted. Nothing work-related lands in the repo tree, and Agent Docs survives `git clean` because it lives inside `.git`.
- Specs and tickets carry status lines (`ready-for-agent`, `claimed`, `resolved`) instead of configured labels; blocked work declares its blocking edges.
- Skills discover repo standards at runtime (steering file, lint configs, contributing docs) and follow them for code and docs; the writing standard governs agent prose unconditionally on top.
- Glossary and ADRs start in Agent Docs; when a repo wants them committed, they are promoted into `docs/` and the promoted copy becomes authoritative. This repository runs promoted.

## Skills

26 skills. The routing table in `skills/i-want/SKILL.md` is the index; each skill's SKILL.md describes when to use it.

- Engineering: agent-docs, cleanup, code-review, codebase-design, diagnosing-bugs, domain-modeling, implement, implement-spec, improve-codebase-architecture, i-want, pr, prototype, research, retro, tdd, to-spec, to-tickets, triage, wayfinder, wizard
- Productivity: grilling, handoff, teach, to-questionnaire, wait-what, writing-for-agents

## Differences from upstream

- No setup ritual: no setup skill, no managed blocks, no docs conventions to populate before the first useful command.
- One entry point routes: upstream skills are each invoked directly; here `/i-want` classifies the request and loads the single best match.
- Work state lives inside `.git` on branch `agent-docs`, invisible to `git status` and `git clean`, rather than tracked files in the repo.
- Issues stay in your existing tracker (GitHub Issues or anything else you designate); the skills read them and never create an issue store.
- Upstream updates flow one way, never back; a fresh upstream review is an ordinary research request, recorded by updating the marker line's commit.

## Install

The skills CLI requires Node.js 22.20 or later. From any project:

```bash
npx skills@latest add chrisdigity/skills
```

## License

This repository is MIT licensed; see [LICENSE.md](LICENSE.md). The copyright line credits Matt Pocock, whose skill set this repository adapts.
