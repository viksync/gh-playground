# gh-playground

A hands-on playground for the GitHub workflows that real projects use. Each lesson is one
short file. Read it, then run its exercise in **this** repo and look at the result in three
places: your terminal, github.com, and `git log`.

Every lesson covers the topic from two points of view:

1. **Human collaboration:** how a team of people uses the feature.
2. **Agentic workflow, human in the loop:** what an AI coding agent does, where a human
   has to review, approve or decide, and which guardrails keep that safe.

The code being changed is `textkit`, a tiny TypeScript CLI:

```bash
npm ci
npm test                          # node --test (Node strips the TS types itself)
npm run typecheck                 # tsc --noEmit
node src/cli.ts slug "Hello, World!"   # -> hello-world
node src/cli.ts count "one two three"  # -> 3
```

## Prerequisites

- `git` 2.40+ and Node.js 22.18+ (24 recommended)
- [`gh`](https://cli.github.com) logged in: `gh auth status`
- Optional but recommended: a **second GitHub account** for the reviewer side (see below)

Clone and set up once:

```bash
gh repo clone viksync/gh-playground && cd gh-playground
npm ci
scripts/setup-repo.sh   # labels, milestone, merge settings (idempotent)
```

## Two accounts, two terminals

Lessons 04, 05, 08 and 16 need a second person. The second account (`unicode2929`) is
invited as a collaborator with write access. **Accept the invite first** at
<https://github.com/viksync/gh-playground/invitations> while logged in as that account.
Until you do, review requests to it are silently dropped.

To use both accounts without touching your main `gh` login, give the second one its own
`gh` config directory. Your global git credential helper is `gh auth git-credential`, and
it reads the same variable, so `git push` in that shell runs as the second account:

```bash
# Terminal 2 only
export GH_CONFIG_DIR="$HOME/.config/gh-second"
gh auth login                        # log in as the second account
gh repo clone viksync/gh-playground ~/gh-playground-second && cd ~/gh-playground-second
git config user.name  "unicode2929"  # repo-local, so your global config stays as is
git config user.email "<id>+unicode2929@users.noreply.github.com"
```

(`gh api user --jq '"\(.id)+\(.login)@users.noreply.github.com"'` prints that email.)

## Learning order

| # | Lesson | Needs |
|---|--------|-------|
| 01 | [Issues](lessons/01-issues.md) | |
| 02 | [Branches](lessons/02-branches.md) | |
| 03 | [Pull requests](lessons/03-pull-requests.md) | |
| 04 | [Code review](lessons/04-code-review.md) | 2nd account |
| 05 | [CODEOWNERS](lessons/05-codeowners.md) | 2nd account |
| 06 | [Merge methods](lessons/06-merge-methods.md) | |
| 07 | [Actions and status checks](lessons/07-actions-and-checks.md) | |
| 08 | [Branch protection and rulesets](lessons/08-rulesets.md) | 2nd account; Pro for private repos |
| 09 | [Keeping a branch up to date](lessons/09-keeping-up-to-date.md) | lesson 08 ruleset |
| 10 | [Merge conflicts](lessons/10-merge-conflicts.md) | |
| 11 | [Auto-merge and merge queue](lessons/11-auto-merge-and-merge-queue.md) | merge queue: org only |
| 12 | [Reverts](lessons/12-reverts.md) | |
| 13 | [Tags and releases](lessons/13-tags-and-releases.md) | |
| 14 | [Cherry-picks and backports](lessons/14-cherry-picks-and-backports.md) | lesson 13 |
| 15 | [Stacked PRs](lessons/15-stacked-prs.md) | |
| 16 | [Forks and upstream contributions](lessons/16-forks.md) | 2nd account |
| 17 | [Dependabot and bot PRs](lessons/17-dependabot.md) | |
| 18 | [Projects board](lessons/18-projects.md) | `project` token scope |
| 19 | [Notifications and daily triage](lessons/19-notifications-and-triage.md) | |
| 00 | [Cleanup: delete the playground](lessons/00-cleanup.md) | when you're done |

## Plan notes

This repo is **public** on purpose. On GitHub Free, rulesets and branch protection,
required reviews, CODEOWNERS enforcement, auto-merge and draft PRs work on public repos,
but on private personal repos they need GitHub Pro. Merge queue needs a repo **owned by an
organization**, so personal accounts can't use it on any plan.

## Repo map

```
src/            textkit source (slugify, wordcount, reverse, cli)
test/           node:test tests
.github/
  workflows/ci.yml          CI: "typecheck" and "test" jobs, which become status checks
  ISSUE_TEMPLATE/           issue forms (bug, feature)
  pull_request_template.md  pre-fills every new PR description
  CODEOWNERS                automatic review requests
  release.yml               groups generated release notes by label
  rulesets/protect-main.json  ruleset applied in lesson 08
scripts/setup-repo.sh       labels, milestone, merge settings
```
