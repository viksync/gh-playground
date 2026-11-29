# 01 · Issues

## What it is
An issue is a tracked unit of work: a bug, a feature request or a question. Labels classify
it, assignees say who owns it, milestones group it into a release, and issue templates make
reporters fill in the same fields every time.

## When and why it's used
- A user reports a bug, and the team triages it: label it, prioritize it, assign it.
- Planning: put issues into a milestone such as `v0.2` to track release progress.
- Every PR should point at an issue. `Closes #N` in the PR closes the issue on merge.

## Human collaboration POV
- **Triage:** new issues get a `triage` label (the templates add it). A maintainer confirms
  the issue, swaps in real labels and assigns someone.
- **Assign yourself before you start**, so two people don't fix the same thing.
- Keep the discussion on the issue, not in private chat. Decisions should be findable later.
- Common mistakes: vague titles ("it's broken"), one issue covering three problems,
  `Closes #N` in a commit on a branch that never reaches the default branch.

## Agentic POV (human in the loop)
- **What the agent does:** reads an issue as its task spec, asks clarifying questions in a
  comment, drafts a plan, and can file follow-up issues it discovers.
- **Human checkpoint:** a human decides *which* issues an agent may work on, often by adding
  a label such as `agent`. The human also owns priority and scope. An agent should never
  close or re-prioritize issues on its own judgment.
- **Risks:** prompt injection through issue text (an issue is untrusted input!), and agents
  filing noisy duplicate issues.
- **Guardrails:** opt-in by label, a token scoped to one repo, and a rule that the agent
  comments a plan and waits for a human 👍 before coding.

## Try it
1. Create a label and look at the defaults:
   ```bash
   gh label create triage --color FBCA04 --description "Needs a first look" --force
   gh label list
   ```
2. Check the milestone (`scripts/setup-repo.sh` created `v0.2`):
   ```bash
   gh api repos/{owner}/{repo}/milestones --jq '.[] | "\(.number) \(.title)"'
   ```
3. File an issue with a label, an assignee and a milestone:
   ```bash
   gh issue create --title "feat: add a 'reverse' command" \
     --body "textkit should reverse text: \`textkit reverse abc\` -> \`cba\`" \
     --label enhancement --label triage --assignee @me --milestone v0.2
   ```
4. Triage it (use the number that was printed):
   ```bash
   gh issue edit <issue-number> --remove-label triage --add-label "good first issue"
   gh issue comment <issue-number> --body "Plan: add src/reverse.ts + a test."
   ```
5. Try the issue **forms**: run `gh issue create --web`, or on github.com click
   **Issues → New issue** and pick *Bug report*. Look at the required fields, then cancel.
6. Keep this issue open. Lessons 02 and 03 close it with `Closes #<issue-number>`.

## What to observe
- `gh issue view <issue-number>`: labels, assignee, milestone, comments.
- github.com → **Issues → Milestones → v0.2**: the progress bar.
- `.github/ISSUE_TEMPLATE/*.yml`: how a form turns into required fields and default labels.

## Cleanup / reset
Nothing to clean up yet. Lesson 03 closes the issue. To discard an issue you don't need:
```bash
gh issue close <issue-number> --reason "not planned"
```
