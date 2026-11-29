# 19 · Notifications, mentions and daily triage with `gh`

## What it is
GitHub notifies you when you're @mentioned, assigned, asked to review, or watching a repo.
The inbox is <https://github.com/notifications>. `gh` gives you fast, scriptable views of
"what needs me today".

## When and why it's used
Every morning: what's waiting on *me* (reviews, mentions, assigned issues), and what of
*mine* is stuck (red CI, changes requested)?

## Human collaboration POV
- `@user` pings a person and `@org/team` pings a team. Don't @mention people for FYI noise.
- Requesting a review beats "@alice can you look?". It shows up in her review queue.
- Tune **Watch** per repo (Participating / All / Custom: releases only), or you'll drown.
- Mark threads **Done** in the inbox, and unsubscribe from threads you're finished with.

## Agentic POV (human in the loop)
- Agents generate notifications (PRs, comments, review requests). Give them a clear
  signature, batch comments into one review, and avoid @mentions unless a human must act.
- **Human checkpoint:** your "review requested" queue *is* the agent's approval queue.
  Triage it daily, or agent PRs pile up waiting on you.
- An agent can do a first triage pass on its own: summarize the queue, but **you** act.

## Try it
1. Today's overview across all your repos:
   ```bash
   gh status                                  # assigned, review requests, mentions, activity
   ```
   (`gh status` also shows activity from every repo you watch, so it can be noisy.)
2. Targeted queries for the playground:
   ```bash
   gh search prs --repo viksync/gh-playground --review-requested=@me --state open
   gh search prs --repo viksync/gh-playground --author=@me --state open
   gh search issues --repo viksync/gh-playground --assignee=@me --state open
   gh pr list --search "review:required"            # PRs still waiting on a review
   gh pr list --search "status:failure"             # PRs with red CI
   gh pr list --author app/dependabot               # bot PRs
   ```
3. The raw notification inbox and marking it read:
   ```bash
   gh api notifications --jq '.[] | "\(.repository.full_name)  \(.subject.type)  \(.subject.title)  [\(.reason)]"'
   gh api -X PUT notifications -F read=true   # marks ALL as read; use with care
   ```
4. Two accounts: as `unicode2929`, comment `@viksync can you check the usage text?` on a PR,
   then as viksync run `gh api notifications --jq '.[].reason'` → `mention`.

## What to observe
- `reason` values: `review_requested`, `mention`, `assign`, `author`, `subscribed`, `ci_activity`.
- The repo's **Watch** button → Custom options.
- <https://github.com/notifications?query=reason%3Areview-requested>: the same filter in the web inbox.

## Cleanup / reset
Mark notifications done in the web inbox. Nothing in the repo changes.
