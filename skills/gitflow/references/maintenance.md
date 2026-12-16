# Add-on: maintained old versions

Adopt when more than one released version must keep getting fixes: firmware in the field, an
LTS line, customers pinned to an older major. Works with solo or team mode.

## Rules

- Development flows as usual (solo: `main`; team: `develop` → `release/*` → `main`).
- A maintenance line `support/X.Y` is cut **from the tag** when it's first needed, not in
  advance: `git switch -c support/1.4 v1.4.2 && git push -u origin support/1.4`.
  (`support/`, not `release/`: in team mode `release/X.Y.Z` is the stabilization branch.)
- **Fix forward first, then cherry-pick**: land the fix on the current line (a `hotfix/` into
  `main`, or a `feature/` with `fix:` commits), then `git cherry-pick -x <sha>` onto a branch
  off `support/1.4` → PR into `support/1.4`, merge commit. `-x` records the origin. Fix only on
  the support line when the current code no longer has the bug, and say so in the PR.
- Patch releases come from the support line: on `support/1.4` run `ci/release.sh prepare`
  (picks 1.4.3 from the commits since v1.4.2), commit, tag `v1.4.3` there, push branch and tag.
  Never cut a minor/major release from a support line.
- A line ends when its support ends: delete the branch; the tags stay.

## Tooling changes

- `release.sh`: `RELEASE_BRANCHES='^(main|support/[0-9]+\.[0-9]+)$'` in the release workflow's
  check-step env and exported in the pre-push hook; otherwise stable tags on `support/X.Y` are
  rejected.
- Branch protection: a rule for `support/*` like `main`'s. Support lines are long-lived, so the
  no-rule-on-short-lived-branches guideline doesn't apply; delete the rule before deleting an
  ended line.
- PR-check workflow: also trigger on PRs into `support/**`.
- `CLAUDE.md`: list the supported lines (`support/1.4` until …).
