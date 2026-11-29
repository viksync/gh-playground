# 15 · Stacked PRs

## What it is
A stacked PR uses **another PR's branch as its base** instead of `main`. You split a big
change into reviewable layers: PR 1 → `main`, PR 2 → PR 1's branch, and so on.

## When and why it's used
A feature needs a refactor first. Ship the refactor for review now and keep building on it,
without waiting for PR 1 to merge.

## Human collaboration POV
- Each PR's diff shows only its own layer, so reviews are smaller.
- Merge **bottom-up**. When PR 1 merges and its branch is deleted, GitHub **retargets** PR 2
  to `main`, but only if the branch is deleted by the repo setting **"Automatically delete
  head branches"** (on here via `scripts/setup-repo.sh`).
- **Tested gotcha:** deleting PR 1's branch any other way (`gh pr merge --delete-branch`
  with the setting off, or a manual delete) **closed** PR 2 instead of retargeting it.
  Safe option: retarget first with `gh pr edit <top-pr> --base main`.
- After PR 1 is *squash*-merged, PR 2 still contains PR 1's original commits. Rebase them away.
- Tools such as Graphite, `git-spice` and `ghstack` automate this. Plain git + gh works fine for 2–3 layers.

## Agentic POV (human in the loop)
- Ask the agent to deliver big work **as a stack**: each layer small enough for a real review.
- **Human checkpoint:** review and approve each layer. The agent then does the boring
  restacking (rebases, retargets, force-with-lease pushes).
- Risk: the agent restacking onto the wrong base. Check the "into" branch on every PR.

## Try it
1. Build a two-layer stack:
   ```bash
   git switch main && git pull && git switch -c stack/1-upper
   printf 'export function upper(text: string): string {\n  return text.toUpperCase();\n}\n' > src/upper.ts
   git add -A && git commit -m "feat: add upper helper" && git push -u origin HEAD
   gh pr create --title "stack 1/2: upper helper" --body "Bottom of the stack"

   git switch -c stack/2-upper-cli
   sed -i '' 's#import { reverse } from "./reverse.ts";#&\nimport { upper } from "./upper.ts";#; s#  default:#  case "upper":\n    console.log(upper(text));\n    break;\n  default:#' src/cli.ts   # Linux: sed -i
   node src/cli.ts upper hi                    # -> HI
   git commit -am "feat: wire upper into CLI" && git push -u origin HEAD
   gh pr create --base stack/1-upper --title "stack 2/2: upper CLI command" --body "Depends on stack 1/2"
   gh pr list --json number,headRefName,baseRefName --jq '.[]|"\(.number) \(.headRefName) -> \(.baseRefName)"'
   ```
   (Needs `src/reverse.ts` from lessons 02–03. If you skipped those, anchor the sed on the `wordcount` import instead.)
2. Merge the bottom PR **without** `--delete-branch` (the repo setting deletes it):
   ```bash
   gh pr merge stack/1-upper --squash        # or --auto
   gh pr view stack/2-upper-cli --json baseRefName --jq .baseRefName   # -> main (give it a few seconds)
   ```
3. Drop the now-duplicate bottom commit from the top branch:
   ```bash
   git fetch origin --prune && git switch stack/2-upper-cli
   git rebase --onto origin/main HEAD~1       # keep only the top layer's 1 commit
   git push --force-with-lease
   gh pr merge --squash                       # after checks/approval
   ```

## What to observe
- The top PR's header: "wants to merge into `stack/1-upper`" → later "into `main`".
- The top PR's **Files changed** shows only `cli.ts`, never `upper.ts`.
- Timeline: "changed the base branch from stack/1-upper to main".

## Cleanup / reset
`git switch main && git pull && git branch -D stack/1-upper stack/2-upper-cli`
