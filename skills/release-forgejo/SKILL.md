---
name: release-forgejo
description: Release CI for repositories on Forgejo or Gitea — a workflow triggered only by pushing a vX.Y.Z / vX.Y.Z-rc.N tag that validates the tag (version file, stable tag on main), builds, collects files with SHA-256 checksums and creates-or-updates the Forgejo release with CHANGELOG/git-cliff notes through the API. Use whenever the user wants to set up or fix release CI, a release workflow, publishing releases/assets, or tag checks for a Forgejo or Gitea repository — even if they just say "add release CI" or "make tags publish a release". Uses release-flow's release.sh and hooks; use release-github for github.com repos.
---

# Release CI on Forgejo

The release standard (version check, git-cliff action notes, clean build artifacts) and the PR checks and protection come from **repo-setup**; branch rules from **gitflow**. Set up **release-flow** first:
the workflow calls `ci/release.sh` for every check and for the notes.

Template: `templates/release.yaml`. Its jobs:
- `check` runs `release.sh check`.
- `build` uploads its files.
- `release` collects the files, writes `CHECKSUMS.txt` and the notes, then creates or updates
  the release.

Only tag pushes trigger it: `vX.Y.Z` on main publishes a release, and `vX.Y.Z-rc.N` (or
alpha/beta) on any branch publishes a Forgejo prerelease.

## Steps

1. **Confirm the host.** Check the remote with `git remote -v` and the active Forgejo account with `fj auth status`.
2. **Workflow folder: `.github/workflows/`.** Forgejo runs it natively, and the user keeps
   workflows there on both forges. Forgejo reads `.forgejo/workflows/` instead if it exists and
   then *ignores* `.github/workflows/`, so never create it; for a repo that has one, propose
   moving its workflows into `.github/workflows/`.
3. **Runner and container are the user's call.** Copy `runs-on`/`container` verbatim from the
   repo's existing workflows, or leave the `TODO(user)` markers and say so.
4. **Decision points:**
   - *Version file*: `release.sh` auto-detects it. Set `VERSION_FILE` in the check step's env
     when there are several, or `""` when the tag is the version.
   - *Artifacts or none*: keep the build job and the collect step, or delete both for a
     notes-only release. Forgejo attaches the source archives either way.
   - *Extra gates*: if the repo has CI checks (tests, generated files up to date), run them in
     `check` or `build` too. Otherwise an untested commit can be released.
5. Write the file. Document secrets in the header comment; `RELEASE_TOKEN` is optional.
6. **Test** with an rc tag (`vX.Y.Z-rc.1`, any branch). Inspect the prerelease, then delete it
   and the tag. Before tagging, run `ci/release.sh notes vX.Y.Z` locally to see the body.

## Why it's shaped this way

- **Idempotent release step.** It looks the release up by tag and PATCHes it, or else POSTs a
  new one. Same-name assets are deleted, then re-uploaded. Re-running a failed workflow repairs
  the release.
- **`!cancelled() && needs.build.result != 'failure'`** lets skipped optional build jobs through.
- **`RELEASE_TOKEN || github.token`**: the automatic token usually can create releases.
- The JSON body is built with `jq --rawfile`/`--arg`, never by string interpolation, because
  notes contain quotes, backticks and newlines.

## Pitfalls

- `actions/upload-artifact` / `download-artifact` **v4+ refuse non-GitHub hosts**. Use
  `https://code.forgejo.org/forgejo/upload-artifact@v5` and
  `https://code.forgejo.org/forgejo/download-artifact@v7`. `actions/checkout` and `actions/cache`
  work as-is.
- **`.github/workflows` is ignored once `.forgejo/workflows` exists**, so never create the
  latter; migrate a repo that has it.
- git-cliff against a Forgejo remote: always `--offline`, otherwise it may hit the GitHub API,
  get a 404 and panic. The template passes it to the git-cliff action (used by its full URL,
  `https://github.com/orhun/git-cliff-action@v4`); `release.sh` does it too. Verify the action
  runs on the repo's runner with the first rc tag.
- See release-flow for the changelog pitfalls (empty notes, `--latest` vs `--current`).
