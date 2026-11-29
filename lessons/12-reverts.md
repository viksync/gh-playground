# 12 · Reverts: the Revert button vs `git revert`

## What it is
A revert is a **new commit that undoes** an earlier one. History is never rewritten, which is
why it's safe on protected `main`. GitHub's **Revert** button (or `gh pr revert`) opens a PR
that reverts a merged PR. `git revert <sha>` does the same locally.

## When and why it's used
A merged change broke something. Revert first, fix calmly later. "Roll back, then roll
forward" is standard incident practice.

## Human collaboration POV
- Squash-merged PRs revert cleanly: one commit, one revert.
- Reverting a **merge commit** needs `git revert -m 1 <sha>` (pick the mainline parent).
- The revert still goes through a PR, review and CI. In a real incident, a fast approval is fine.
- To bring the change back later, revert the revert, or open a fixed version.

## Agentic POV (human in the loop)
- An agent can prepare a revert PR in seconds, with a description of what it undoes and why.
- **Human checkpoint:** *deciding* to revert, and approving it. It's a product decision, not
  just a code change.
- Guardrail: the agent proposes, the human merges. Never let an agent "fix production" by
  pushing to `main`; the ruleset makes that impossible.

## Try it
1. Pick a merged PR to undo (for example lesson 11's `docs: auto-merge demo`):
   ```bash
   gh pr list --state merged --limit 5
   ```
2. **Revert with GitHub** (same as the Revert button on the merged PR page):
   ```bash
   gh pr revert <pr-number>
   gh pr view revert-<pr-number>-docs/auto --json title,body --jq '.title, .body'
   # title: Revert "docs: auto-merge demo"   body: Reverts <owner>/gh-playground#<pr-number>
   ```
3. **Revert with git** (another merged PR):
   ```bash
   git switch main && git pull
   SHA=$(git log --format=%h --grep="(#<other-pr-number>)" -1)
   git switch -c revert/<other-pr-number> && git revert --no-edit $SHA
   git push -u origin HEAD
   gh pr create --title "Revert #<other-pr-number>" --body "Reverts #<other-pr-number> with git revert"
   ```
4. Merge both revert PRs (approval or auto-merge). If one is `BEHIND`, run `gh pr update-branch` first.

## What to observe
- `git log -1 --format=%B` on a revert: `Revert "<title> (#N)"` + `This reverts commit <full-sha>.`
- The original PR page gets a timeline entry linking to the revert PR.
- `git show --stat HEAD`: exactly the inverse of the original diff.

## Cleanup / reset
Nothing to clean up. Reverts are ordinary history.
