---
name: gitflow
description: The user's git branching model, versioning and forge settings — semver from Conventional Commits; branches feature/*, epic/* with story/*, hotfix/* from main, refactor/*; solo repos keep only main, team repos add develop (upstream) and release/X.Y.Z (staging); merge commits only. Detects and records a repo's mode, names branches, says where each starts and merges; CI and forge settings live in repo-setup. Use when the user sets up a repo, creates or names a branch, plans an epic and stories, needs a production hotfix, asks how to branch, merge or release, which version is next or how to write a commit message, adds a collaborator, introduces develop/release branches, staging or maintained old versions, or asks about gitflow or squash vs merge — even if they just say "set up the repo", "start a branch for X" or "we're a team now". Release mechanics live in release-flow.
---

# Gitflow

## Branch types

| Branch | Use for | Commit types inside |
|---|---|---|
| `feature/<slug>` | one standalone change that fits in one PR | `feat`, plus `fix`/`test`/`docs` around it |
| `epic/<id>` | a big change that needs several PRs; integration branch only, no direct work | merge commits of its stories |
| `story/<id>-<slug>` | one decomposed piece of an epic; `<id>` is the epic's id (`epic/sys03-d33` → `story/sys03-d33-t19-shared-observation`) | any |
| `refactor/<slug>` | a big rework of existing functionality (restructuring, replacing an implementation, migrating an API) | `refactor`, `perf`, plus the `feat!`/`fix` it entails |
| `hotfix/<slug>` | an urgent fix for what runs in production; always from `main` | `fix` |
| `develop` | team mode only: long-lived upstream; all work branches start from it and merge into it | merge commits |
| `release/X.Y.Z` | team mode only: the staging branch for one release, cut from `develop`, deployed to staging while it's open, merged into `main`, then deleted | merge commits, stabilization fixes, the release commit |
| `main` | production; every stable tag `vX.Y.Z` sits on it | merge commits, release commits |

Slugs are short kebab-case. Pick by size, not by commit type: a `refactor/` that needs
several PRs becomes `epic/<id>` with `story/` branches; a feature that turns out small stays a
`feature/`. No other prefixes (`feat/`, `fix/`, `chore/`, `bugfix/`, user-named branches):
a non-urgent bug fix is a `feature/` branch with `fix:` commits.

## Modes

**solo** (default): one maintainer, only `main` is long-lived.
**team**: someone else commits regularly; `develop` (upstream) → `release/X.Y.Z` (staging) →
`main` (production).

| Branch | solo: from → into | team: from → into |
|---|---|---|
| `feature/*`, `refactor/*` | `main` → `main` | `develop` → `develop` |
| `epic/*` | `main` → `main` | `develop` → `develop` |
| `story/*` | its `epic/*` → that epic | its `epic/*` → that epic |
| `release/X.Y.Z` | not used | `develop` → `main`, then tag; then merge `main` into `develop` |
| fix found on staging | not applicable | `feature/*` from the open `release/X.Y.Z` → that release branch |
| `hotfix/*` | `main` → `main`, then tag | `main` → `main`, then tag; then merge `main` into `develop` (and into an open `release/X.Y.Z`) |

Details per mode: `references/solo.md`, `references/team.md`. Never move a repo between modes
on your own; going solo → team is the user's call, and team → solo is never automatic.

## Rules in every mode

1. **Every change through a PR**, even solo. The owner's rare direct follow-up commits to
   `main` (a typo, a forgotten file, the release commit) are acceptable; the forge lets
   admins bypass the protection for exactly that (repo-setup).
2. **Merge commits only** (`--no-ff`). Squash, rebase and fast-forward merges are off on the
   forge. Squash breaks stories stacked on an epic and branches stacked on each other.
3. **Compact the PR branch before merging.** Fold WIP, fixups and rework into the
   commits they belong to. A PR normally delivers one atomic task in one Conventional
   Commit. Keep several commits only when there is a specific reason to preserve the changes
   separately in history. Keep any breaking-change footers. Use `git commit --fixup=<sha>`
   while working and
   `git rebase -i --autosquash <base>` to tidy the branch. For stacked
   branches, `--update-refs` can move your own local dependent branches too. If you rewrote
   a published PR branch you own, push with `git push --force-with-lease`. Wait for required
   checks on the final head and verify required approvals again, then merge with a merge
   commit. This applies to PRs from branches you can safely rebase (see rule 4).
4. **Rebase only your own unshared branch.** Shared branches (`epic/*`, `develop`,
   `release/*`) are brought up to date by merging, never rebased or force-pushed.
5. **The forge deletes a branch when its PR merges.** Locally:
   `git switch <base> && git pull --prune && git branch -d <branch>`.
6. **Stable tags only on `main`.** Release CI runs only on tags; see release-flow.

## Versions and commits

**Commits** follow Conventional Commits: `<type>(<scope>)!: <description>`, scope optional,
`!` or a `BREAKING CHANGE:` footer for breaking changes. Types (the list `ci/commits.sh`
enforces): `feat`, `fix`, `perf`, `refactor`, `docs`, `test`, `build`, `ci`, `chore`,
`style`, `revert`. Every commit on a PR must pass; merge commits and git's own `Revert "…"`
are exempt.

**Versions** follow semver, tags `vX.Y.Z`, prereleases `vX.Y.Z-rc.N` (also `-alpha.N`,
`-beta.N`). The next version comes from the commits since the last stable tag
(`git-cliff --bumped-version`, used by `release.sh prepare`); nobody picks it by hand:

| Commits since the last tag | 1.x and later | 0.x |
|---|---|---|
| a breaking change (`!` / `BREAKING CHANGE:`) | major | minor (going 1.0 is a decision: `release.sh prepare 1.0.0`) |
| a `feat` | minor | minor |
| only `fix`, `perf` and the rest | patch | patch |

How this meets the branches:

- Branch type and commit type are separate: a `feature/` branch may hold `fix:` commits, and a
  `refactor/` that changes behaviour says so with `feat!:` or `fix:`. The commits, not the
  branch name, decide the bump.
- A `hotfix/*` carries `fix:` commits only, so its release is a patch.
- Team mode: name the release branch after the computed version. Run
  `git-cliff --bumped-version` on `develop` first and cut `release/<that version>`;
  `release.sh prepare` on the branch takes the version from its name and must agree.
- Feature PRs never touch the version files or the changelog; only the release commit
  `chore(release): vX.Y.Z` does (see release-flow).

## Epics and stories

- Open `epic/<id>` from the base when the work is decomposed. Write the story list in the
  epic's tracking issue or PR description, not in the branch.
- Each story: `story/<id>-<slug>` from the epic, PR into the epic, merge commit. Stories may
  stack on each other when one needs another; retarget to the epic once the earlier one
  merges.
- Keep the epic current by merging the base into it through a PR (base → epic).
- When every story is in: one PR epic → base. Review that PR as a whole; it is the change the
  base receives. The epic is deleted after the merge like any other branch.
- Don't put a protection rule on `epic/*`: Forgejo and GitHub refuse to delete protected
  branches, so merged epics pile up. CI still guards epics through the PR workflow's
  `epic/**` trigger.

## Hotfixes

- Only for production. From the commit production runs, which is `main` (the latest tag),
  never from `develop` or an epic.
- `hotfix/<slug>` → PR into `main` → patch release from `main` (`release.sh prepare` picks the
  patch version from the `fix:` commits) → tag.
- Team mode: right after the tag, merge `main` into `develop` (and into an open
  `release/X.Y.Z`) through PRs, so staging and the next release keep the fix.
- Production runs an older line that `main` has moved past? That's the maintenance add-on
  (`support/X.Y`), not a hotfix.

## Repo settings and CI

This skill defines the branch and merge policy. See **repo-setup** for configuring the
forge, branch protection, required checks, branch deletion and CI workflows.

## Detect the mode

Look before proposing anything:

- The repo's `CLAUDE.md` / `CONTRIBUTING.md` has a `Branching model: <mode>` line → trust it,
  but mention anything that contradicts it. Older lines may say "see the branching-model
  skill"; that was this skill's previous name, and its `solo` means the same here.
- A remote `develop` branch → team.
- Several authors in the last year (`git shortlog -sne --since=1.year origin/main`),
  CODEOWNERS or required reviews → team is likely; ask before switching.
- Otherwise solo.

Forge settings aren't in git: read them (`fj protect list -R OWNER/REPO`,
`fj api repos/OWNER/REPO`; GitHub `gh api repos/{owner}/{repo}/rulesets`).

## Record the mode

One line in the repo's `CLAUDE.md` (in team mode, mirror the contributor-facing part in
`CONTRIBUTING.md`):

```markdown
Branching model: solo (feature/epic+story/refactor/hotfix → PR → main, merge commits; release = tag on main)
Branching model: team (feature/epic+story/refactor → develop; release/X.Y.Z (staging) and hotfix/* → main; merge commits; release = tag on main)
```

In a repo with a protected `main`, that edit goes through a branch and PR like any other.

## Apply a mode

1. Read the mode's reference and compare with what the repo has.
2. Present the gap as a short checklist (branches to create, PR targets to change, the
   `CLAUDE.md` line); CI and forge settings come from **repo-setup**.
3. Write repo files on a branch; forge changes only when the user says so for that repo.

## Add-ons (only when the project needs them)

- **Staging environments**: `references/staging.md`. Team mode deploys the open `release/X.Y.Z`
  branch to staging; solo mode promotes by refs (merge to `main` → staging, rc tag → UAT).
- **Maintained old versions**: `references/maintenance.md`. `support/X.Y` lines cut from tags.

## Templates

- `templates/pull_request_template.md`, `templates/CODEOWNERS`: team mode.
- `templates/deploy.yaml`: staging add-on.
