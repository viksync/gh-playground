# 02 · Branches and naming conventions

## What it is
A branch is a movable pointer to a line of commits. Teams keep `main` always releasable
and do every change on a short-lived **topic branch** that becomes a pull request.

## When and why it's used
- One branch per issue or change, so each one can be reviewed, tested and reverted alone.
- Long-lived branches exist only for special cases, such as `release/0.1` (lesson 14).

## Human collaboration POV
- Common naming: `<type>/<issue>-<short-desc>`, for example `feat/1-reverse`,
  `fix/12-empty-input`, `docs/readme-typos`. The type mirrors commit prefixes (`feat`,
  `fix`, `docs`, `chore`, `ci`).
- Branch from an up-to-date `main`, keep the branch small, and delete it after merging.
- Mistakes: committing straight to `main`, months-old branches, one branch with many unrelated changes.

## Agentic POV (human in the loop)
- **What the agent does:** creates its own branch (often with a prefix such as `claude/…` or
  `agent/…`), commits, and pushes.
- **Human checkpoint:** none at the branch level. The safety comes from the agent **never
  pushing to `main`**, which a ruleset enforces (lesson 08), so all its work arrives as a PR.
- **Guardrails:** a branch prefix makes agent work easy to filter and clean up. A ruleset
  can block direct pushes to `main` even for admins.

## Try it
1. Create a branch **linked to the issue** from lesson 01 and check it out:
   ```bash
   git switch main && git pull
   gh issue develop <issue-number> --name feat/<issue-number>-reverse --checkout
   gh issue develop <issue-number> --list      # shows the linked branch
   ```
2. Make the change:
   ```bash
   cat > src/reverse.ts <<'EOF'
   /** Reverse text by characters: "abc" -> "cba". */
   export function reverse(text: string): string {
     return [...text].reverse().join("");
   }
   EOF
   cat >> test/textkit.test.ts <<'EOF'

   import { reverse } from "../src/reverse.ts";

   test("reverse flips characters", () => {
     assert.equal(reverse("abc"), "cba");
   });
   EOF
   npm test
   git add -A && git commit -m "feat: add reverse helper"
   git push -u origin HEAD
   ```

## What to observe
- `git branch -vv`: your branch tracks `origin/feat/<issue-number>-reverse`.
- The issue page, **Development** box in the sidebar: the branch is linked.
- github.com → **Code → branches** dropdown: the branch with an "ahead 1" count.

## Cleanup / reset
Keep the branch: lesson 03 opens a PR from it. To throw a branch away instead:
```bash
git switch main && git branch -D <branch> && git push origin --delete <branch>
```
