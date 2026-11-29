# 04 · Code review

> **Needs the second account.** GitHub won't let you approve or request changes on your own
> PR. Tested: `Can not approve your own pull request`.

## What it is
Reviewers comment on the whole PR or on specific lines, propose exact edits with
**suggested changes**, and finish with one verdict: **Comment**, **Approve** or **Request changes**.

## When and why it's used
Every PR before merging: to catch bugs, share knowledge and keep the style consistent.
With a ruleset (lesson 08), an approval becomes *required*.

## Human collaboration POV
- Reviewer: be specific, prefix minor points with `nit:`, and use **suggestions** for small
  fixes so the author can apply them in one click. Batch comments into one review
  ("Start a review"), not 15 separate notifications.
- Author: reply to or resolve every thread, push fixes, then **re-request review** (🔄 next
  to the reviewer's name).
- Mistakes: rubber-stamp approvals, rewriting the PR through comments, resolving threads
  you didn't fix.

## Agentic POV (human in the loop)
- **The agent as author:** it reads review comments (`gh pr view --comments`, or the API
  for line comments), pushes fixes, replies "fixed in `<sha>`" and re-requests review.
- **The agent as reviewer:** it posts line comments and suggestions, but **only a human
  approval counts**. Give the agent a role or token that can't approve, or don't count bot
  approvals in the ruleset.
- **Human checkpoint:** the human approval is the gate. With "dismiss stale approvals"
  (lesson 08), a new push by the agent after approval needs a fresh human look.

## Try it
Roles: **Author** = your main account (terminal 1). **Reviewer** = second account (terminal 2,
see README). Use the open PR from lesson 03, or open a fresh one the same way.
1. Author requests a review:
   ```bash
   gh pr edit <pr-number> --add-reviewer unicode2929
   gh pr view <pr-number> --json reviewRequests --jq '[.reviewRequests[].login]'
   ```
   If the list is empty, the invite hasn't been accepted yet.
2. Reviewer leaves a **line comment with a suggestion** (terminal 2):
   ~~~bash
   SHA=$(gh pr view <pr-number> --json headRefOid --jq .headRefOid)
   gh api repos/{owner}/{repo}/pulls/<pr-number>/comments -f commit_id=$SHA \
     -f path=src/reverse.ts -F line=1 -f side=RIGHT -f body='nit: be precise
   ```suggestion
   /** Reverse text by Unicode code points: "abc" -> "cba". */
   ```'
   ~~~
   (In the web UI: **Files changed** → hover a line → **+** → the ± "suggestion" button.)
3. Reviewer requests changes:
   `gh pr review <pr-number> --request-changes --body "One nit inline, please apply."`
4. Author, on github.com → **Files changed** → **Commit suggestion** (or
   **Add suggestion to batch**). Then pull locally: `git pull`.
5. Author re-requests review: click 🔄 next to the reviewer in the sidebar, or run
   `gh pr edit <pr-number> --add-reviewer unicode2929` again.
6. Reviewer approves: `gh pr review <pr-number> --approve --body "LGTM"`
7. Author merges: `gh pr merge <pr-number> --squash`

## What to observe
- **Conversation** tab: the review timeline (changes requested → commit → approved).
- The commit created by "Commit suggestion" lists **both** of you
  (`git log -1 --format=%B` shows a `Co-authored-by:` trailer).
- `gh pr view <pr-number> --json reviews --jq '.reviews[] | "\(.author.login) \(.state)"'`

## Cleanup / reset
Nothing special: merged or closed PRs stay as history.
