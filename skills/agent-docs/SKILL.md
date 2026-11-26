---
name: agent-docs
description: Agent Docs' definition - location, resolution, creation, layout, degradation, transfer. A skill about to read or write tracked work state (feature specs, tickets, research, the glossary, ADRs) invokes this for Agent Docs' mechanics instead of carrying its own.
---

# Agent Docs

Agent Docs is where planned work lives: feature specs, tickets, and research, held until cleanup or rejection. Raw intake lives in the issue tracker the prompt designates; Agent Docs holds planned work only. This skill is its single definition, so skills that touch tracked work state invoke it rather than carrying prose of their own.

## Location and resolution

Agent Docs is a git worktree checkout of branch agent-docs, at agent-docs/ inside the main gitdir. Resolve the main gitdir and append the directory name:

```text
agent_docs="$(git rev-parse --git-common-dir)/agent-docs"
```

The printed path is relative to the current directory: from a subdirectory it reads `../.git`, so a path anchored from elsewhere in the repo does not resolve. Run the command from the repo root, or use the printed path unanchored from the current directory. From repo root, a subdirectory, or a linked worktree, the same command resolves the same directory, and all of them share one Agent Docs. The directory's presence is Agent Docs' existence, whether or not branch agent-docs has its first commit yet.

## Creation

Create Agent Docs on demand, when tracked state is first needed and the directory is absent:

```text
git worktree add --orphan -b agent-docs "$agent_docs"
```

`git worktree list` now shows the registration. --orphan starts branch agent-docs with no parent commit, so the branch holds only Agent Docs contents and never a copy of the repository. Commit from inside the Agent Docs directory (`git -C "$agent_docs" add -A`, then `git -C "$agent_docs" commit`): from the repo's working tree the index belongs to the repo, and add -A would stage the repo's files. The agent manages these commits autonomously.

Agent Docs stays outside the repository's git state because it lives inside .git, which git never tracks: git status shows nothing, git clean leaves it in place, and git add cannot leak it into the owner's branch.

## Layout

```text
agent-docs/
|-- adr/                      decision records
|-- glossary.md               the repo's domain language, until promoted
`-- dev/
    |-- <topic>.md            research attached to no feature yet
    `-- <feature>/
        |-- spec.md           the feature spec
        |-- research/         research the feature consumes
        `-- tickets/
            `-- NN-slug.md    one ticket per file, NN in dependency order
```

A rejected request is a feature spec labeled out-of-scope, kept for dedup; cleanup never removes one. There is no tmp/ directory: the quarantine existed to keep disposable files out of a committed docs tree, and the agent-docs branch stays out of the repo's history.

When the agent promotes the glossary or ADRs into the repo's committed docs/, the promoted location becomes authoritative and Agent Docs' copy yields to it.

## Degradation

- Git present, directory not a repo: run git init first, then create Agent Docs as above.
- Git absent, .git not writable, or worktree creation fails: there is no Agent Docs. Skills degrade to their no-state behavior - everything stays in-session - and say so to the user.

## When a git operation in Agent Docs fails

A failed commit usually sits on the maintainer's machine - a signing key or credential the repository cannot see - so diagnosing inside the repository cannot fix it. When a commit or push fails with an error about signing, passphrases, credentials, or hooks:

- Do not disable the requirement (`--no-gpg-sign`, `--no-verify`), do not edit signing or pinentry configuration, and do not restart gpg or credential agents: a restart flushes whatever the maintainer has cached.
- Classify the failure from the error text before reporting anything. A locked key shows a passphrase or PIN request, `bad passphrase`, or a hang. A credential failure (pushes) shows `Authentication failed`, `could not read Username`, or HTTP 401 from the remote. Everything else is unclassified, whatever the suspicion the error text raises.
- Report the command, the exact error text, and, for a classified failure, the class with its evidence before diagnosing further. Ask permission before investigating the cause, and offer no remedy the evidence does not support.
- With permission: for a locked key, the maintainer runs `echo | gpg --clear-sign` in their own terminal, which prompts for the key's passphrase or PIN and caches it; for a credential failure, the maintainer re-authenticates in their own terminal or browser. Retry the operation unchanged once they confirm.

## Transfer

Branch agent-docs moves between machines by explicit push and pull, user-initiated, of that branch only. Nothing pushes automatically, ever, and that covers the repository's own branches too: the skills commit, while a push, force push, or shared-history rewrite happens only on an explicit maintainer request.
