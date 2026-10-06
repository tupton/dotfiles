# Issue tracker: GitHub

Issues and specs for this repo live in GitHub Issues for `tupton/dotfiles`.
Use the `gh` CLI for all operations.

## Conventions

- Create: `gh issue create --title "..." --body-file -`, passing a heredoc for multi-line bodies.
- Read: `gh issue view <number> --comments`. To filter comments and fetch labels, use `--json number,title,body,labels,comments` with `--jq`.
- List: `gh issue list --state open --json number,title,body,labels,comments --jq '[.[] | {number, title, body, labels: [.labels[].name], comments: [.comments[].body]}]'`. Apply appropriate label and state filters.
- Comment: `gh issue comment <number> --body "..."`.
- Apply/remove labels: `gh issue edit <number> --add-label "..."` / `--remove-label "..."`.
- Close: `gh issue close <number> --comment "..."`.

Infer the repo from `git remote -v`; `gh` does this automatically inside a clone.

## Pull requests as a triage surface

**PRs as a request surface: no.**

If enabled later, use `gh pr` equivalents to read, comment, label, and close.
Read changes with `gh pr diff <number>`. For external PR triage, keep
authors whose association is `CONTRIBUTOR`, `FIRST_TIME_CONTRIBUTOR`,
or `NONE`; exclude `OWNER`, `MEMBER`, and `COLLABORATOR`.

GitHub shares issue and PR numbers. Resolve an ambiguous reference
with `gh pr view <number>`, falling back to `gh issue view <number>`.

## When a skill says "publish to the issue tracker"

Create a GitHub issue.

## When a skill says "fetch the relevant ticket"

Run `gh issue view <number> --comments`.

## Wayfinding operations

Used by `/wayfinder`. The map is one issue with child issues as tickets.

- Map: label `wayfinder:map`; body holds Notes, Decisions-so-far, and Fog.
- Child ticket: link as a GitHub sub-issue using `gh api`. If unavailable, add it to the map's task list and put `Part of #<map>` at the top of its body. Label `wayfinder:<type>` for `research`, `prototype`, `grilling`, or `task`.
- Blocking: use native issue dependencies: `gh api --method POST repos/tupton/dotfiles/issues/<child>/dependencies/blocked_by -F issue_id=<blocker-db-id>`. Obtain the numeric database ID with `gh api repos/tupton/dotfiles/issues/<number> --jq .id`, not the issue number or node ID. If unavailable, use `Blocked by: #<number>, #<number>` at the top of the child body.
- Frontier: list the map's open children; exclude assigned tickets and tickets with open blockers. Use `issue_dependencies_summary.blocked_by > 0`, or check the fallback references. First eligible ticket in map order wins.
- Claim: `gh issue edit <number> --add-assignee @me`, the session's first write.
- Resolve: comment with the answer, close the ticket, then append a context pointer (gist and link) to the map's Decisions-so-far.
