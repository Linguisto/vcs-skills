---
name: repo-setup
description: The user's standard setup for any repository — CI on GitHub Actions or Forgejo Actions (unless the user asks for something else), a PR-check workflow (Conventional Commits, lints, tests), release CI on tag push (fails when the project version doesn't match the tag, release notes from the git-cliff action, a GitHub/Forgejo Release with clean build artifacts attached), a matching local pre-push hook, and an enforced PR gate on main (protection, required checks, merge policy from gitflow, delete branch after merge; the owner's rare direct follow-up commits to main allowed). Use when the user creates, sets up, bootstraps, onboards or audits a repo, adds CI, PR checks, lints or release CI, asks why a repo has no checks or protection, or says "set up the repo", "add CI" or "make it like my other repos". Branch rules live in gitflow, release mechanics in release-flow, and the workflow details in release-github / release-forgejo.
---

# Repo setup

The standard every repo gets. Read what's there first, present the gaps as a checklist, then
fill them. Repo files go through a branch and PR (see **gitflow**); forge settings follow the
permission rules under *Forge settings*.

## Defaults

1. **CI = the forge's Actions**: GitHub Actions on github.com, Forgejo Actions on
   self-hosted Forgejo instances (see **forgejo-fj** for the CLI). Another CI system only when the user asks.
2. **Two workflows, always**:
   - **PR checks** on every PR: Conventional Commits (`ci/commits.sh range`), the project's
     lints, its tests (`templates/pr-checks.yaml`).
   - **Release** on tag push (*Release CI* below).
3. **Feature delivery via PR, and the gate is enforced** by the forge: `main` is protected,
   the PR checks are required, and the forge enforces the merge policy from **gitflow**.
   The owner may push a rare direct
   follow-up commit to `main` (a typo, a forgotten file, the release commit): admins bypass the
   protection; nobody else does.

Runners, containers, images and secrets are the user's call: copy `runs-on`/`container` from
the repo's existing workflows or leave `TODO(user)`.

## Checklist

Look at the repo and the forge, then report each item as present / missing / different:

- [ ] Workflow folder: `.github/workflows/` on both forges. Forgejo runs it natively, so the
      same files work on GitHub and on Forgejo. Never create `.forgejo/workflows/`: once it
      exists, Forgejo ignores `.github/workflows/`. A repo that already has one: propose moving
      its workflows into `.github/workflows/` and deleting the folder.
- [ ] `ci/commits.sh`, `ci/release.sh`, `cliff.toml` from **release-flow**.
- [ ] `.githooks/commit-msg` and `.githooks/pre-push` from **release-flow**; the user runs
      `git config core.hooksPath .githooks` once per clone (say so).
- [ ] PR-check workflow, with the repo's lint and test commands and the branch triggers for
      its gitflow mode.
- [ ] Release workflow on tag push (**release-github** / **release-forgejo**).
- [ ] Forge settings (`references/settings.md`).
- [ ] `CLAUDE.md`: the `Branching model:` line (gitflow) and how to run lints and tests.

## PR checks

`templates/pr-checks.yaml` has three jobs; keep the ones that apply:

- **commits**: every commit on the PR is a Conventional Commit, no leftover `fixup!` commits.
- **lint**: the project's own linters and format checks, failing on warnings (`npm run lint`,
  `ruff check` + `ruff format --check`, `golangci-lint run`, `cargo clippy -- -D warnings` …).
  Use what the project already configures; don't introduce a new linter unasked.
- **test**: the test suite, if it isn't already run on `pull_request` by another workflow.

Triggers: solo `[main, 'epic/**']`; team `[main, develop, 'release/**', 'epic/**']`. The job
names become the required status checks, so pick them once and keep them stable.

## Release CI

On every tag push `v*`, in this order, failing the run at the first problem:

1. **Version must match the tag.** The project's main version file (`pyproject.toml`,
   `package.json`, `Cargo.toml`, `composer.json`, `buildspec.json`, `VERSION`, …) must hold
   the tag's version (`v1.4.2` ↔ `1.4.2`; a prerelease tag `v1.4.2-rc.1` ↔ `1.4.2`). Stable tags
   must sit on `main`. `ci/release.sh check` does both and writes `version`/`prerelease`
   outputs; the **pre-push hook runs the same check locally**, so a mismatched tag never
   leaves the machine. Projects whose tag is the version (Go modules) set `VERSION_FILE=""`.
2. **Release notes from the git-cliff action** (`orhun/git-cliff-action@v4`), Conventional
   Commits grouped by type, config `cliff.toml`. Stable tag: `--current`; prerelease:
   `--unreleased --tag <tag>`; always `--strip header`; on Forgejo add `--offline`. Its
   `content` output is the release body.
3. **Create the Release** with that body: GitHub `softprops/action-gh-release@v2`, Forgejo the
   API step in release-forgejo's template. Prerelease tags make prereleases. Re-runs update the
   same release.
4. **If anything is buildable, build the clean release version and attach it**: a fresh
   checkout, production/release mode, no dev env files, artifact names carrying the version
   (`firmware-<env>-v1.4.2.bin`, `app-v1.4.2.zip`), plus `CHECKSUMS.txt`. Build matrices for
   several targets. Libraries without a binary attach their package (wheel/sdist, tarball) or
   nothing.

Workflow templates and pitfalls: **release-github** (github.com), **release-forgejo**
(Forgejo). Preparing the version bump before tagging: **release-flow**.

## Forge settings

Commands for both forges: `references/settings.md`.

| Setting | solo | team (gitflow team mode) |
|---|---|---|
| Merge styles | follow **gitflow** using the commands in `references/settings.md` | same |
| Delete branch after merge | on | on |
| Protected branches | `main` | `main`, `develop` |
| Default branch | `main` | `develop` |
| Direct push | off; admins bypass (rare follow-ups, the release commit) | off; admins bypass for rare follow-ups to `main` |
| Required approvals | 0 | 1, dismiss stale approvals, block on rejected reviews |
| Required status checks | the PR-check jobs that actually run, by exact name | same, plus *block merge on outdated branch* |
| Short-lived branches (`feature/*`, `epic/*`, `story/*`, `refactor/*`, `hotfix/*`, `release/*`) | no protection rule: they must stay deletable | same |

Require only status-check names that really appear on recent PRs; a required check that never
runs blocks every merge.

**Permissions:** turning on delete-branch-after-merge needs no per-repo OK: whenever you set
up or touch a repo, check it, turn it on if it's off, and say so. Every other setting
(protection, merge styles, approvals, default branch) is applied only when the user says so
for that repo; otherwise list it for them.
