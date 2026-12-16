---
name: forgejo-fj
description: Use Fjord (fj) for Forgejo or Gitea pull requests, remote branches, issues, Actions, releases, and repository settings.
---

# Forgejo with Fjord

1. Identify the server and repository from the Git remote. Use `fj auth status` to check the active account. Outside the checkout, pass `-R OWNER/REPO` where accepted. In a checkout, inference prefers `upstream` over `origin`.
2. Use Fjord's `fj <command> --help` for unfamiliar flags. Fjord and forgejo-cli share the `fj` name and use different command syntax.
3. For the actual server branch list, use `fj api repos/OWNER/REPO/branches --paginate`. For PR state and merge readiness, use `fj pr view <N> --json` and `fj pr checks <N> --json`.
4. Pass an explicit body with `-b` or `-F` when creating a PR, issue, release, or comment to avoid opening an editor. Use `--host` when the authenticated default is a different server.
5. With `fj api`, use `-f` for string fields and `-F` for JSON booleans or numbers. `-q` projects field paths. Pipe to `jq` for transformations.

See [command examples](references/commands.md) for mutations and troubleshooting. Follow `gitflow` for PR preparation and merge policy.
