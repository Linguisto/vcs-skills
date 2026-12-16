# Release tooling

## Install in the target repo

| Resource | Destination |
| --- | --- |
| [release.sh](../scripts/release.sh) and [commits.sh](../scripts/commits.sh) | `ci/` |
| [cliff.toml](../templates/cliff.toml) | Repo root. Configure the repository URL. |
| [CHANGELOG.md](../templates/CHANGELOG.md) | Repo root if the project has no changelog |
| [commit-msg](../templates/githooks/commit-msg) and [pre-push](../templates/githooks/pre-push) | `.githooks/`. Make them executable and document `git config core.hooksPath .githooks`. |

Adjust paths if the repo already keeps CI scripts and hooks elsewhere. The tools need Bash and Git, git-cliff for generated notes and version bumps, and jq for JSON version files. The hook accepts temporary fixups. The PR range check rejects them.

## Commands and environment

- `prepare [X.Y.Z]` updates the version and changelog, using npm for a Node package so its lockfile stays in sync. It refuses a duplicate tag or changelog section.
- `check` reads the CI ref and SHA, validates the release, and writes outputs to `GITHUB_OUTPUT`. A non-tag event returns `isRelease=false`.
- `check-tag <tag> <rev>` validates a prospective release tag, including the version file at the tagged commit. It peels annotated tags to commits.
- `notes <tag>` prefers a matching changelog section. A prerelease may use the stable version's section. The fallback uses git-cliff at the tagged commit, with `--current` for stable tags and `--unreleased` for prereleases.

Use `VERSION_FILE` to override detection. Set it to an empty string when the tag is the version. `RELEASE_BRANCHES` overrides the branch allowlist. For maintained lines, coordinate the pattern in CI and the pre-push hook. `MAIN_BRANCH`, `CHANGELOG` and `CLIFF_CONFIG` override repository paths or defaults. The branch-check bypass is `ALLOW_ANY_BRANCH=1`.

## Troubleshoot

- Fetch full history and tags in the release checkout so Git can verify branch ancestry and git-cliff can find boundaries.
- Stable tags define changelog boundaries. Prerelease tags do not. Use `--current` for a specific old stable tag. `--latest` may select a different release.
- When legacy commit subjects yield empty notes, write that release's changelog section and use Conventional Commits going forward.
- The template skips merge and release-preparation commits and normalizes legacy GitHub squash subjects. On Forgejo, use git-cliff offline to avoid GitHub API lookups. The script already supplies this option.
