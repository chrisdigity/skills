---
name: wayfinder
description: Plan a huge chunk of work (more than one agent session can hold) as a map of decision tickets in Agent Docs, and resolve them one at a time until the way to the destination is clear.
---

A loose idea has arrived, too big for one agent session, and wrapped in fog: the way from here to the **destination** isn't visible yet. Wayfinding is about finding that way, not charging at the destination. This skill charts the way as a **map** in Agent Docs, then works its **decision tickets** (questions whose resolution is a decision, not slices of a build to execute) one at a time until the route is clear.

The destination varies per effort, and naming it is the first act of charting: it shapes every ticket. It might be a spec to hand off and iterate on, a decision to lock before planning starts, or a change made in place like a data-structure migration. The map is domain-agnostic: engineering work, course content, whatever fits the shape.

Call the Skill tool with "agent-docs" for Agent Docs' location, layout, and degradation; get or create the effort's inner branch through it at session start. The effort is the work item: one inner branch carries the whole map, and every session working the effort reuses that branch. Write the map at `dev/<effort>/map.md` and its tickets at `dev/<effort>/tickets/NN-slug.md` in Agent Docs, committing every change on that branch as the agent-docs skill defines.

If Agent Docs is unavailable, follow its degradation guidance: the map stays in-session, stated to the user.

## Plan, don't do

Wayfinder is **planning** by default: each ticket resolves a decision, and the map is done when the way is clear, with nothing left to decide before someone goes and does the thing. The pull to just do the work is usually the signal you've reached the edge of the map and it's time to hand off. An effort can override this in its **Notes**, carrying execution into the map itself, but absent that, produce decisions, not deliverables.

## Refer by name

Every map and ticket has a **name**: its title. In everything the human reads (narration, the map's Decisions so far), refer to it by that name, never by a bare number or filename slug. A wall of `01, 02, 03` is illegible; names read at a glance. The file and its path don't vanish; a name wraps its link, but they ride _inside_ the name, never stand in for it.

## The Map

The map is a single file at `dev/<effort>/map.md` in Agent Docs, the effort's canonical artifact in its inner branch. Its tickets are the files under `dev/<effort>/tickets/`, one ticket per question.

The map is an **index**, not a container of detail. It lists the decisions made and points at the tickets that hold their detail; a decision lives in exactly one place, its ticket, so the map never restates it, only gists it and links.

### The map body

The whole map at low resolution, loaded once per session. Open tickets are **not** listed: they are files in the tickets directory, found by reading their Status lines.

```markdown
## Destination

<what reaching the end of this map looks like: the spec, decision, or change this effort is finding its way to. One or two lines; every session orients to it before choosing a ticket.>

## Notes

<domain; skills every session should consult; standing preferences for this effort>

## Decisions so far

<!-- the index: one line per resolved ticket, enough to judge relevance, then zoom the link for the detail the ticket holds -->

- [<resolved ticket title>](tickets/NN-slug.md): <one-line gist of the answer>

## Not yet specified

<!-- see "Fog of war": in-scope fog you can't ticket yet; graduates as the frontier advances -->

## Out of scope

<!-- see "Out of scope": work ruled beyond the destination; resolved out of scope, never graduates -->
```

### Tickets

Each ticket is a file named `NN-slug.md`, numbered from `01` in dependency order (blockers first), sized to one 100K token agent session:

```markdown
# <NN>: <question title>

**Type:** research

**Blocked by:** None (can start immediately)

**Status:** ready-for-agent

## Question

<the decision or investigation this ticket resolves>
```

The **Type** line names the kind of session that resolves it, one of `research`, `prototype`, `grilling`, `task` (see [Ticket types](#ticket-types)). The **Blocked by** lines are the blocking edges: a ticket is **unblocked** when every ticket it names is resolved. A ticket is **open** while its Status line reads `ready-for-agent`; the **frontier** is the open, unblocked tickets, the edge of the known.

The answer isn't part of the template; it's recorded on resolution (see [Work through the map](#work-through-the-map)). Assets created while resolving a ticket live beside it in Agent Docs and are linked from the ticket file, not pasted in.

## Ticket types

Every ticket is either **HITL** (human in the loop, worked _with_ a human who speaks for themselves) or **AFK**, driven by the agent alone. A HITL ticket only resolves through that live exchange; the agent never stands in for the human's side of it (a grilling agent that answers its own questions has broken this).

- **Research** (AFK): Reading documentation, third-party APIs, or local resources like knowledge bases to surface a fact a decision waits on. Resolved by a subagent that calls the Skill tool with "research". Use when knowledge outside the current working directory is required.
- **Prototype** (HITL): Raise the fidelity of the discussion by making a cheap, rough, concrete artifact to react to (an outline, a rough take, a stub, or UI/logic code) by calling the Skill tool with "prototype". Links the prototype as an asset. Use when "how should it look" or "how should it behave" is the key question.
- **Grilling** (HITL): Conversation. The default case. Call the Skill tool with "grilling"; it keeps the domain captured as decisions land.
- **Task** (HITL or AFK): Manual work that must happen before a _decision_ can be made: nothing to decide, prototype, or research, but the discussion is blocked until it's done. Signing up for a service so its API can be judged, provisioning access, moving data so its shape can be seen. This is the one type that _does_ rather than decides, and it earns its place by unblocking a decision, not by delivering the destination. The agent drives it alone where it can (AFK); otherwise it hands the human a precise checklist (HITL). Resolved when the work is done; the answer records what was done and any resulting facts (credentials location, new URLs, row counts) later tickets depend on.

## Fog of war

The map is _deliberately_ incomplete: don't chart what you can't yet see. Beyond the live tickets lies the **fog of war**: the dim view of decisions and investigations you can tell are coming but can't yet pin down, because they hang on questions still open. Resolving a ticket clears the fog ahead of it, graduating whatever's now specifiable into fresh tickets, one at a time, until the way to the destination is clear and no tickets remain.

The map's **Not yet specified** section is where that dim view is written down: the suspected question, the area to revisit later. It's the undiscovered frontier _toward_ the destination: everything here is in scope, just not sharp enough to ticket. Write as loosely or as fully as the view allows; it doubles as a signpost for collaborators reading where the effort is headed.

**Fog or ticket?** The test is whether you can state the question precisely now, _not_ whether you can answer it now.

- **Ticket when** the question is already sharp, even if it's blocked and you can't act on it yet.
- **Not yet specified when** you can't yet phrase it that sharply. Don't pre-slice the fog into ticket-sized pieces: it's coarser than a ticket, and one patch may graduate into several tickets, or none, once the frontier reaches it.

**Not yet specified** excludes what's already decided (Decisions so far), what's already a live ticket, and what's out of scope (the next section).

## Out of scope

Fog only ever gathers _toward_ the destination. The destination fixes the scope, so work beyond it is **out of scope**: it isn't fog, and it doesn't belong in **Not yet specified**. It gets its own **Out of scope** section on the map: work you've consciously ruled out of _this_ effort. Scope, not sharpness, lands it here.

Out-of-scope work never graduates (the frontier stops at the destination), so it returns only if the destination is redrawn, and then as a fresh effort, not a resumption.

Ruling something out of scope is a scoping act, not a step on the route. When a ticket that already exists turns out to sit past the destination (mis-scoped in while charting, or exposed by a resolution), **resolve it out of scope**: set its Status line to `resolved` with the reason, and leave one line in the **Out of scope** section: the gist plus why it's out of scope, linking the ticket. It stays out of **Decisions so far**, which records the route actually walked; a scope boundary isn't a step on it.

## Invocation

Two modes. Either way, **never resolve more than one ticket per session**, with the exception of research tickets.

### Chart the map

User invokes with a loose idea.

1. **Name the destination.** Call the Skill tool with "grilling" to pin down what this map is finding its way to: the spec, decision, or change. The destination fixes the scope, so it's settled first.
2. **Map the frontier.** Grill again, **breadth-first** this time: fan out across the whole space rather than deep on any one thread, surfacing the open decisions and the first steps takeable now. **If this surfaces no fog** (the way to the destination is already clear, the whole journey small enough for one session), you don't need a map. Stop and ask the user how they'd like to proceed.
3. **Create the map** at `dev/<effort>/map.md`: Destination and Notes filled in, Decisions so far empty, the fog sketched into **Not yet specified**. Commit the map in the effort's branch.
4. **Create the tickets you can specify now** under `dev/<effort>/tickets/`, numbered in dependency order with each one's **Blocked by** written at creation: you name the files, so the edges need no second pass. Everything you can't yet specify stays in the fog: the **Not yet specified** section. Commit the tickets in the effort's branch.
5. **Fire the research subagents.** For each `research` ticket, spin up a subagent with a fresh context window that calls the Skill tool with "research" to resolve it in parallel, writing its findings to `dev/<effort>/research/<ticket-slug>.md` (one file per ticket, so parallel subagents never share one) in the effort's branch - the path the ticket's context pointer names.
6. Stop: charting is one session's work; it hand-resolves nothing.

### Work through the map

User invokes with the effort (the map's path or name). A ticket is **optional**: without one, you pick the next decision, not the user.

1. Load the **map**: the low-res view, not every ticket body.
2. Choose the ticket. If the user named one, use it. Otherwise take the first frontier ticket in order. **Claim it**: set its Status line to `claimed` and commit in the effort's branch, **first**, before any work, so the claim is recorded on the effort's branch for the next session.
3. Resolve it as the type its **Type** line names (see [Ticket types](#ticket-types)). Read the Type line, not just the body: the body never states the type. **Zoom as needed**: read any related or resolved ticket file on demand; call the Skill tool for whichever skills the `## Notes` section names. If in doubt, call the Skill tool with "grilling".
4. Record the resolution: append the answer to the ticket file under `## Resolution`, set its Status line to `resolved`, append a gist with a link to the map's Decisions so far, and commit in the effort's branch.
5. Add newly-surfaced tickets (numbered in dependency order, edges written at creation); graduate any fog the answer has made specifiable, clearing each graduated patch from **Not yet specified** so it lives only as its new ticket. If the answer reveals that a ticket (this one or another) sits beyond the destination, resolve it out of scope rather than on the route. If the decision invalidates other parts of the map, update or delete those tickets.

One session works an effort at a time: the effort's single branch is the coordination point, and each claim or resolution lands where the next session reads it. Sessions on different efforts never share state; the user orchestrates the order.
