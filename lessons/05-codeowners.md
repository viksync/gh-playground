# 05 · CODEOWNERS and review requests

> **Needs the second account**, with the collaborator invite accepted. *Requiring* code-owner
> approval needs a ruleset (lesson 08): free on public repos, Pro on private ones.

## What it is
`.github/CODEOWNERS` maps paths to people or teams. When a PR touches a path, its owners
are **automatically requested** as reviewers. A ruleset can then require their approval.

## When and why it's used
- Large repos: the payments team must approve changes under `src/payments/`.
- Sensitive files: CI workflows, `CODEOWNERS` itself, infrastructure config.

## Human collaboration POV
- The **last matching line wins**, so put broad rules (`*`) first and specific ones after.
- Owners must have write access, or the line is ignored. Check:
  `gh api repos/{owner}/{repo}/codeowners/errors`.
- PR authors are never requested on their own PR, even if they own the file.
- Mistakes: one person owning everything (a bottleneck), stale owners who left the team.

## Agentic POV (human in the loop)
- **What the agent does:** opens PRs. CODEOWNERS routes them to the right human with no
  extra instructions.
- **Human checkpoint:** a required code-owner review guarantees that someone responsible
  for that area sees every agent change to it, for example `.github/workflows/`, where a
  change could leak secrets or skip checks.
- **Guardrail:** own `.github/` and `CODEOWNERS` yourself, so an agent can't quietly change
  who reviews it.

## Try it
1. Make the second account the owner of the CLI entry point (account 1):
   ```bash
   git switch main && git pull && git switch -c chore/codeowners-cli
   echo "/src/cli.ts  @unicode2929" >> .github/CODEOWNERS
   git commit -am "chore: unicode2929 owns src/cli.ts" && git push -u origin HEAD
   gh pr create --title "chore: add CLI code owner" --body "Lesson 05"
   gh pr merge --squash         # once checks pass (or after an approval, after lesson 08)
   gh api repos/{owner}/{repo}/codeowners/errors --jq '.errors'   # expect []
   ```
2. Open a PR that touches `src/cli.ts` (account 1):
   ```bash
   git switch main && git pull && git switch -c docs/cli-usage
   sed -i '' 's/Usage: textkit/usage: textkit/' src/cli.ts   # Linux: sed -i (without '')
   git commit -am "docs: lowercase usage" && git push -u origin HEAD
   gh pr create --title "docs: lowercase usage" --body "Touches a code-owned file"
   gh pr view --json reviewRequests --jq '[.reviewRequests[].login]'   # -> ["unicode2929"]
   ```
3. Optional, after lesson 08: turn on `"require_code_owner_review": true` in
   `.github/rulesets/protect-main.json`, update the ruleset, and see that only
   `unicode2929`'s approval unblocks the PR.

## What to observe
- PR sidebar → **Reviewers**: a shield icon next to the auto-requested owner.
- **Files changed** → a shield on `src/cli.ts`: "Owned by unicode2929".
- `gh pr view --json reviewRequests`.

## Cleanup / reset
Close or merge the demo PR. Keep the CODEOWNERS line, or revert it with a new PR.
