# The work tracker lives inside .git as a worktree checkout of branch agent-docs

Per-repo work state (feature specs, tickets, research) previously lived in committed docs/tasks/ or, on unconfigured repos, in a fallback root under the OS temp directory (ADR 0010). Both failed in opposite directions: committed state floods repositories the agent does not own, and temp state is destroyed by routine OS cleanup. The decision: the work tracker is a git worktree checkout of a dedicated orphan branch, agent-docs, mounted at agent-docs/ inside the main gitdir (.git/agent-docs) and resolved with `git rev-parse --git-common-dir`, so every linked worktree of a repo resolves the same store.

The location carries the mechanism. Git never tracks anything inside .git, so the store is invisible to git status, untouched by git clean, and cannot leak into the owner's branch through git add, while surviving every routine repo operation. The branch is created with `git worktree add --orphan -b agent-docs`, so it holds only store contents and never a copy of the repository. Store commits run from inside the store directory with `git -C`, because from the repo's working tree the index belongs to the repo. Transfer between machines is an explicit, user-initiated push or pull of branch agent-docs; nothing pushes automatically, ever.

Supersedes ADR 0010 (unconfigured repos use a fallback root in the OS temp directory), which keeps its original wording as a dated record.

## Consequences

- Where git is absent, .git is not writable, or worktree creation fails, there is no store: skills degrade to in-session behavior and say so to the user. Where the directory is not a repo, skills run git init first.
- The store layout is adr/, glossary.md, and dev/ (feature directories with spec.md, research/, and tickets/NN-slug.md; topic research at dev/<topic>.md; rejected requests as out-of-scope specs). There is no tmp/ directory: the disposable-docs quarantine existed to keep working files out of a committed docs tree, and the store branch never enters the repo's history.
- Two checkouts of the same repo share one store, which is what linked-worktree builds coordinate through.
- A repo whose glossary and ADRs are already promoted into committed docs/ keeps the promoted location authoritative; the store carries only working state.

Amended 2026-11-26: the artifact this record calls the work tracker is now named Agent Docs, and the skill defining it is renamed agent-docs; the terms work tracker and store are retired for it. Term change only: the decision stands as written.
