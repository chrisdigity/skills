# Design doc format

Design docs are the current truth about one subject, at `design/<domain>/<subject>.md` in Agent Docs, their sole durable location. They are mutable in place: rewrite the file as the behavior changes, and let inner history keep the prior versions. An effort drafts them at `dev/<effort>/design/<domain>/<subject>.md` and promotes them on accept.

## Template

```md
# {Subject}

Last modified: {YYYY-MM-DD}

{Current behavior and rules, in prose.}

{Optional current rationale: why the behavior is this way.}
```

## Domains

A domain is a project-chosen category; its directory under `design/` holds its subjects.

- A domain name is a lowercase hyphenated slug, ideally a single word.
- Create a domain directory lazily, when the first subject in it is written.
- The directory listing is the only index: no registry file and no index document.
- A glossary term may name a domain, but the glossary does not constrain domain names.
- A subject belongs to exactly one domain.

## What a design doc states

State current behavior and rules: what the system does, and what the rules constrain.

Leave implementation detail out. That covers file, module, package, class, method, function, event, and hook names; configuration keys and format field names; paths; code snippets; call sequences; and any phrase that locates code.

The boundary test: would a behavior-preserving refactor force an edit to the sentence? If it would, the sentence is implementation.

## Rationale

A design doc may carry a current rationale where a future reader would otherwise question the behavior or revert it: why the behavior is this way. Rewrite the rationale with the behavior; it is not a changelog.

A rationale for a durable technical constraint belongs in an ADR, not a design doc.

## No links

A design doc contains no links, relative or absolute. Name another subject or an ADR by its title in prose, so no maintained link can drift.

## Format limits

A design doc carries no Status line and no metadata beyond the title and the `Last modified: YYYY-MM-DD` line.

## Commits

A commit that changes a design doc carries a concise summary of why the change was made in its body. Inner history keeps every prior version and rationale, so the file itself stays current-only.
