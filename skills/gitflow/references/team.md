# Mode: team

Someone besides the owner commits regularly. `develop` is the long-lived upstream; each
release gets a short-lived staging branch `release/X.Y.Z`; `main` is production.

```
feature/* refactor/* epic/*(story/*) ──▶ develop ──cut──▶ release/1.5.0 ──PR──▶ main ──tag v1.5.0
                                            ▲              (staging)              │
                                            └───────────── PR main → develop ◀────┘
hotfix/* ── from main ──▶ main ──tag──▶ PR main → develop (and → open release/*)
```

Everything from solo stays: merge commits, the PR commit check, epics with stories, hotfixes
from `main`.

## Flow

- **Work:** `feature/*`, `refactor/*`, `epic/*` start from `develop` and merge into `develop`.
  `story/*` start from their epic and merge into it.
- **Cut a release (to staging):** when `develop` holds what the next release should contain,
  `git switch -c release/1.5.0 develop && git push -u origin release/1.5.0`. The open release
  branch is what the staging environment runs (deploy on push to `release/**`, see
  [staging](staging.md)). Keep one release branch open at a time; feature work continues on `develop`.
- **Stabilize:** only fixes and docs go into the release branch: `feature/<slug>` from
  `release/1.5.0` with `fix:` commits → PR into `release/1.5.0`. Optional candidates: tag
  `v1.5.0-rc.N` on the release branch; release CI publishes a prerelease.
- **To production:**
  1. On the release branch: `ci/release.sh prepare` (the branch name supplies the version),
     commit `chore(release): v1.5.0` through a PR into the release branch.
  2. PR `release/1.5.0` → `main`, merge commit. The forge deletes the release branch.
  3. Tag `v1.5.0` on `main` and push the tag; release CI publishes it.
  4. PR `main` → `develop`, so the release commit and the stabilization fixes reach `develop`.
- **Hotfix:** `hotfix/<slug>` from `main` → PR into `main` → patch release from `main`
  (`release.sh prepare` on the hotfix branch before merging) → tag on `main` → PR `main` →
  `develop`, and `main` → the open `release/*` if there is one.
- Shared branches are synced by merging only: never rebase or force-push `develop`, a
  `release/*` or `main`. Between releases `main` equals the latest tag.

## Repo

- CI, hooks and forge settings: **repo-setup** (team column: `develop` protected too, default
  branch `develop`, 1 approval, PR checks on `main`, `develop`, `release/**`, `epic/**`). No
  rule on `release/*`: it must be deletable after its merge. `release.sh`'s `MAIN_BRANCH`
  stays `main`.
- Staging deploy: [deploy template](../templates/deploy.yaml) with `release/**` as the staging trigger.
- [CODEOWNERS example](../templates/CODEOWNERS): GitHub `.github/CODEOWNERS`; Forgejo `CODEOWNERS` in
  the root, `docs/` or `.forgejo/`. Map areas only where ownership really differs.
- [PR template](../templates/pull_request_template.md): `.github/pull_request_template.md`,
  which Forgejo reads too.
- **CONTRIBUTING.md**: branch types and their targets, the release path, Conventional Commits,
  local cleanup before the PR, merge commits, who releases. Link it from the README.
- Record `Branching model: team` in `CLAUDE.md` and mirror it in `CONTRIBUTING.md` when present.

## Switching a solo repo to team

1. `git switch -c develop main && git push -u origin develop`.
2. Protect `develop`, set it as the default branch, add review requirements (repo-setup).
3. Retarget open PRs from `main` to `develop` (except hotfixes).
4. Update the PR workflow triggers, add the staging deploy, CODEOWNERS / PR template /
   CONTRIBUTING.md, update the `CLAUDE.md` line. All of it through a PR into `develop`, then
   shipped with the first `release/X.Y.Z`.
