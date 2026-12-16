---
name: repo-setup
description: Set up or audit GitHub and Forgejo repositories for PR checks, release CI, Git hooks, and branch protection.
---

# Repository setup

1. Inspect the active workflow directory, existing checks and hooks, the default branch, and branch protection. Use `gitflow` to identify the repo's mode. For a setup or audit, report the gaps before changing configuration.
2. Adapt the [PR workflow](templates/pr-checks.yaml) to the project's existing lint and test commands. Check Conventional Commits from the PR event's actual base and head. Keep existing CI coverage and status context names stable.
3. Install `gitflow`'s commit check (`ci/commits.sh` and the `commit-msg` hook). If the repo publishes releases, use `release-flow` for release scripts, git-cliff and the tag hook, and `release-github` or `release-forgejo` for publishing automation. Reuse the repo's runner, image and secrets conventions.
4. Configure the forge with [settings commands and mode defaults](references/settings.md). Require only checks that appear on recent PRs. Apply changes to protection, approvals, merge settings or the default branch only when authorized for the repo.
5. Verify that the workflow runs for the intended PR targets and that local hook instructions match the installed paths.

Use `.github/workflows/` for new workflows. On Forgejo, an existing `.forgejo/workflows/` takes precedence. Treat a directory migration as a separate repo change.
