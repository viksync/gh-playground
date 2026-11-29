# 08 · Branch protection and rulesets

> Free on **public** repos. Private personal repos need **GitHub Pro**. Rulesets are the newer
> replacement for "classic" branch protection rules, and this repo uses a ruleset.
> Uses the **second account** to approve.

## What it is
A ruleset enforces rules on branches: no direct pushes, a PR with N approvals, required
status checks (and whether the branch must be **up to date**), linear history, no force
pushes, no deletion. Rules apply to admins too, unless you add a bypass list.

## When and why it's used
Every real project protects `main`. It turns "please don't push to main" into "you can't".

## Human collaboration POV
- Typical setup: 1–2 approvals, required CI, dismiss stale approvals, resolve all threads.
- "Require branches to be up to date" (strict) means PRs need **Update branch** before
  merging (lesson 09). Safe, but it causes busywork on busy repos. The fix is a merge queue (lesson 11).
- Keep the bypass list empty or tiny. An admin bypass is an escape hatch, not a workflow.

## Agentic POV (human in the loop)
**This is the main guardrail for agents.** With this ruleset, an agent (or a person) can
push branches and open PRs, but **can't** land code without a green CI and a human approval.
- `dismiss_stale_reviews_on_push`: an agent that pushes after approval loses the approval.
- Optional `require_last_push_approval`: the person who pushed last can't be the approver.
- Don't give agents admin rights, and don't put them on the bypass list.

## Try it
1. Look at the ruleset file, then apply it:
   ```bash
   cat .github/rulesets/protect-main.json
   gh api -X POST repos/{owner}/{repo}/rulesets --input .github/rulesets/protect-main.json --jq '{id,name,enforcement}'
   gh ruleset list
   gh ruleset view <ruleset-id>
   ```
2. Try to push straight to `main`:
   ```bash
   git switch main && echo "// direct" >> src/wordcount.ts
   git commit -am "direct push" && git push
   # -> ! [remote rejected] main -> main (push declined due to repository rule violations)
   git reset --hard origin/main
   ```
3. Open a PR and try to merge it right away:
   ```bash
   git switch -c docs/ruleset-demo && mkdir -p notes && echo "rules!" > notes/rules.md && git add notes
   git commit -m "docs: ruleset demo" && git push -u origin HEAD
   gh pr create --title "docs: ruleset demo" --body "Lesson 08"
   gh pr merge --squash
   # -> refused; gh suggests --auto or --admin (don't use --admin; that is the bypass)
   gh pr view --json mergeStateStatus,reviewDecision   # BLOCKED / REVIEW_REQUIRED
   ```
4. Second account approves (terminal 2): `gh pr review <pr-number> --approve`, then
   account 1 merges: `gh pr merge <pr-number> --squash`.
5. **Solo mode** (no second account): set approvals to 0 and keep everything else:
   ```bash
   RID=$(gh api repos/{owner}/{repo}/rulesets --jq '.[] | select(.name=="protect-main") | .id')
   jq '(.rules[] | select(.type=="pull_request") | .parameters.required_approving_review_count) = 0' \
     .github/rulesets/protect-main.json | gh api -X PUT repos/{owner}/{repo}/rulesets/$RID --input -
   ```

## What to observe
- PR page, merge box: "Review required", "Required statuses must pass", "Merging is blocked".
- Settings → **Rules → Rulesets → protect-main**: the same rules in the UI, plus **Rule insights** (what was blocked and allowed).
- Before checks have run, the error says `2 of 2 required status checks are expected`.

## Cleanup / reset
Keep the ruleset on for lessons 09–17: it makes them realistic. To remove it:
`gh api -X DELETE repos/{owner}/{repo}/rulesets/<ruleset-id>`.
