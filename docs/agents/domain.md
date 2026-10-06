# Domain Docs

## Before exploring, read these

This repo uses a single-context layout:

- `GLOSSARY.md` at the repo root.
- ADRs in `docs/adr/` that touch the area being explored.

If these files do not exist, proceed silently. Create them lazily
through `/domain-modeling` when terms or decisions get resolved,
rather than suggesting or scaffolding them upfront.

## File structure

- `GLOSSARY.md`: shared domain vocabulary.
- `docs/adr/NNNN-short-title.md`: architecture decisions.

## Use the glossary's vocabulary

Use the glossary's terms in issue titles, refactor proposals,
hypotheses, and test names. Avoid synonyms it explicitly rejects.

If a needed concept is absent, reconsider whether it belongs to
the project or note the gap for `/domain-modeling`.

## Flag ADR conflicts

Explicitly surface proposals that contradict an existing ADR,
identifying the ADR and explaining why it is worth reopening.
