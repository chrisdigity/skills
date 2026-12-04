---
name: agent-docs
description: Agent Docs' definition - location, resolution, creation, layout, work item state, closing, degradation, transfer. A skill about to read or write tracked work state (feature specs, tickets, research, the glossary, ADRs) invokes this for Agent Docs' mechanics instead of carrying its own.
---

# Agent Docs

Agent Docs is where planned work and provisional domain knowledge live: feature specs, tickets, research, glossary edits, and ADRs, held on one branch per work item until the work is accepted or abandoned. Raw intake lives in the issue tracker the prompt designates; Agent Docs holds planned work only. This skill is its single definition of location and mechanics, so skills that touch tracked work state invoke it rather than carrying prose of their own.

## Location and resolution

Agent Docs is a standalone Git repository inside the outer repository's main gitdir. Resolve the main gitdir and append the directory name, anchoring at the outer repo root:

```sh
outer="$(git rev-parse --show-toplevel)"
agent_docs="$(git -C "$outer" rev-parse --path-format=absolute --git-common-dir)/agent-docs"
```

From the repo root, a subdirectory, or a linked worktree of the outer repo, resolution through the main gitdir returns the same inner repo. The inner repo has its own `.git` directory, so it shares neither branches nor an index with the outer repo.

## Creation

Create Agent Docs on demand, when tracked state is first needed and the directory is absent. Initialize a standalone repo with an inner `main` and give `main` a first commit so work-item branches have a fork point:

```sh
git init -q -b main "$agent_docs"
git -C "$agent_docs" commit -q --allow-empty -m "Initialize Agent Docs"
```

Every command that reads or writes the inner repo passes `-C "$agent_docs"`. From the outer repo's working tree the index and HEAD belong to the outer repo, so never run inner commands there. `git -C "$agent_docs" add -A` stages inner-repo files, not outer-repo files.

The inner repo lives inside `.git`, which Git never tracks: the outer repo's `git status` shows nothing, `git clean` leaves it in place, and `git add` cannot leak it into an outer branch. The inner repo is not a worktree of the outer repo, so its branches never appear in the outer repo's branch list.

## Work items

Each work item gets one inner branch named from a unique plain feature slug chosen at session start. A plain slug has no slash and is unique in the inner repo. Reuse the branch when it exists; otherwise fork it from inner `main`, unless the maintainer names a parent:

```sh
git -C "$agent_docs" rev-parse --verify --quiet "refs/heads/$slug" \
  || git -C "$agent_docs" branch "$slug" "${parent:-main}"
```

The inner repo has one checkout, at `$agent_docs`, always on the current work item's branch. At session start, switch the checkout to the work item's branch:

```sh
git -C "$agent_docs" switch "$slug"
```

Docs placement never derives from outer HEAD, so a detached outer HEAD needs no special case. The outer branch may take the same slug when implementation starts; that name similarity is the maintainer's convention, not a mechanism the agent maintains.

Write docs in the checkout and commit them on the work item's branch with explicit targeting:

```sh
git -C "$agent_docs" add -A
git -C "$agent_docs" commit -m "..."
```

`main` holds only the durable record: `glossary.md` and `adr/`. A work item's spec, tickets, research, and any glossary or ADR edits it makes live on its branch until the work closes. Glossary and ADR edits made during a work item are provisional: they reach `main` only when the work is accepted.

## Layout

`main` holds the durable record, and a work item's branch adds its own `dev/` subtree:

```text
agent-docs/
|-- adr/                      decision records (main)
|-- glossary.md               the repo's domain language (main)
`-- dev/                      a work item's branch
    `-- <feature>/
        |-- spec.md           the feature spec
        |-- research/         research the feature consumes
        `-- tickets/
            `-- NN-slug.md    one ticket per file, NN in dependency order
```

## Work item state

A spec or ticket's Status line names its state, and the states form a closed set:

- `ready-for-agent`: published work no one has claimed.
- `claimed`: an agent is working it. Set it before the work starts, so a concurrent session does not take the same item.
- `resolved`: the work is done and committed.

Set a Status line by writing the file in the inner repo's checkout and committing it on the work item's branch with explicit `-C` targeting, as above. One writer at a time: when implementer subagents run concurrently, the orchestrator, not the implementers, writes the statuses, because the single checkout has one index.

## Domain language

`main`'s glossary and ADRs are the project's domain language. Read them through this skill; use the glossary's vocabulary in what you produce, and respect the ADRs in the area you touch.

## Closing a work item

A work item closes in one of two ways, both on the maintainer's explicit request. No implement flow closes a work item on its own.

Abandon discards the work item's state, including any glossary or ADR edits it made:

```sh
git -C "$agent_docs" switch main
git -C "$agent_docs" branch -D "$slug"
```

Accept promotes the work item's durable knowledge to `main`, then discards the rest. The spec, tickets, and research are disposable; only `glossary.md` and `adr/` carry forward:

```sh
git -C "$agent_docs" switch main
git -C "$agent_docs" checkout "$slug" -- glossary.md adr/
git -C "$agent_docs" diff --cached --quiet || git -C "$agent_docs" commit -m "Promote durable knowledge from $slug"
git -C "$agent_docs" branch -D "$slug"
```

Accept runs only after the maintainer reviews and approves the outer merge. A work item that edited neither file skips the commit. Both recipes delete the branch with `-D`: a closed work item's docs are intentionally discarded, so nothing needs preserving.

## Degradation

- Outside a Git repo, no Agent Docs files are written anywhere. Everything stays in-session, and the agent says so to the user. The same applies when Git is absent, .git is not writable, or inner-repo creation fails.
- Git present, directory not a repo: run `git init` in that directory first, then create Agent Docs as above.

## When a Git operation in Agent Docs fails

A failed commit usually sits on the maintainer's machine - a signing key or credential the repository cannot see - so diagnosing inside the repository cannot fix it. When a commit or push fails with an error about signing, passphrases, credentials, or hooks:

- Do not disable the requirement (`--no-gpg-sign`, `--no-verify`), do not edit signing or pinentry configuration, and do not restart gpg or credential agents: a restart flushes whatever the maintainer has cached.
- Classify the failure from the error text before reporting anything. A locked key shows a passphrase or PIN request, `bad passphrase`, or a hang. A credential failure (pushes) shows `Authentication failed`, `could not read Username`, or HTTP 401 from the remote. Everything else is unclassified, whatever the suspicion the error text raises.
- Report the command, the exact error text, and, for a classified failure, the class with its evidence before diagnosing further. Ask permission before investigating the cause, and offer no remedy the evidence does not support.
- With permission: for a locked key, the maintainer runs `echo | gpg --clear-sign` in their own terminal, which prompts for the key's passphrase or PIN and caches it; for a credential failure, the maintainer re-authenticates in their own terminal or browser. Retry the operation unchanged once they confirm.

## Transfer

Nothing pushes automatically, ever. A push, pull, force push, or history rewrite of the inner repo happens only on an explicit maintainer request. Inner `main` and work-item branches move between machines only by that request. The agent commits to the inner repo on its own; it does not merge inner branches, move refs, or rewrite inner history without the maintainer's request.
