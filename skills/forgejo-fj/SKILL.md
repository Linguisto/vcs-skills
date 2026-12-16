---
name: forgejo-fj
description: Use when working with a repository hosted on Forgejo or Gitea - pull requests, issues, releases, Actions runs, branch protection, repo settings or raw API calls - or whenever a command starts with `fj`. Also use when tempted to reach for gh, tea or the Forgejo web UI for such a repo.
---

# Forgejo through `fj` (Fjord)

The `fj` on this machine is **Fjord** (`rasterandstate/tap/fj`, rasterhub.com/rasterstate/fj,
v0.8+): a Forgejo CLI modelled on GitHub's `gh`. It is **not forgejo-cli** (Codeberg,
Cyborus), which also installs as `fj` but has different commands and flags. Do not use
forgejo-cli or `tea` syntax from memory; when unsure, run `fj <command> --help`.

Read the host from the repository remote and verify the active account with `fj auth status`.
A self-hosted SSH remote can look like `ssh://git@forgejo.example.com:2222/OWNER/REPO.git`.
`gh` is for github.com only: on a Forgejo repo it fails with "Repository not found".

## Rules that save a round trip

- **Always pass `-b`/`--body` (or `-F file`)** on `pr create`, `issue create`, `release create`,
  `pr comment`. Without it `fj` opens `$EDITOR` and the command hangs.
- **Name the repo with `-R Owner/name`** when not inside its checkout. Inside one, `fj` infers it
  from the `upstream`, then `origin` remote.
- **`fj api -q` is a path projection, not jq**: dot paths, `[N]`, pipes (`.data[].full_name`).
  For string interpolation or filters, pipe the JSON to `jq` instead.
- In `fj api`, `-f key=value` sends a string (query parameter on GET), `-F key=value` sends raw
  JSON, so booleans and numbers need `-F` (`-F default_delete_branch_after_merge=true`).
- A PR that reports "merge conflicts" right after another PR was merged into the same base is
  often a stale check: confirm with `git merge --no-commit --no-ff origin/main` on the branch
  (then `git merge --abort`) and retry the merge before resolving anything.

## Quick reference

| Task | Command |
|---|---|
| Who am I / which host | `fj auth status` |
| Find a repo | `fj search repos <text>` (there is no `fj repo search`) |
| Repo info / settings | `fj repo view O/n`, `fj api repos/O/n -q .default_branch` |
| Open a PR | `fj pr create -R O/n -B main -H <branch> -t "<title>" -b "<body>"` |
| List / view PRs | `fj pr list -R O/n [-s all]`, `fj pr view <N> [--comments] [--json]` |
| PR CI status | `fj pr checks <N>` |
| Merge after the gitflow checks | `fj pr merge <N> --style merge --delete-branch` |
| Merge once checks pass | `fj pr merge <N> --style merge --delete-branch --auto` |
| Bring base into PR branch | `fj pr update-branch <N>` (merge by default; `--style rebase`) |
| Comment / review | `fj pr comment <N> -b "<text>"`, `fj pr review <N> ...` |
| Check out a PR | `fj pr checkout <N> [-b <local-branch>]` |
| Issues | `fj issue list`, `fj issue create -t "<t>" -b "<b>" [-l label]`, `fj issue view <N>` |
| Release | `fj release create vX.Y.Z -t "vX.Y.Z" -F notes.md [--prerelease] [--target main]` |
| Release assets | `fj release upload <tag> <file>...`, `fj release download [<tag>] [-n <asset>] [-o <dir>]` |
| Actions | `fj run list`, `fj run view <id> --log-failed`, `fj run watch`, `fj run rerun <id>` |
| Branch protection | `fj protect list`, `fj protect view <branch>`, `fj protect set ...` (see `--help`) |
| Delete a remote branch | `fj branch-delete <name>` or `git push origin --delete <name>` |
| Anything else | `fj api <path> [-X METHOD] [-f k=v] [-F k=json] [-q .path] [--paginate]` |

For PR preparation and merge policy, see **gitflow**. Repo-level settings with no
`fj` flag go through `fj api -X PATCH
repos/O/n -F <field>=<value>`.

## Common mistakes

| Mistake | Fix |
|---|---|
| `gh pr create` on a Forgejo repo | `fj pr create ...` |
| forgejo-cli style `fj pr create "<title>"` | Title goes in `-t`; base and head are `-B` / `-H` |
| Command blocks with no output | An editor opened: add `-b "<body>"` |
| `-q '"\(.a) \(.b)"'` errors with "no field" | Use `-q .a` per field, or `fj api ... \| jq` |
| `-f flag=true` stored as the string "true" | Use `-F flag=true` |
