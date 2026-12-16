---
name: gitflow
description: Plan Git branches and PR targets, write Conventional Commits, and prepare branches for merge in solo or team repositories.
---

# Gitflow

## Choose the branch

Check the repo's documented branching model first, then remote branches. Default to solo when there is no team flow. A long-lived `develop` indicates team flow. Follow any repo-specific naming contract and change modes only when requested.

| Work | Branch | Start and PR target |
| --- | --- | --- |
| Standalone change | `feature/<slug>` or `refactor/<slug>` | `main` in solo, `develop` in team |
| Multi-PR change | `epic/<id>` | Same base as a standalone change |
| Task within an epic | `story/<id>-<slug>` | Its epic |
| Production fix | `hotfix/<slug>` | `main` |
| Team release | `release/X.Y.Z` | Cut from `develop`, PR into `main` |

Use short kebab-case slugs. Branch names describe the work. Commit types describe the change and determine the version bump.

## Prepare and merge the PR

1. Keep a PR focused on one atomic task. Fold WIP, fixups and rework into **one Conventional Commit by default**. Keep multiple commits only when the changes are worth recording separately. Preserve breaking-change markers and footers.
2. Use `git rebase -i --autosquash <base>` on a branch you own and can safely rebase. If it is already published, update it with `--force-with-lease`. Sync shared branches such as `epic/*`, `develop` and `release/*` by merging.
3. Check the actual PR range. Wait for required checks on the final head and confirm required approvals. Use a **merge commit** on the forge. Squash, rebase and fast-forward merge methods are disabled.
4. After merge, delete the merged head branch, then update the local base and prune stale remote-tracking refs. Owners may make rare direct follow-ups permitted by branch protection.

## Read when needed

- [Solo workflow](references/solo.md) or [team workflow](references/team.md) for mode setup, integration and release branches.
- [Epics and stacked PRs](references/epics.md) when tasks depend on one another.
- [Conventional Commits and versioning](references/versioning.md) for commit subjects, the commit check script and hook, and release bumps.
- [Staging](references/staging.md) and [maintenance](references/maintenance.md) when the repo runs a staging environment or maintains an older release line.
- Use `repo-setup` to configure PR checks or apply this policy on the forge. Use `release-flow` to prepare and cut a release.
