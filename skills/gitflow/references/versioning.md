# Conventional Commits and versioning

Write `<type>(<scope>): <description>`. Scope is optional. Mark breaking changes with `!` or a `BREAKING CHANGE:` footer. Use the types accepted by the repo's checker. The bundled checker accepts `feat`, `fix`, `perf`, `refactor`, `docs`, `test`, `build`, `ci`, `chore`, `style` and `revert`.

## Commit check

Install [commits.sh](../scripts/commits.sh) in `ci/` and the [commit-msg](../templates/githooks/commit-msg) hook in `.githooks/`. Make both executable and document `git config core.hooksPath .githooks`. Adjust the hook's path if the repo keeps CI scripts elsewhere. Needs only Bash and Git.

- `commits.sh msg <file>` runs from the hook. It accepts temporary `fixup!`, `squash!` and `amend!` commits.
- `commits.sh range <base> <head>` runs in PR CI. Every non-merge commit in the range must be conventional, and leftover fixups fail.

## Versioning

Use the release tool to determine the bump from commits since the last stable tag:

| Strongest change | 1.x and later | 0.x |
| --- | --- | --- |
| Breaking change | Major | Minor |
| Feature | Minor | Minor |
| Fix or other conventional change | Patch | Patch |

Stable releases use `vX.Y.Z`. Prereleases use `vX.Y.Z-rc.N` or another supported SemVer prerelease suffix. Keep version and changelog updates in the release commit. For team releases, compute the version on `develop` before naming `release/X.Y.Z`.
