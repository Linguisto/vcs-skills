# VCS skills

Reusable skills for Codex, Claude Code, and other coding agents. Install them
in your projects to keep Git and pull request workflows consistent and reuse
scripts, hooks, and CI templates for GitHub and Forgejo releases.

| Skill | Size with resources | What it does | Dependencies |
| --- | ---: | --- | --- |
| [fjord-cli](skills/fjord-cli/SKILL.md) | 2.2 KiB | Manage Forgejo and Gitea branches, PRs, issues, Actions and releases with Fjord. | — |
| [gitflow](skills/gitflow/SKILL.md) | 15.9 KiB | Choose branches and PR targets, prepare Conventional Commits and merge PRs. | — |
| [release-flow](skills/release-flow/SKILL.md) | 21.9 KiB | Prepare SemVer releases, changelogs and tag checks. | — |
| [release-forgejo](skills/release-forgejo/SKILL.md) | 8.2 KiB | Publish releases and build artifacts with Forgejo Actions. | [release-flow](skills/release-flow/SKILL.md) |
| [release-github](skills/release-github/SKILL.md) | 11.8 KiB | Publish releases and build artifacts with GitHub Actions. | [release-flow](skills/release-flow/SKILL.md) |
| [repo-setup](skills/repo-setup/SKILL.md) | 7.4 KiB | Configure or audit CI, Git hooks and branch protection. | [release-flow](skills/release-flow/SKILL.md) |

## Install all skills

```sh
npx skills add Linguisto/vcs-skills --all
```

## Install one skill

```sh
npx skills add Linguisto/vcs-skills --skill gitflow
```
