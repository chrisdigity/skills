# Skills run zero-config; the setup and update skills are retired

The managed-artifacts machinery - setup-agent-docs writing configuration, the managed-artifacts ownership contract (ADR 0003), the skills-CLI refresh delegation (ADR 0004), the acceptance-gated git policy (ADR 0005), and the single-skill setup/update merge (ADR 0007) - existed to configure per-repo state that the skills then read. With state relocated to the work tracker store (ADR 0012) and the writing standard carried by the router (ADR 0013), nothing remains for a setup skill to configure: every skill discovers at runtime whatever it needs, and no skill writes configuration into the repo.

The roster changes follow. setup-agent-docs and update-engineering-skills are deleted. grill-me and grill-with-docs are merged into grilling, which also retires the shallow-alias architecture (ADR 0009): one interview skill serves every context, engaging domain-modeling when a store exists and skipping it when there is no working directory. i-want and work-tracker are added, i-want as the entry skill and work-tracker as the store's single definition that store-using skills invoke instead of carrying their own store prose.

Issues stay external: intake reads from whatever issue tracker the prompt designates - GitHub Issues, another hosted tracker, or a local issue store the user keeps - and the skills never invent an issue store and never create issues unless explicitly asked, with details supplied by the user.

Supersedes ADRs 0003, 0004, 0005, 0007, and 0009, which keep their original wording as dated records. ADR 0006's rule that skill names state what each skill owns stands.

## Consequences

- Re-checked on 2026-11-26 for genuine redundancy among the surviving ADRs (0006, 0008, 0011, 0012, 0013, and this one): none found. Each decides one thing - 0006 naming, 0008 what removes state, 0011 when cleanup runs, 0012 the store's location, 0013 the standard's delivery, this ADR the roster - and the near pairs already record their boundaries: 0011 supersedes only 0008's timing, and this ADR cites 0012 and 0013 as premises rather than re-deciding them.
- Consuming repos install the skill set and start working; there is no after-install command and no after-import handoff.
- A repo whose glossary and ADRs are promoted keeps the promoted location authoritative, and the store carries only working state; the agent promotes at its discretion, and the promoted copy wins from then on.
- ask-skills stays untouched until i-want proves itself in use; its references to the retired skills are knowingly stale during the transition.

Amended 2026-11-26: the artifact this record names the work tracker or the store is now named Agent Docs (ADR 0012's amendment); skill references read agent-docs.

Amended 2026-11-26: ask-skills is retired; i-want is the proven entry point, so the manual step-through variant has no role left.
