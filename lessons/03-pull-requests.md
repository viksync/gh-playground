# 03 · Pull requests

## What it is
A pull request (PR) proposes merging one branch into another. It holds the description,
the diff, the review and the CI checks in one place. A **draft** PR is visibly
work in progress: it can't be merged and doesn't request reviews.

## When and why it's used
- Every change to `main` goes through a PR, even in solo projects. It's your record of *why*.
- Open a **draft** early to get CI running and to show direction; mark it **ready** when
  you want a review.

## Human collaboration POV
- A good description: *what* changed, *why* (with `Closes #N`), *how to test*. The PR
  template (`.github/pull_request_template.md`) pre-fills this.
- Keep PRs small (< ~400 lines). Self-review your diff before requesting review.
- `Closes`/`Fixes`/`Resolves #N` closes the issue only when the PR merges **into the
  default branch**.

## Agentic POV (human in the loop)
- **What the agent does:** opens the PR, often as a **draft**, writes the description, links
  the issue and says it was AI-authored (the template has a checkbox for this).
- **Human checkpoint:** a human reads the diff and moves the PR from draft to ready, or the
  agent marks it ready and a human must still approve (lesson 08).
- **Risks:** confident descriptions that don't match the diff. Check the diff, not the prose.
- **Guardrails:** agent PRs start as drafts, carry an `agent` label, and the agent has no
  merge permission at all.

## Try it
1. From the branch in lesson 02, open a **draft** PR linked to the issue:
   ```bash
   gh pr create --draft --title "feat: add reverse command" \
     --body "Adds \`reverse\`. CLI wiring still TODO.

   Closes #<issue-number>" \
     --label enhancement --milestone v0.2 --assignee @me
   gh pr view --json number,isDraft,closingIssuesReferences \
     --jq '{number,isDraft,closes:[.closingIssuesReferences[].number]}'
   ```
   To start from the PR template instead, use `--body-file .github/pull_request_template.md`
   and edit it, or open the PR on the web (`gh pr create --web`).
2. Finish the work:
   ```bash
   python3 - <<'EOF'
   p='src/cli.ts'; s=open(p).read()
   s=s.replace('import { countWords } from "./wordcount.ts";','import { countWords } from "./wordcount.ts";\nimport { reverse } from "./reverse.ts";')
   s=s.replace('  default:','  case "reverse":\n    console.log(reverse(text));\n    break;\n  default:')
   s=s.replace('<slug|count>','<slug|count|reverse>')
   open(p,'w').write(s)
   EOF
   node src/cli.ts reverse hello        # -> olleh
   git commit -am "feat: wire reverse into CLI" && git push
   ```
3. Mark it ready: `gh pr ready`
4. Leave it open for lesson 04 (code review). If you're working solo, merge it now with
   `gh pr merge --squash`.

## What to observe
- PR page: the "Draft" badge, then the timeline event "marked this pull request as ready for review".
- The sidebar **Development** section shows the linked issue.
- Once merged: `gh issue view <issue-number> --json state,stateReason` → `CLOSED / COMPLETED`.

## Cleanup / reset
`gh pr close <pr-number> --delete-branch` throws a PR away without merging. The linked issue stays open.
