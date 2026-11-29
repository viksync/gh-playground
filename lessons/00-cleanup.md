# 00 · Cleanup: delete the whole playground

Do this **only when you're done** with every lesson. Deleting a repo is permanent: issues,
PRs, releases, Actions history and stars all go away. Nobody ran this for you.

## 1. Things that live outside the repo
```bash
# Projects board from lesson 18 (if you made one)
gh project list --owner @me
gh project delete <project-number> --owner @me

# The second account's fork from lesson 16 (run as unicode2929, terminal 2)
gh repo delete unicode2929/gh-playground --yes

# The second account's separate gh config (terminal 2 setup from the README)
rm -rf "$HOME/.config/gh-second"
```

## 2. Delete the repo
`gh repo delete` needs the `delete_repo` scope. Your token already has it.
```bash
gh repo delete viksync/gh-playground          # asks you to type the name to confirm
```
Or on the web: **Settings → General → Danger Zone → Delete this repository**.

Deleted repos can usually be restored for 90 days: **your profile → Settings →
Repositories → Deleted repositories**.

## 3. Local clones
```bash
rm -rf ~/gh-playground-second ~/gh-playground-fork
# and this folder, if you don't want to keep the lessons
```

## Softer alternative: reset instead of delete
To run the lessons again without deleting anything:
```bash
# remove the ruleset so you can reset main
gh api repos/{owner}/{repo}/rulesets --jq '.[] | "\(.id) \(.name)"'
gh api -X DELETE repos/{owner}/{repo}/rulesets/<ruleset-id>
# delete releases + tags, then every branch except main
gh release list --json tagName --jq '.[].tagName' | xargs -n1 -I{} gh release delete {} --yes --cleanup-tag
git ls-remote --heads origin | awk '{print $2}' | sed 's#refs/heads/##' | grep -vx main \
  | xargs -n1 git push origin --delete
```
PR and issue numbers keep counting up. Closed PRs can't be deleted, only the whole repo can.
