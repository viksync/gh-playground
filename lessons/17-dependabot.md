# 17 · Dependabot and bot PRs

> Free on all plans.

## What it is
Dependabot is a GitHub bot that opens PRs to update your dependencies. **Version updates**
follow `.github/dependabot.yml` on a schedule. **Security updates** respond to known
vulnerabilities (Settings → Code security). Its PRs go through the same checks and reviews
as anyone else's.

## When and why it's used
Keep dependencies and GitHub Actions current in small, testable steps, instead of one
painful upgrade a year.

## Human collaboration POV
- Read the PR body: release notes, a changelog link and a compatibility score.
- Green CI plus a patch/minor bump: approve, often with auto-merge. A major bump: read the
  changelog, it may need code changes.
- Talk to the bot in comments: `@dependabot rebase`, `@dependabot recreate`,
  `@dependabot ignore this major version`.
- Don't push your own commits onto a Dependabot branch unless you have to. After that it
  stops rebasing that PR for you.

## Agentic POV (human in the loop)
- Dependabot is the original "bot opens PRs, humans approve" workflow. The same guardrails
  work for AI agents: required checks, required human approval, and the bot can't merge.
- An AI agent can be the *fixer*: when a major bump breaks CI, the agent pushes the code
  migration onto the PR and a human reviews it.
- **Human checkpoint:** supply-chain risk. A new dependency version is new third-party code.
  Read the changelog on majors, and watch for odd new transitive packages in `package-lock.json`.

## Try it
1. Enable version updates. This repo pins `actions/checkout@v4` and `actions/setup-node@v4`
   on purpose, so there's something to bump:
   ```bash
   git switch main && git pull && git switch -c ci/dependabot
   cat > .github/dependabot.yml <<'EOF'
   version: 2
   updates:
     - package-ecosystem: github-actions
       directory: /
       schedule:
         interval: weekly
       labels: ["dependencies"]
     - package-ecosystem: npm
       directory: /
       schedule:
         interval: weekly
       labels: ["dependencies"]
       open-pull-requests-limit: 3
   EOF
   git add .github && git commit -m "ci: enable Dependabot version updates"
   git push -u origin HEAD
   gh pr create --title "ci: enable Dependabot version updates" --body "Lesson 17"
   gh pr merge --squash --auto
   ```
2. Wait 1–3 minutes after the merge, then:
   ```bash
   gh pr list --author app/dependabot
   ```
   Tested: two PRs appeared, `bump actions/checkout from 4 to 7` and `bump actions/setup-node from 4 to 7`.
3. Inspect one and merge it:
   ```bash
   gh pr view <pr-number>
   gh pr checks <pr-number> --watch --interval 10
   gh pr merge <pr-number> --squash --auto
   ```
4. Once the first one merges, the second one may be behind. Dependabot often rebases it by
   itself within a minute. If not, ask the bot (tested: it replies with a 👍 reaction and a comment):
   ```bash
   gh pr comment <other-pr-number> --body "@dependabot rebase"
   ```

## What to observe
- PR author `dependabot[bot]`, the label `dependencies`, the compatibility-score badge in the body.
- **Insights → Dependency graph → Dependabot**: the last check time and logs for each ecosystem.
- The bot's own reaction and force-push after `@dependabot rebase`.

## Cleanup / reset
Close any you don't want: `gh pr close <pr-number>`. Dependabot won't reopen that version.
Delete `.github/dependabot.yml` (by PR) to stop version updates.
