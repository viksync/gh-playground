# 16 · Forks and the upstream contribution flow

> **Needs the second account.** You can't fork your own repo. Done as `unicode2929`
> (terminal 2), it shows the open-source flow: someone without write access contributes.
> To be realistic, they act as an outsider and never push to the original repo.

## What it is
A fork is your own copy of someone else's repo. You push branches to **your fork** (`origin`)
and open a PR into the original (**upstream**). This is how open source accepts outside contributions.

## When and why it's used
Open-source projects, and any repo where contributors don't have (or shouldn't have) write access.

## Human collaboration POV
- Remotes: `origin` = your fork, `upstream` = the original. Sync your fork's `main` before branching.
- Maintainers can push to your PR branch if "Allow edits by maintainers" is ticked (default).
- Workflows on PRs from forks run **without secrets** and with a read-only token. Public repos
  may also require a maintainer to **approve the workflow run** for first-time contributors.
- Read `CONTRIBUTING.md`, keep PRs focused, and don't open a PR from your fork's `main`.

## Agentic POV (human in the loop)
- An agent contributing to a third-party project should work **from a fork**. It never needs
  write access to upstream.
- Maintainers see more and more AI-generated PRs. The **"approve workflow runs"** step is a
  real human checkpoint: CI from an untrusted fork only runs after a maintainer looks at it.
- Etiquette: say in the PR that it was AI-assisted, and make sure a human stands behind it.

## Try it (as the second account, terminal 2 with `GH_CONFIG_DIR` set)
1. Fork and clone. The fork becomes `origin`, and gh adds `upstream`:
   ```bash
   gh repo fork viksync/gh-playground --clone --default-branch-only ~/gh-playground-fork
   cd ~/gh-playground-fork && git remote -v
   ```
2. Branch, change, push **to the fork**:
   ```bash
   git switch -c docs/fork-hello
   mkdir -p notes && echo "hello from a fork" > notes/fork.md && git add notes
   git commit -m "docs: hello from a fork" && git push -u origin HEAD
   ```
3. Open the PR upstream (gh finds the upstream repo; `--repo` makes it explicit):
   ```bash
   gh pr create --repo viksync/gh-playground --head unicode2929:docs/fork-hello \
     --title "docs: hello from a fork" --body "Contributed from a fork"
   ```
4. As the maintainer (account 1): `gh pr checkout <pr-number>` to try it locally, review it,
   and merge it. If GitHub shows **"Approve and run workflows"**, click it in the PR's checks area.
5. Keep the fork in sync (terminal 2):
   ```bash
   gh repo sync unicode2929/gh-playground          # or the "Sync fork" button on the fork page
   ```

## What to observe
- PR header: `unicode2929 wants to merge … from unicode2929:docs/fork-hello`.
- `git remote -v` in the fork: `origin` → unicode2929, `upstream` → viksync.
- **Checks**: whether the run waited for approval.

## Cleanup / reset
As account 2: `gh repo delete unicode2929/gh-playground --yes` (asks for the `delete_repo`
scope). Only delete the **fork**, never the upstream.
