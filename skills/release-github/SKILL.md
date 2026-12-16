---
name: release-github
description: Release CI for github.com repositories — GitHub Actions workflow triggered by pushing a vX.Y.Z / vX.Y.Z-rc.N tag that turns it into a GitHub Release (CHANGELOG/git-cliff notes, build-matrix artifacts, checksums), or a manual "release" button that tags from package.json; optional Slack notifications. Use whenever the user wants to set up or fix release CI, release workflows, softprops/action-gh-release, publishing build artifacts or firmware to GitHub Releases, or a "build in production mode and release" workflow for a repo on github.com — even if they only say "add release CI". Uses release-flow's release.sh and hooks; for Forgejo or Gitea use release-forgejo.
---

# Release CI on GitHub

The release standard (version check, git-cliff action notes, clean build artifacts) and the PR checks and protection come from **repo-setup**; branch rules from **gitflow**. Set up **release-flow** first: the workflows call `ci/release.sh`.

Templates:
- `templates/release-on-tag.yaml` — default, same flow as the Forgejo one. Only tag pushes
  trigger it: `vX.Y.Z` on main publishes a release, and `vX.Y.Z-rc.N` on any branch publishes a
  prerelease.
- `templates/release-dispatch.yaml` — a "Run workflow" button on main for apps where nobody
  tags by hand. It reads the version from package.json, refuses an existing tag, builds, then
  creates the tag. The notes come from the CHANGELOG section that `release.sh prepare` wrote.
- `templates/slack-steps.yaml` — notification steps to paste in, if the repo already has
  `SLACK_BOT_TOKEN` + `vars.SLACK_CHANNEL_ID`.

## Steps

1. **Confirm the host**: `git remote -v` shows github.com. Use release-forgejo for Forgejo and Gitea.
2. **Pick the trigger**: tag push (libraries, firmware, CLIs) or dispatch (apps). Ask if unclear.
3. **Runner is the user's call**: copy `runs-on` from the repo's workflows, else leave
   `TODO(user)`.
4. **Decision points**: `VERSION_FILE` (auto-detected); build matrix or notes-only (drop
   `build`, the download step and `files:`); extra gates (tests) before publishing; required
   secrets for dispatch builds (the "Validate required secrets" step fails early with the
   missing name).
5. Write the files. List secrets and variables in the header comment.
6. Test with an rc tag, then delete the test prerelease and its tag. Before tagging, run
   `ci/release.sh notes vX.Y.Z` locally to see the body.

## Pitfalls

- `permissions: contents: write` is needed on the job that creates the release or the tag.
- Checkout needs `fetch-depth: 0` + `fetch-tags: true` for the "on main?" check and git-cliff.
- Notes come from `orhun/git-cliff-action@v4` (its `content` output). The check job still
  installs git-cliff with `pipx` because `release.sh check` verifies notes exist.
- Tags created with the default `GITHUB_TOKEN` (dispatch flow) **do not trigger** other
  workflows. That's why build and release live in the same dispatch workflow.
- Upload and download artifact actions must use the same major version.
- softprops/action-gh-release updates an existing release for the same tag, so re-runs are
  safe. It doesn't remove stale assets with other names.
- Repo mirrored to Forgejo? `actions/upload-artifact` v4+ fails there; see release-forgejo.
