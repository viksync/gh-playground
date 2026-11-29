#!/usr/bin/env bash
# One-time setup of repo settings, labels and milestone for the playground.
# Safe to re-run. Usage: scripts/setup-repo.sh            (repo = current gh repo)
#                        scripts/setup-repo.sh owner/repo
set -euo pipefail
REPO="${1:-$(gh repo view --json nameWithOwner --jq .nameWithOwner)}"

echo "Configuring $REPO"
gh api -X PATCH "repos/$REPO" \
  -F allow_merge_commit=true -F allow_squash_merge=true -F allow_rebase_merge=true \
  -F allow_auto_merge=true -F allow_update_branch=true -F delete_branch_on_merge=true \
  --jq '"settings ok: auto_merge=\(.allow_auto_merge) update_branch=\(.allow_update_branch)"'

label() { gh label create "$1" --color "$2" --description "$3" --repo "$REPO" --force >/dev/null && echo "label: $1"; }
label triage       FBCA04 "Needs a first look"
label agent        5319E7 "Work done or proposed by an AI agent"
label dependencies 0366D6 "Dependency updates"
label backport     C2E0C6 "Needs a cherry-pick to a release branch"

if ! gh api "repos/$REPO/milestones" --jq '.[].title' | grep -qx "v0.2"; then
  gh api "repos/$REPO/milestones" -f title="v0.2" -f description="Next small release" --jq '"milestone: \(.title)"'
fi
echo "Done. Rulesets are NOT created here: lesson 08 does that on purpose."
