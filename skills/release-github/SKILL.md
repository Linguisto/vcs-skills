---
name: release-github
description: Build or repair GitHub Actions workflows that publish tagged or manually dispatched GitHub Releases with notes and build artifacts.
---

# GitHub release CI

Choose a template after confirming the repository is on GitHub and has the scripts from `release-flow`.

- [Tag workflow](templates/release-on-tag.yaml) for CI triggered by a pushed tag.
- [Manual dispatch](templates/release-dispatch.yaml) when the project explicitly uses a release button that reads `package.json` and creates the tag. Keep building and publishing in this workflow because its default `GITHUB_TOKEN` does not trigger a second tag workflow.
- [Slack steps](templates/slack-steps.yaml) only for projects already configured to send release notifications.

Reuse the existing runner, build, test and secret configuration. For notes-only releases, omit build and artifact collection together. Match upload and download artifact-action versions.

Keep checkout history and tags available for tag validation and git-cliff. Give the publishing job `contents: write`. Preview the notes, and use an authorized prerelease to verify the selected path and its artifacts. Reruns update the release for the same tag, so check for obsolete differently named assets if the artifact naming changed.
