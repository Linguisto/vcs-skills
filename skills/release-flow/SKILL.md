---
name: release-flow
description: Prepare SemVer releases, changelogs, tag checks, and Git hooks with git-cliff. Use for version bumps, release preparation, and tag validation.
---

# Release flow

## Prepare a stable release

1. Identify the release branch using `gitflow`. Use `main` for a solo release. In team mode, prepare on `release/X.Y.Z` or `hotfix/*`, then land the release PR before tagging `main`.
2. Run `ci/release.sh prepare [X.Y.Z]`. The script uses the explicit version, the release branch's version, or git-cliff's calculated bump, in that order. Review the version file, lockfile if applicable, and generated changelog.
3. Create the dedicated `chore(release): vX.Y.Z` commit. Run `ci/release.sh check-tag <tag> <rev>` and preview notes with `ci/release.sh notes <tag>`. The notes fallback requires checkout at the tagged commit.
4. Publish by pushing the validated tag when the user has authorized publishing. Verify the release job builds from the tagged commit and attaches any expected artifacts.

For a prerelease, use a SemVer prerelease tag such as `vX.Y.Z-rc.N`. The checker permits a prerelease on a work branch and warns on version-file mismatches.

## Tooling

Read [installation, options and troubleshooting](references/tooling.md) when installing the scripts or diagnosing a release. Use `release-github` or `release-forgejo` for workflows.
