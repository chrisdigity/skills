# Subsystem specs are mutable design intent with a strict lifecycle

Status: Superseded by ADR-0008, which removed the promotion workflow this decision is built on. The design-intent idea survives in the store's feature specs (ADR 0012, ADR 0014): a feature's spec states intended behavior for work in flight, and cleanup removes it when the maintainer closes the feature.

docs/specs/ holds one current-state document per subsystem, describing intended behavior as of the last promotion. Agents read specs as intent, code and tests as current truth, and docs/tasks/ as proposed work that may never land; conflicts between sources are surfaced, never silently resolved. Promotion is part of a feature's definition of done: implement and implement-spec distill completed features into specs, ADRs, and the glossary, and code-review checks that a diff changing spec-described behavior carries its promotion.

## Consequences

Specs drift when promotion is skipped; the code-review check is the enforcement, not convention. Specs carry no feature slugs, lifecycle lists, or proposed-work marks, so docs/specs/ reads as one coherent specification of current intent rather than a change log. Deferred and cancelled features leave no trace in specs: rejected requests live in docs/out-of-scope/ and decisions in docs/adr/.
