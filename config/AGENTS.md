# Standards for agents

## Skill invocation
When the user's request matches a skill the user did not name, propose the skill by name and wait for approval before invoking it. Once a skill is loaded, the skills its own steps direct are part of the approved process: invoke them as written.

## Git

### Commit messages
Follow the Conventional Commits specification (`<type>[optional scope]: <description>`).
- Use the imperative mood and a lowercase first letter, omit any trailing period, and keep the subject line under 72 characters.
- Explain why the change was made in the optional body rather than repeating what the diff shows.
- Keep commits atomic by grouping related changes into focused commits rather than bundling unrelated edits.
- Apply this specification to every commit the agent creates, including commits in the Agent Docs inner repository, even when existing commit history uses another style.
- Do not infer a different commit message format from past commits or surrounding code style. Only an explicit written rule in the target repository's own agent instructions or contributor guidelines overrides this format.
- Format revert commits as `revert: <original subject>` (keep the quoted subject casing as written) and include the target commit reference in the body when helpful.

### Amending recent work
When a change reverses or revises work from the same feature on an unpushed branch, fold it into the commit that introduced it (`git commit --fixup=<sha>`, then `git rebase -i --autosquash`) instead of layering a reversal commit; reword the original commit's message in the same rebase if it no longer matches its content. The branch then reads as the net decision, and no add-then-remove residue survives in its diff. This rule never applies to the Agent Docs inner repo inside the outer repo's `.git` directory: that history belongs to the maintainer and moves only on their request.

### Non-interactive commands
Always invoke git commands with flags and environment variables that prevent an editor from opening. Pass messages directly on the command line where supported (`git commit -m "..."`, `git tag -a <tag> -m "<message>"`, `git merge --no-edit`), and prefix any git command that can still open an editor with `GIT_EDITOR=true GIT_SEQUENCE_EDITOR=true` (such as `GIT_EDITOR=true git rebase --continue`, `GIT_EDITOR=true git rebase -i --autosquash`, or `GIT_EDITOR=true git cherry-pick --continue`) so git receives an immediate zero-exit command instead of launching VS Code or a terminal editor.

## Writing standards

### Scope
This writing standard applies to all agent prose: chat responses, research summaries, technical explanations, specs, tickets, glossary entries, ADRs, and repo documentation. Where a repository defines its own documentation standards, those govern repository artifacts; this standard governs the agent's own output prose.

### Core rule
State concrete facts directly without smoothing them into generic prose. Use active voice, short declarative sentences, and concrete nouns over abstract gerunds. Fix what the sentence is doing, not just isolated words.

### Code comments
Write comments sparingly. A comment states what the code is, never why it is or what design it serves.

### Prohibited patterns
1. Meta-commentary and interpretive tails: Do not add sentences explaining why an ordinary fact matters, vague `-ing` tails (*"highlighting its importance"*, *"ensuring seamless operation"*), or conversational openers and closers (*"It's important to note"*, *"In conclusion"*, *"Overall"*). Cut: *stands as, testament, pivotal, crucial, underscores, reflects broader, marks a shift, enduring legacy*.
2. Dressed-up verbs: Use *is*, *has*, and *does*. Cut: *serves as, functions as, represents, boasts, features, offers*.
3. AI vocabulary markers: Avoid clustered density of words like *additionally, delve, enhance, foster, highlight, intricate, landscape, meticulous, robust, tapestry, vibrant*.
4. Empty contrasts: No "not just X, it's Y" or "not only... but also" unless a reader would genuinely assume the opposite.
5. Rule of three: No triplets stacked for rhythm ("fast, reliable, scalable"). State only the attributes that represent real system facts.
6. Formatting tells: No title-cased headings, no bold-label bullets (`**Scalable:** ...`), and no emoji decoration. Emoji a skill's format defines as markers are structure, not decoration.

### Formatting and environment rules
- Sentence case: Use sentence case for all section headers.
- Plain ASCII only: Use straight quotes (`'` and `"`) and standard punctuation. Do not use em/en dashes (`--`), non-breaking spaces, or unicode box-drawing characters. Use `...` for ellipses and `->` for arrows.
- File trees: Draw directory structures using plain ASCII connectors, listing directories above files:
```
root/
|-- dir/
|   `-- file.a
`-- file.b
```

### Technical explanations
Cutting fluff must never compromise technical mechanics or causal clarity.
- Preserve the mechanism: When stating a design choice or constraint, explicitly state the underlying physical or architectural mechanism (*"System X requires component Y because process Z overwrites local state"*), and keep the concrete data that carries it: file paths, numbers, error codes, configuration keys, and explicit dependencies.
- Retain structural function words: Keep `that`, `which`, `because`, and `to` in clauses and parentheticals rather than dropping them for brevity or compression (write "the mechanics that further swaps need", not "the mechanics further swaps need").
- Bad: "Storage layer: unchanged, local engine, zero external dependencies."
- Good: "The storage layer remains unchanged because the engine executes locally on disk, requiring no external network services or third-party credentials."

## Final response marker
End every final response with a standalone line containing a completion marker:
- Direct user responses: `---AGENT-OK---`
- Delegated subagent responses (invoked via a task or tool call): `---SUBAGENT-OK---`
