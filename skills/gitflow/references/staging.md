# Add-on: staging environments

Adopt when changes must be verified in a non-production environment (staging, UAT, a test
fleet) before they reach users. Works with solo or team mode.

## Rule: no permanent environment branches

No long-lived `staging` or `uat` branch: such branches drift, and what gets tested stops being
what ships. Staging runs either a ref on `main` (solo) or the open, short-lived release branch
(team), which becomes `main` unchanged:

| Trigger | solo | team |
|---|---|---|
| staging | merge to `main` | push to the open `release/X.Y.Z` |
| UAT / pre-production (if the project has one) | tag `vX.Y.Z-rc.N` | tag `vX.Y.Z-rc.N` on the release branch |
| production | tag `vX.Y.Z` on `main` | tag `vX.Y.Z` on `main` after the release branch merges |

When an rc is accepted, the stable tag goes on the same code: run `release.sh prepare`, commit,
tag (team: merge `release/X.Y.Z` into `main`, then tag). If the release commit is the only change
since the rc, the code is identical; re-run tests only if anything else changed.

## Repo files

- [deploy template](../templates/deploy.yaml) next to the other workflows; set its staging trigger to `main`
  (solo) or `'release/**'` (team). Deploy steps, runners, secrets and targets are `TODO(user)`.
- Release CI (release-forgejo / release-github) stays separate from deployment, so publishing
  and deploying can fail and be re-run independently.
- `CLAUDE.md`: add the environment mapping to the `Branching model:` line, listing only the
  environments the project really has.

## Forge settings

- GitHub: Settings → Environments (`staging`, `uat`, `production`), each with its secrets.
  Production gets *Required reviewers* and a tag rule `v*` if the user wants a manual gate.
- Forgejo Actions has no environment protection; the `environment:` key is ignored. Gate
  production with separate secrets/variables per environment, and for a manual gate a
  `workflow_dispatch` production job that takes the tag as input.

## Hotfixes

`hotfix/*` from `main` → PR into `main` → patch tag → production (team: back-merge into
`develop` and into the open release branch, which puts it on staging).
