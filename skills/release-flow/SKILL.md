---
name: release-flow
description: The user's release conventions — semver tags vX.Y.Z (prereleases vX.Y.Z-rc.N), Conventional Commits, releases triggered only by pushing a tag. Provides release.sh (next version from commits via git-cliff --bumped-version, writes the version file and CHANGELOG.md section, checks tags, prints release notes), cliff.toml, commits.sh (Conventional Commits check for the commit-msg hook and PR CI) and a pre-push tag check. Use whenever the user wants to prepare or cut a release, bump the version, tag a release, write or generate a changelog or release notes, set up git-cliff, enforce conventional commits, or add release CI — even if they only say "let's release" or "add release CI". The CI workflow itself comes from release-forgejo (Forgejo/Gitea) or release-github (github.com); set this skill's pieces up first.
---

# Release flow

The user's conventions:

- **Semver** with tags `vX.Y.Z`; prereleases `vX.Y.Z-rc.N` (also `-alpha.N`, `-beta.N`).
- **Conventional Commits**: `feat(scope)!: …`, and a `BREAKING CHANGE:` footer.
- **Release = pushing the tag.** CI runs only on tag pushes; branch pushes never release.
- **Branching**: see **gitflow**. Stable tags always sit on `main`. Solo mode: work branches →
  PR → `main` → tag on `main`, and the only direct push to `main` is the
  release commit. Team mode: `release/X.Y.Z` from `develop` carries the release commit and is
  merged into `main` by PR, then tagged there.

Release CI takes its notes from the git-cliff action with this `cliff.toml` (see repo-setup);
`release.sh notes` previews the same locally.

Don't pick CI runners, container images or volumes. Copy them from the repo's existing
workflows or leave `TODO(user)`; that's the user's domain.

## Files to install in a repo

| From this skill | To | Purpose |
|---|---|---|
| `scripts/release.sh` | `ci/release.sh` (or where the repo keeps CI scripts; then fix the paths in the hooks and workflows) | prepare / check / notes |
| `scripts/commits.sh` | `ci/commits.sh` | Conventional Commits check: `msg` for the hook (lets fixup!/squash! through), `range` for PR CI (strict) |
| `templates/cliff.toml` | `cliff.toml` | set the `default=` repo URL in `remote_url` |
| `templates/CHANGELOG.md` | `CHANGELOG.md` | only if the repo has none |
| `templates/githooks/commit-msg`, `pre-push` | `.githooks/` | `chmod +x`, then `git config core.hooksPath .githooks` (once per clone; tell the user) |

Then add the workflow from **release-forgejo** or **release-github**. CI needs `bash`, `git`,
`jq` (for JSON version files) and `git-cliff` (unless notes always come from CHANGELOG.md).
Mention these; don't change images to get them.

## release.sh

```bash
ci/release.sh prepare [X.Y.Z]        # version file + CHANGELOG section, nothing committed
ci/release.sh check                  # CI on a tag push; reads GITHUB_REF/GITHUB_SHA, writes GITHUB_OUTPUT
ci/release.sh check-tag <tag> <rev>  # pre-push hook
ci/release.sh notes <tag>            # release body
```

- **prepare** takes the version from the argument, else `git-cliff --bumped-version`:
  - fix → patch, feat → minor, breaking → major;
  - on 0.x, breaking → minor.
  It writes the version file (with `npm version` for package.json, so the lockfile follows). It
  inserts a generated `## [vX.Y.Z]` section at the top of CHANGELOG.md and prints the
  commit/tag/push commands. It refuses when that section or tag already exists. Review and
  polish the section before tagging, because it becomes the release body.
- **check** on a tag push:
  - the tag is semver;
  - a stable tag matches the version file **at the tagged commit** and is on `main`;
  - a prerelease can be on any branch and may come before `prepare` (a version-file mismatch
    is only a warning);
  - release notes exist.
  Any other ref: nothing to release (`isRelease=false`).
- **notes** prints the CHANGELOG.md section for the tag; an rc tag falls back to its X.Y.Z
  section. Otherwise it runs git-cliff, which needs HEAD on the tag (as in CI):
  - a stable tag gets `--current`;
  - an rc tag gets `--unreleased`, i.e. everything since the last stable tag.
- Settings via env:
  - `VERSION_FILE`: auto-detected from package.json, composer.json, buildspec.json,
    Cargo.toml, pyproject.toml or VERSION; `""` means the tag is the version (e.g. Go
    modules).
  - `RELEASE_BRANCHES`: an ERE of branches stable tags may sit on; default `^main$`. With the
    gitflow maintenance add-on use `^(main|support/[0-9]+\.[0-9]+)$`, in the workflow and in
    the pre-push hook.
  - `MAIN_BRANCH`, `CHANGELOG`, `CLIFF_CONFIG`.
  - `ALLOW_ANY_BRANCH=1` skips the branch check.
- Works with macOS `/bin/bash` 3.2 and Linux bash.

## Cutting a release

Feature PRs never bump the version. The release is its own commit. In solo mode it is made on
`main` at release time and pushed directly (admins bypass `main`'s protection, or the rule
exempts version files and CHANGELOG.md; see gitflow). In team mode run steps 1–2 on the
`release/X.Y.Z` (or `hotfix/*`) branch instead, merge it into `main` by PR, then tag on `main`
(step 3) and merge `main` back into `develop`:

1. `git switch main && git pull`, then `ci/release.sh prepare`. It prints the files it changed.
2. Review the diff and edit the CHANGELOG wording, then
   `git commit -am "chore(release): vX.Y.Z"`. These commits are left out of the notes.
3. `git tag -a vX.Y.Z -m vX.Y.Z && git push origin main vX.Y.Z`. The pre-push hook checks the
   tag, and the tag push starts the release CI.
4. For a prerelease, tag `vX.Y.Z-rc.N` on any branch instead and push only that tag. No
   `prepare` is needed first.

Forgotten `prepare`? Then the stable tag doesn't match the version file, and the pre-push hook
and CI reject it before anything is published. Exception: a feature PR that *is* the release
may carry the release commit; `prepare` warns but works on a branch.

Committing, tagging and pushing are outward-facing. Propose the commands and let the user run
them, or run them only when asked.

## Repos whose history isn't conventional

Older repositories may have pre-Conventional Commit subjects such as `m1.1: …`.
git-cliff then yields an **empty** section with exit code 0, so `prepare` stops with "no
conventional commits". Write that release's CHANGELOG section by hand
(`## [vX.Y.Z] - YYYY-MM-DD`). From then on, with the commit-msg hook installed, `prepare` works.
`notes` and `check` work either way.

## cliff.toml choices

- Groups, in order: Breaking changes, Features, Fixed, Changed, Documentation, CI,
  Miscellaneous, Reverted. The `<!-- N -->` prefixes set the order and are stripped from the
  output.
- Scopes are shown in bold (`**api:** Add sessions`).
- Release notes list the commits carrying the changes and skip merge commits. The
  `Feature/foo (#12)` preprocessors normalize legacy GitHub squash subjects.
- `chore(release): …` commits are skipped.
- The commit-msg hook accepts temporary fixups during development. The PR check
  (`ci/commits.sh range`) enforces Conventional Commits and rejects leftover fixups.
  Follow **gitflow** when preparing the commits for merge.
- `tag_pattern` matches stable tags only. rc tags are therefore not release boundaries: the
  `vX.Y.Z` section covers the whole cycle, and `--bumped-version` ignores rc tags.
- `[bump]`: on 0.x a breaking change bumps the minor. Going to 1.0.0 is a decision:
  `release.sh prepare 1.0.0`.

## Pitfalls

- **Empty notes** with non-conventional history (see above).
- **Non-GitHub remote**: the template's `commit.remote.pr_number` can make git-cliff call the
  GitHub API, get a 404 and panic. `release.sh` always passes `--offline`; do the same for
  manual runs on Forgejo.
- `--latest` means the newest tag in the repo, not the one HEAD is on. Use `--current` (as
  `release.sh` does), so re-running an old tag doesn't publish a newer tag's notes.
- CI checkout needs `fetch-depth: 0` and `fetch-tags: true`. Without them the "on main?" check
  has no branches and git-cliff has no tags.
- An annotated tag's sha is the tag object, not a commit. `release.sh` peels it (`^{commit}`);
  keep that if you edit the script.
