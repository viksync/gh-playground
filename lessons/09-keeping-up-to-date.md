# 09 · Keeping a branch up to date

## What it is
While your PR waits, `main` moves on. Your branch is then **behind**. You bring it up to date
in one of two ways: **merge** `main` into the branch (adds a merge commit) or **rebase** the
branch onto `main` (rewrites its commits, so it needs a force-push).

## When and why it's used
- The ruleset's strict status checks (lesson 08) require it: the PR's merge box says
  "This branch is out-of-date with the base branch".
- To run CI against the code as it will really look after merging.

## Human collaboration POV
- **Update branch** button / `gh pr update-branch`: one click, done by GitHub, merges by default.
  Use the dropdown or `--rebase` to rebase instead.
- Rebase locally when you want a clean history, then `git push --force-with-lease`.
  Plain `--force` can overwrite a teammate's commits. `--with-lease` refuses if the remote moved.
- **Force-push and reviews:** the timeline shows "force-pushed from abc to def". Line comments
  on rewritten code show as **Outdated**. With "dismiss stale approvals" on, **any** new push
  drops existing approvals.
- Never rebase a branch other people are committing to without telling them.

## Agentic POV (human in the loop)
- Agents are good at rebasing and fixing small conflicts, but a force-push makes review
  harder: reviewers lose "changes since last review" context.
- **Human checkpoint:** after an agent updates a branch, use **Files changed → "Changes since
  your last review"** to look only at the new code. The stale-approval rule forces this.
- Guardrails: the agent uses `--force-with-lease` and never force-pushes `main`
  (`non_fast_forward` rule).

## Try it
1. Make a PR fall behind:
   ```bash
   git switch main && git pull
   git switch -c docs/behind && mkdir -p notes && echo "behind demo" > notes/behind.md
   git add notes && git commit -m "docs: behind note" && git push -u origin HEAD
   gh pr create --title "docs: behind note" --body "Lesson 09"
   # Land any other PR on main now (for example lesson 08's demo PR), then:
   gh pr view --json mergeStateStatus --jq .mergeStateStatus    # -> BEHIND
   ```
   (Right after a change the value can be `UNKNOWN`. GitHub computes it lazily, so ask again.)
2. Update by **merge**, done by GitHub:
   ```bash
   gh pr update-branch
   git pull && git log --oneline --graph -4     # "Merge branch 'main' into docs/behind"
   ```
3. Or update by **rebase** (after main moves again): `gh pr update-branch --rebase`,
   or locally:
   ```bash
   git fetch origin && git rebase origin/main
   git push --force-with-lease
   ```
4. Merge once it's green: `gh pr merge --squash` (or `--auto`, lesson 11).

## What to observe
- Merge box: "This branch is out-of-date" → **Update branch** button with a dropdown (merge / rebase).
- Timeline: "viksync merged commit … into docs/behind" vs "viksync force-pushed …".
- After a rebase, the commit SHAs in the **Commits** tab are all new.

## Cleanup / reset
`git switch main && git pull && git branch -D docs/behind`
