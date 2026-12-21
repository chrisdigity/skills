---
name: agent-docs
description: Agent Docs' definition - location, resolution, creation, layout, work item state, closing, degradation, transfer. A skill about to read or write tracked work state (feature specs, tickets, research, the glossary, ADRs, design docs) invokes this for Agent Docs' mechanics instead of carrying its own.
---

# Agent Docs

Agent Docs is where planned work and provisional domain knowledge live: feature specs, tickets, glossary edits, ADRs, and design docs, held in one directory per work item until the work is accepted or abandoned. Research findings are durable from birth in the top-level `research/` directory. Raw intake lives in the issue tracker the prompt designates; Agent Docs holds planned work only. This skill is its single definition of location and mechanics, so skills that touch tracked work state invoke it rather than carrying prose of their own.

## Location and resolution

Agent Docs is a git worktree of the outer repository, checked out at `.agent-docs` in the outer repository's main worktree; its history lives on the single ref `refs/agent-docs/main`, never under `refs/heads/`. Resolve the main worktree and append `.agent-docs` to it, whether you start from the repo root, a subdirectory, or a linked worktree of the outer repository:

```sh
outer="$(git worktree list --porcelain | sed -n 's/^worktree //p' | head -n1)"
agent_docs="$outer/.agent-docs"
```

Every location resolves that one checkout; the ref never appears in the outer branch list. The docs worktree has its own index and HEAD, so outer and docs work never stage into each other.

## Creation

Create Agent Docs on demand, when tracked state is first needed and the directory is absent. Seed `refs/agent-docs/main` with an empty root commit, add the worktree detached, re-point its HEAD at the ref, and write the `.agent-docs/` entry into the outer repo's `.git/info/exclude`:

```sh
tree="$(git -C "$outer" mktree </dev/null)"
root="$(git -C "$outer" commit-tree "$tree" -m "Initialize Agent Docs")"
git -C "$outer" update-ref refs/agent-docs/main "$root"
git -C "$outer" worktree add --detach .agent-docs refs/agent-docs/main
git -C "$agent_docs" symbolic-ref HEAD refs/agent-docs/main
printf '.agent-docs/\n' >> "$(git -C "$outer" rev-parse --path-format=absolute --git-common-dir)/info/exclude"
```

Every command that reads or writes the docs worktree passes `-C "$agent_docs"`. From the outer repo's working tree the index and HEAD belong to the outer repo, so never run docs commands there. The exclude entry keeps the directory out of the outer `git status`, and docs commits inherit the outer repo's config and hooks, including signing.

## Session-start hygiene

At session start, assert three kinds of state and repair each in place, reporting one visible line naming what had drifted and continuing. Repair a missing exclude entry by appending it as in creation; repair an absent checkout or stale worktree registration by pruning the stale registration first (`git worktree prune`), then re-adding per the creation flow without the seed; repair a HEAD symref that does not point at `refs/agent-docs/main` by re-pointing it at the ref. Hygiene never creates, deletes, or checks out an outer branch, so a stray ref under `refs/heads/` from whatever caused the drift stays in place as visible residue for the maintainer to remove.

## Work items

Each work item is a directory at `dev/<effort>/`, named from a unique plain effort slug chosen at session start. A plain slug has no slash and is unique among `dev/`'s entries. The docs refspace, the custom ref namespace `refs/agent-docs/` in the outer repository's object database, carries a single ref, `refs/agent-docs/main`. Work items never get branches, and the docs worktree never leaves it. The ref is append-only: sessions add commits, and nothing rebases, resets, or force-updates it; a history rewrite happens only on the maintainer's explicit request.

At session start, ensure the work item's directory exists:

```sh
mkdir -p "$agent_docs/dev/$slug"
```

Write docs in the checkout and commit them on the single ref with targeted staging, so a session on another effort sharing the checkout never stages this session's half-written files:

```sh
git -C "$agent_docs" add "dev/$slug"
git -C "$agent_docs" commit -m "..."
```

Durable research is the one durable location sessions write during work, so stage the specific file: `git -C "$agent_docs" add "research/$file"`.

Docs placement never derives from outer HEAD, so a detached outer HEAD needs no special case. The outer branch may take the same slug when implementation starts; that name similarity is the maintainer's convention, not a mechanism the agent maintains.

The durable record is the single ref's top level: `glossary.md`, `adr/`, `design/`, and `research/`. A work item's spec, tickets, and provisional `glossary.md`, `adr/`, and `design/` live in its directory until the work closes. The effort's glossary terms and ADRs are provisional: they reach the durable record only by promotion, on the maintainer's explicit request. Research is durable from birth: findings go straight into `research/`, never under `dev/`, because their validity does not depend on any work item's outcome.

## No outer citations

No consuming repository's tracked file cites an Agent Docs path. A tracked reference to a path inside Agent Docs rots as soon as the work item closes, and it ties the outer repo's history to state the docs refspace owns. Name a subject or an ADR by its title in prose instead.

## Layout

`refs/agent-docs/main` holds the durable record at its top level, and each work item adds its own directory under `dev/`:

```text
.agent-docs/
|-- adr/                      durable decision records
|-- design/                   durable design docs: current behavior, one subject per file
|   `-- <domain>/
|       `-- <subject>.md
|-- dev/                      work items, one directory each
|   `-- <effort>/
|       |-- adr/              the effort's provisional ADRs
|       |-- decisions/        the effort's wayfinder decision tickets
|       |   `-- NN-slug.md    one ticket per file, NN in dependency order
|       |-- design/           the effort's design drafts
|       |   |-- retired.md    durable subjects this effort retires, one per bullet
|       |   `-- <domain>/
|       |       `-- <subject>.md
|       |-- tickets/          the effort's work tickets, derived from spec.md
|       |   `-- NN-slug.md    one ticket per file, NN in dependency order
|       |-- glossary.md       the effort's provisional terms
|       `-- spec.md           the feature spec
|-- research/                 durable research findings, dated at capture
`-- glossary.md               the repo's durable domain language
```

## Design docs

A design doc is the current truth about one subject: behavior and rules expected to change. It lives at `design/<domain>/<subject>.md`. Domains are project-chosen categories, each a directory under `design/`, created lazily; the directory listing is the only index, and a subject belongs to exactly one domain. The domain-modeling skill owns the content rules.

An effort drafts design docs at `dev/<effort>/design/<domain>/<subject>.md`. A new subject is created directly as a draft. An effort that changes an existing subject copies the durable file into its effort directory first and rewrites that copy, so the disposition of unchanged and changed content follows from one file. An effort never writes durable `design/` before accept.

An effort that retires a durable subject removes its draft if one exists and lists the subject in `dev/<effort>/design/retired.md`, one `<domain>/<subject>.md` path per markdown bullet:

```md
# Retired design subjects

- <domain>/<subject>.md
```

The retired list is provisional and lives at the effort's design root beside the domain directories. A retired subject that was never durable is simply dropped with the effort, without a retired-list entry. Accept deletes each durable subject the list names; abandon discards the list without touching the durable record.

Durable design is accept-gated: it changes only when a work item is accepted after the outer merge. There is no behavior-gated promotion and no branch detection, so a branch that never merges never becomes truth. When two open efforts touch the same subject, the maintainer reconciles them before accept.

## Work item state

A spec or ticket's Status line names its state, and the states form a closed set:

- `ready-for-agent`: published work no one has claimed.
- `claimed`: an agent is working it. Set it before the work starts, so a concurrent session does not take the same item.
- `resolved`: the work is done and committed.

Set a Status line by writing the file in the docs worktree and committing it on the single ref with targeted staging, as above. One writer at a time: when implementer subagents run concurrently, the orchestrator, not the implementers, writes the statuses, because the single checkout has one index.

## Domain language

The durable record's glossary, ADRs, and design docs are the project's domain language. Read them through this skill; use the glossary's vocabulary in what you produce, and respect the ADRs and design docs in the area you touch.

## Closing a work item

A work item closes in one of two ways, both on the maintainer's explicit request. No implement flow closes a work item on its own.

Abandon discards the work item whole, including its provisional `adr/`, `glossary.md`, and `design/` drafts. First grep the remaining tree for the effort's path and report every citing file: the no-citation rule makes dangling references a discipline violation, and the grep is the assertion that catches one. The maintainer promotes a cited record first or accepts the break knowingly. Then:

```sh
git -C "$agent_docs" rm -r -q "dev/$slug"
git -C "$agent_docs" commit -m "Abandon $slug"
```

Accept promotes the effort's provisional knowledge to the durable record, then discards the directory. Copy its `adr/` files up, merge its `glossary.md` terms, and replace or create each durable design subject from its draft wholesale. Delete each durable subject listed in the effort's retired list. Check the promoted records against the durable record for conflicts the maintainer resolves first, including a design subject another open effort also drafts. Then promote and close as two commits:

```sh
cp "$agent_docs/dev/$slug/adr/"*.md "$agent_docs/adr/"
mkdir -p "$agent_docs/design/<domain>"
cp "$agent_docs/dev/$slug/design/<domain>/<subject>.md" "$agent_docs/design/<domain>/"   # per drafted subject
git -C "$agent_docs" add adr design glossary.md
git -C "$agent_docs" rm -q "design/<domain>/<subject>.md"      # per subject listed in dev/$slug/design/retired.md
git -C "$agent_docs" diff --cached --quiet || git -C "$agent_docs" commit -m "Promote durable knowledge from $slug"
git -C "$agent_docs" rm -r -q "dev/$slug"
git -C "$agent_docs" commit -m "Close $slug"
```

The spec, tickets, map, decision tickets, and promoted design drafts are disposable; the ADRs, glossary terms, and design docs carry forward by promotion, and research already lives in the durable record. Surgical promotion is the same act at smaller scale: copy one ADR or one design subject up and commit it, on the maintainer's explicit request. Accept runs only after the maintainer reviews and approves the outer merge.

## Degradation

- Outside a Git repo, no Agent Docs files are written anywhere. Everything stays in-session, and the agent says so to the user. The same applies when Git is absent, .git is not writable, or docs worktree creation fails.
- Git present, directory not a repo: run `git init` in that directory first, then create Agent Docs as above.

## When a Git operation in Agent Docs fails

A failed commit usually sits on the maintainer's machine - a signing key or credential the repository cannot see - so diagnosing inside the repository cannot fix it. When a commit or push fails with an error about signing, passphrases, credentials, or hooks:

- Do not disable the requirement (`--no-gpg-sign`, `--no-verify`), do not edit signing or pinentry configuration, and do not restart gpg or credential agents: a restart flushes whatever the maintainer has cached.
- Classify the failure from the error text before reporting anything. A locked key shows a passphrase or PIN request, `bad passphrase`, or a hang. A credential failure (pushes) shows `Authentication failed`, `could not read Username`, or HTTP 401 from the remote. Everything else is unclassified, whatever the suspicion the error text raises.
- Report the command, the exact error text, and, for a classified failure, the class with its evidence before diagnosing further. Ask permission before investigating the cause, and offer no remedy the evidence does not support.
- With permission: for a locked key, the maintainer runs `echo | gpg --clear-sign` in their own terminal, which prompts for the key's passphrase or PIN and caches it; for a credential failure, the maintainer re-authenticates in their own terminal or browser. Retry the operation unchanged once they confirm.

## Transfer

Nothing pushes automatically, ever. `refs/agent-docs/main` moves between machines only on an explicit maintainer request, pushed or fetched as that refspec by name. The agent commits to the docs worktree on its own.
