# 07 · GitHub Actions and status checks

## What it is
GitHub Actions runs workflows (`.github/workflows/*.yml`) on events such as `pull_request`
and `push`. Each job reports a **status check** on the PR's latest commit. Here,
`ci.yml` has two jobs, `typecheck` and `test`.

## When and why it's used
Every push to a PR runs the tests, so reviewers know the code builds before they read it.
Lesson 08 makes those checks **required**.

## Human collaboration POV
- A red check is the author's job to fix before asking for review.
- **Re-run failed jobs** only for flaky infrastructure, never to "get lucky" with a flaky test.
- Read the failed log first (`gh run view --log-failed`), not the whole log.
- Keep checks fast. Slow CI makes people skip it.

## Agentic POV (human in the loop)
- **What the agent does:** reads the failed log, fixes the code, pushes, and repeats until green.
  Many agent setups watch checks automatically.
- **Human checkpoint:** green CI is necessary but **not sufficient**. The human still reviews.
- **Risk:** an agent "fixing" a red check by deleting or weakening the test, or by editing
  the workflow. Watch for diffs in `test/` and `.github/workflows/`. CODEOWNERS on
  `.github/` (lesson 05) forces a human look at those.
- Guardrails: `permissions: contents: read` in workflows, and secrets aren't available to
  workflows triggered from forks.

## Try it
1. Break a test on purpose:
   ```bash
   git switch main && git pull && git switch -c fix/break-slugify
   sed -i '' 's/.toLowerCase()/.toUpperCase()/' src/slugify.ts   # Linux: sed -i
   git commit -am "refactor: tweak slugify (oops)" && git push -u origin HEAD
   gh pr create --title "refactor: tweak slugify" --body "Breaks a test on purpose"
   ```
2. Watch the checks. Wait ~5 s after pushing, or you'll see "no checks reported":
   ```bash
   gh pr checks --watch --interval 10
   ```
3. Read only the failure:
   ```bash
   RUN=$(gh run list --branch fix/break-slugify --limit 1 --json databaseId --jq '.[0].databaseId')
   gh run view $RUN --log-failed | grep -iE "expected|actual"
   ```
4. Re-run only the failed job (it fails again, because the code is still wrong):
   `gh run rerun $RUN --failed`. On the web: **Checks** tab → **Re-run failed jobs**.
5. Fix it with a new commit, and watch it turn green:
   ```bash
   git revert --no-edit HEAD && git push
   gh pr checks --watch --interval 10
   ```

## What to observe
- PR **Checks** tab: both jobs, the red ✗, then a green ✓ on the newest commit.
- PR **Commits** tab: each commit has its own status icon.
- **Actions** tab: runs grouped by workflow, with "Re-run" attempts (#2).
- `gh run list --limit 5`.

## Cleanup / reset
```bash
gh pr close fix/break-slugify --delete-branch
git switch main && git branch -D fix/break-slugify
```
