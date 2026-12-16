# Conventional Commits and versioning

Write `<type>(<scope>): <description>`. Scope is optional. Mark breaking changes with `!` or a `BREAKING CHANGE:` footer. Use the types accepted by the repo's checker. The bundled checker accepts `feat`, `fix`, `perf`, `refactor`, `docs`, `test`, `build`, `ci`, `chore`, `style` and `revert`.

Use the release tool to determine the bump from commits since the last stable tag:

| Strongest change | 1.x and later | 0.x |
| --- | --- | --- |
| Breaking change | Major | Minor |
| Feature | Minor | Minor |
| Fix or other conventional change | Patch | Patch |

Stable releases use `vX.Y.Z`. Prereleases use `vX.Y.Z-rc.N` or another supported SemVer prerelease suffix. Keep version and changelog updates in the release commit. For team releases, compute the version on `develop` before naming `release/X.Y.Z`.
