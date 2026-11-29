# 10 · Merge conflicts

## What it is
A conflict happens when two branches change the **same lines** and git can't tell which to
keep. GitHub marks the PR **"This branch has conflicts that must be resolved"**, and someone
resolves it locally or in the web editor.

## When and why it's used
All the time on active repos. Small, short-lived PRs make conflicts rare and easy.

## Human collaboration POV
- The PR author resolves the conflict, because they know their change.
- Resolve by understanding *both* intents. Often the answer is a combination, not "mine" or "theirs".
- Run the tests after resolving. A clean textual merge can still be a broken program.
- The web editor only handles simple text conflicts. Anything else goes local.

## Agentic POV (human in the loop)
- **What the agent does:** rebases, reads both sides, writes a combined version and runs the tests.
- **Human checkpoint:** a conflict resolution is a **new decision** about behavior. Ask the
  agent to explain each resolved hunk in the PR, and review that diff specifically.
- **Risk:** an agent silently dropping the other side's change ("theirs wins"). Tests help
  only if they cover both changes.

## Try it
1. Make two PRs that edit the same line:
   ```bash
   git switch main && git pull
   git switch -c docs/usage-a
   sed -i '' 's#console.error("Usage: .*");#console.error("Usage: textkit <command> <text>");#' src/cli.ts   # Linux: sed -i
   git commit -am "docs: usage variant A" && git push -u origin HEAD
   gh pr create --title "docs: usage variant A" --body "Lesson 10, side A"

   git switch main && git switch -c docs/usage-b
   sed -i '' 's#console.error("Usage: .*");#console.error("usage: textkit slug|count TEXT");#' src/cli.ts
   git commit -am "docs: usage variant B" && git push -u origin HEAD
   gh pr create --title "docs: usage variant B" --body "Lesson 10, side B"
   ```
2. Merge side A (with approvals or auto-merge as your ruleset needs):
   `gh pr merge docs/usage-a --squash`
3. Side B now conflicts:
   ```bash
   gh pr view docs/usage-b --json mergeable,mergeStateStatus   # CONFLICTING / DIRTY
   gh pr update-branch docs/usage-b                            # X Cannot update PR branch due to conflicts
   ```
4. **Resolve locally** (rebase style):
   ```bash
   git switch docs/usage-b && git fetch origin && git rebase origin/main
   git status                       # "both modified: src/cli.ts"
   # Edit src/cli.ts: remove the <<<<<<< ======= >>>>>>> markers, keep one combined line
   npm test && git add src/cli.ts && git rebase --continue
   git push --force-with-lease
   ```
5. **Or resolve on the web** (try it on a second conflict): PR page → **Resolve conflicts** →
   edit the file in the browser → **Mark as resolved** → **Commit merge**. This creates a
   *merge commit* on your branch (main → branch). The ruleset still allows it, because the
   PR itself is squash- or rebase-merged.

## What to observe
- `git diff` while the conflict is unresolved shows both sides with `<<<<<<< HEAD` / `>>>>>>> <sha>`.
- After resolving: `gh pr view docs/usage-b --json mergeable` → `MERGEABLE`.
- `git log --oneline --graph -3` after the local rebase: linear, sitting on top of side A.

## Cleanup / reset
Merge or close side B: `gh pr close docs/usage-b --delete-branch`.
