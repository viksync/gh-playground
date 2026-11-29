# 06 · Merge methods: merge commit vs squash vs rebase

> Do this **before** lesson 08. That ruleset requires linear history, which blocks merge commits.

## What it is
GitHub can land a PR in three ways:
- **Create a merge commit:** keeps every branch commit and adds a merge commit with two parents.
- **Squash and merge:** collapses the PR into **one** new commit on `main`.
- **Rebase and merge:** replays each commit onto `main` as **new commits** (new SHAs), with no merge commit.

## When and why it's used
- Squash: the most common default. One commit per PR, easy to revert, a clean `main`.
- Rebase: when each commit in the PR is meaningful and well written.
- Merge commit: when you want to keep the exact branch history (long-lived branches, release merges).

## Human collaboration POV
- Teams pick **one or two** methods (Settings → General → Pull Requests) to keep history consistent.
- Squash rewrites authorship into one commit, so GitHub adds `Co-authored-by:` trailers for
  the other committers. Edit the squash message: the default is a list of WIP commits.

## Agentic POV (human in the loop)
- Agents tend to produce many small "fix typo / try again" commits. **Squash** hides that
  noise and gives one revertable unit per agent PR.
- **Human checkpoint:** the human merges, and should edit the squash title and body to
  describe the real change, not whatever the agent wrote.
- Guardrail: allow only squash in the ruleset (`allowed_merge_methods`), so the agent's
  history shape doesn't matter.

## Try it
Three PRs, each with two commits (the second one by a made-up co-author), merged three ways.
1. Create them (each one touches its own file, so they don't conflict):
   ```bash
   git switch main && git pull && mkdir -p notes
   for m in merge squash rebase; do
     git switch -c demo/$m-method main
     echo "line 1" > notes/$m.md; git add notes; git commit -m "docs($m): first commit"
     echo "line 2" >> notes/$m.md
     git commit -am "docs($m): second commit" --author "Demo Bot <demo-bot@example.com>"
     git push -u origin HEAD
     gh pr create --title "demo: $m method" --body "Two commits, merged with --$m"
     git switch main
   done
   gh pr list
   ```
2. Merge each one with its method (wait for checks: `gh pr checks <pr-number> --watch`):
   ```bash
   gh pr merge <merge-pr>  --merge
   gh pr merge <squash-pr> --squash
   gh pr merge <rebase-pr> --rebase
   git pull
   ```

## What to observe
```bash
git log --graph --oneline -8
```
Tested output (newest first):
```
* 2726008 docs(rebase): second commit        <- rebase: 2 commits, no (#N), new SHAs
* 3aa5314 docs(rebase): first commit
* d2a49d7 demo: squash method (#4)           <- squash: 1 commit, PR title + " (#N)"
*   b0e1b33 Merge pull request #3 from viksync/demo/merge-method
|\                                           <- merge: a bubble with the original commits
| * 9c6d189 docs(merge): second commit
| * 343737e docs(merge): first commit
|/
```
- Squash message: `git log -1 --format=%B <squash-sha>` →
  ```
  demo: squash method (#4)

  * docs(squash): first commit

  * docs(squash): second commit

  ---------

  Co-authored-by: Demo Bot <demo-bot@example.com>
  ```
- Merge commit message: `Merge pull request #3 from <owner>/demo/merge-method`, a blank line, then the PR title.
- Rebase: compare `git rev-parse demo/rebase-method` with the SHA on `main`. They differ,
  because GitHub re-created the commits. Author and committer:
  `git log -2 --format='%h %an | %cn | %s'`.

## Cleanup / reset
`git branch -D demo/merge-method demo/squash-method demo/rebase-method`. The remote branches
were deleted on merge. Optionally remove `notes/` with a normal PR.
