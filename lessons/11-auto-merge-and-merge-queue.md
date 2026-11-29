# 11 · Auto-merge and merge queue

> Auto-merge: free on public repos, Pro on private. It's enabled in repo settings
> (`allow_auto_merge`, set by `scripts/setup-repo.sh`).
> **Merge queue: only for repos owned by an organization** (public org repos, or private ones
> on Enterprise Cloud). **Not available on a personal account like this one**, on any plan.

## What it is
- **Auto-merge:** "merge this PR as soon as every requirement passes": approvals, checks,
  up to date. You turn it on once and walk away.
- **Merge queue:** GitHub lines up approved PRs, tests each one *combined with the PRs ahead
  of it*, and merges them in order. Nobody has to click "Update branch" and re-run CI over and over.

## When and why it's used
- Auto-merge: waiting on slow CI or a reviewer. Also standard for green Dependabot PRs.
- Merge queue: busy repos where strict "must be up to date" would make PRs wait in line by hand.

## Human collaboration POV
- Turn on auto-merge when the PR is *done* and only waiting on others. Any approver can
  turn it on.
- Auto-merge turns itself off if someone pushes new commits from a non-maintainer account.
  Turn it off yourself if you change your mind: `gh pr merge --disable-auto`.
- With a merge queue, "merge" becomes "add to queue". CI must also run on `merge_group`
  events (`ci.yml` here already has that trigger).

## Agentic POV (human in the loop)
- **What the agent does:** opens the PR, and may *request* auto-merge. Because the ruleset
  requires a human approval, auto-merge only fires **after** that human approves. The agent
  still can't merge on its own.
- **Human checkpoint:** the approval. Auto-merge just removes the "come back and click merge" chore.
- **Risk:** an agent pushing after approval. With stale-approval dismissal (lesson 08) the PR
  blocks again until a human re-approves, which is exactly what you want.

## Try it
1. Open a PR and turn on auto-merge **while checks are still running**:
   ```bash
   git switch main && git pull && git switch -c docs/auto
   mkdir -p notes && echo "auto" > notes/auto.md && git add notes
   git commit -m "docs: auto-merge demo" && git push -u origin HEAD
   gh pr create --title "docs: auto-merge demo" --body "Lesson 11"
   gh pr merge --auto --squash
   gh pr view --json autoMergeRequest,mergeStateStatus \
     --jq '{auto: .autoMergeRequest.mergeMethod, state: .mergeStateStatus}'   # SQUASH / BLOCKED
   ```
2. Second account approves (or solo mode with 0 approvals): the PR merges itself once CI is green.
   `gh pr view --json state,mergedBy --jq .` → `MERGED` by you.
3. Gotcha (tested): if the PR is already fully mergeable, `--auto` fails with
   `Pull request is in clean status`. Then just run `gh pr merge --squash`.
4. Merge queue (read only): check the docs for **Settings → Rules → "Require merge queue"**.
   On this repo the option isn't offered.

## What to observe
- Merge box: "Auto-merge enabled by viksync. This pull request will be automatically merged…"
- Timeline: "viksync enabled auto-merge (squash)", then "merged commit … into main".

## Cleanup / reset
`gh pr merge <pr-number> --disable-auto` on any PR you don't want landing by itself.
