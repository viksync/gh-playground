# 14 · Cherry-picks and backports

## What it is
`git cherry-pick <sha>` copies one commit onto another branch. A **backport** cherry-picks a
fix from `main` onto a maintained release branch (`release/0.1`) so you can ship a patch
release (`v0.1.1`) without shipping all the new features.

## When and why it's used
Users are on `v0.1.x` and a bug fix lands on `main`. The fix must reach them, the
unreleased features must not.

## Human collaboration POV
- Fix on `main` first, then backport. Never fix only on the release branch, or the bug comes
  back in the next release.
- Use `cherry-pick -x`: it adds `(cherry picked from commit <sha>)`, so the link is traceable.
- Backport PRs target the release branch and have a recognizable title: `[release/0.1] …`.
- Label PRs `backport` so nobody forgets one.

## Agentic POV (human in the loop)
- Backports are mechanical, so they're a great agent task: find the squash commit, cherry-pick
  it, resolve small conflicts, open the PR against the right base.
- **Human checkpoint:** deciding *what* gets backported (risk vs. value), and reviewing any
  conflict resolution. Old branches differ, so a clean pick can still be wrong.
- Check: the PR **base** must be `release/0.1`, not `main`. Look at the "into" line in the PR header.

## Try it
1. Land a fix on `main`:
   ```bash
   git switch main && git pull && git switch -c fix/empty-input
   python3 - <<'EOF'
   p='src/cli.ts'; s=open(p).read()
   s=s.replace('const text = rest.join(" ");','const text = rest.join(" ");\n\nif (command && text === "") {\n  console.error("textkit: missing <text>");\n  process.exit(2);\n}')
   open(p,'w').write(s)
   EOF
   node src/cli.ts slug; echo "exit=$?"          # -> exit=2
   git commit -am "fix: exit 2 when text is missing" && git push -u origin HEAD
   gh pr create --title "fix: exit 2 when text is missing" --body "Needs backport" --label bug --label backport
   gh pr merge --squash --auto
   ```
2. Once merged, backport it:
   ```bash
   FIX=$(gh pr view fix/empty-input --json mergeCommit --jq .mergeCommit.oid)
   git fetch origin
   git switch -c backport/fix-empty-input origin/release/0.1
   git cherry-pick -x $FIX
   git push -u origin HEAD
   gh pr create --base release/0.1 --title "[release/0.1] fix: exit 2 when text is missing" \
     --body "Backport of the fix (cherry-picked with -x)." --label bug
   gh pr merge --squash          # after checks; release/0.1 isn't protected here
   ```
3. Ship the patch release from the release branch:
   ```bash
   git fetch origin
   git tag -a v0.1.1 origin/release/0.1 -m "textkit v0.1.1"
   git push origin v0.1.1
   gh release create v0.1.1 --target release/0.1 --generate-notes --notes-start-tag v0.1.0 --latest=false
   ```

## What to observe
- `git log -1 --format=%B` on the backport commit ends with `(cherry picked from commit <sha>)`.
- `git log --oneline --graph main origin/release/0.1 -6`: the same fix, two SHAs, on two lines of history.
- Releases page: v0.1.1's notes list only the backport PR. "Latest" stays on the newest main release.

## Cleanup / reset
Delete test releases with `gh release delete v0.1.1 --yes --cleanup-tag`. Keep `release/0.1`
or delete it: `git push origin --delete release/0.1`.
