# 18 · Projects board (brief)

> Free. **The `gh project` commands need the `project` token scope**, which your token doesn't
> have yet. Adding it changes your gh login, so it's your call:
> `gh auth refresh -s project`. Or do this lesson entirely in the web UI.

## What it is
GitHub Projects is a table/board/roadmap that pulls in issues and PRs from one or more repos,
with custom fields (Status, Priority, Iteration). It belongs to a user or an organization,
not to a repo, and you link it to repos.

## When and why it's used
Sprint boards, release tracking, triage queues across several repos.

## Human collaboration POV
- Built-in workflows move items automatically: "item closed → Done", "PR merged → Done".
- Status lives on the board. The discussion stays on the issue.
- Mistake: a board nobody updates. Lean on the automations so it stays true by itself.

## Agentic POV (human in the loop)
- An agent can pick work from a "Ready for agent" column and move cards as it opens PRs.
- **Human checkpoint:** humans decide what enters "Ready", and that column *is* the queue of
  approved tasks. The agent never prioritizes its own work.

## Try it
**Web:** your profile → **Projects → New project → Board**, name it `gh-playground`. Then
**⋯ → Settings → Manage access / link repository → gh-playground**. Add issues with
**+ Add item → #** and drag them between columns.

**CLI** (after `gh auth refresh -s project`):
```bash
gh project create --owner @me --title "gh-playground"
gh project list --owner @me                          # note the project number
gh project link <project-number> --owner @me --repo viksync/gh-playground
gh project item-add <project-number> --owner @me --url https://github.com/viksync/gh-playground/issues/<issue-number>
gh project item-list <project-number> --owner @me
```

## What to observe
- Board view: the item in "Todo". Close the issue and the default workflow moves it to "Done".
- The issue's sidebar → **Projects** shows the board and its Status.

## Cleanup / reset
```bash
gh project delete <project-number> --owner @me
```
or the project's **Settings → Delete project**.
