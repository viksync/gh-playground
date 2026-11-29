# 13 · Tags and releases

## What it is
A **tag** is a permanent name for a commit (`v0.1.0`). A **GitHub Release** wraps a tag with
notes and optional downloadable files. **Generated release notes** list every PR merged
since the previous release, grouped by label using `.github/release.yml`.

## When and why it's used
To ship a version users can pin, and to tell them what changed. Version tags follow
SemVer: `MAJOR.MINOR.PATCH`.

## Human collaboration POV
- Use **annotated** tags (`git tag -a`): they record who tagged and when.
- Good PR titles and labels *are* your changelog. Generated notes are only as good as they are.
- Never move or delete a published tag. Release a new patch version instead.

## Agentic POV (human in the loop)
- **What the agent does:** drafts the release (`--draft`), polishes the generated notes and
  suggests the next version from the labels (feature → minor, bug → patch).
- **Human checkpoint:** a human **publishes** the release. Publishing is outward-facing and
  hard to undo. Keep the agent's token unable to push tags, or protect `v*` tags with a tag ruleset.

## Try it
1. Tag the current `main` and push the tag:
   ```bash
   git switch main && git pull
   git tag -a v0.1.0 -m "textkit v0.1.0"
   git push origin v0.1.0
   ```
2. Create a release with generated notes (try `--draft` first if you want to preview it):
   ```bash
   gh release create v0.1.0 --title "v0.1.0" --generate-notes --verify-tag
   gh release view v0.1.0
   ```
   To preview notes *without* creating anything (handy before a real release):
   ```bash
   gh api repos/{owner}/{repo}/releases/generate-notes -f tag_name=v0.2.0 \
     -f target_commitish=main -f previous_tag_name=v0.1.0 --jq .body
   ```
3. Cut a **release branch** from the tag for lesson 14:
   ```bash
   git switch -c release/0.1 v0.1.0 && git push -u origin release/0.1
   git switch main
   ```

## What to observe
- github.com → **Releases**: the notes list `* <PR title> by @<author> in <PR link>`, grouped
  under the headings from `.github/release.yml` (*New features*, *Bug fixes*, …), and end
  with a **Full Changelog** compare link.
- `git show v0.1.0 | head -5`: the tagger, date and message of the annotated tag.
- `git describe --tags`: how far `main` is past the last tag.

## Cleanup / reset
Undo a *test* release (never a real one):
```bash
gh release delete v0.1.0 --yes --cleanup-tag
git tag -d v0.1.0
```
