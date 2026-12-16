---
name: release-forgejo
description: Build or repair tag-triggered release workflows on Forgejo or Gitea, including changelog notes, artifacts, and checksums.
---

# Forgejo release CI

1. Confirm the target forge from the Git remote. Install the release scripts from `release-flow`, then adapt the [release workflow](templates/release.yaml) in the repo's active workflow directory.
2. Reuse the runner, container and project build commands. Validate the tagged commit and run existing release gates before publishing. For notes-only releases, omit build and artifact collection together.
3. Keep the template's Forgejo-compatible artifact actions and git-cliff `--offline`. Use the repository workflow token where sufficient. Document any additional release token.
4. Preserve idempotence when adapting the publishing step. Look up the tag's release before creating or updating it, replace same-name assets, and construct JSON with `jq` so multiline notes stay intact.
5. Preview notes locally. When authorized to publish a test release, use a prerelease tag and verify the release body, assets and checksums.

Forgejo loads `.github/workflows/` only when `.forgejo/workflows/` is absent. See [Forgejo Actions](https://forgejo.org/docs/latest/user/actions/overview/) for workflow discovery.
