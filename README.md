# VCS skills

Reusable skills for Codex, Claude Code, and other coding agents. Install them
in your projects to keep Git and pull request workflows consistent and reuse
scripts, hooks, and CI templates for GitHub and Forgejo releases.

| Skill | Size with resources | Dependencies | What it does |
| --- | ---: | --- | --- |
| [fjord-cli](skills/fjord-cli/SKILL.md) | 2.2 KiB | — | Manage Forgejo and Gitea branches, PRs, issues, Actions and releases with Fjord. |
| [gitflow](skills/gitflow/SKILL.md) | 19.0 KiB | — | Choose branches and PR targets, prepare Conventional Commits and merge PRs. |
| [release-flow](skills/release-flow/SKILL.md) | 19.3 KiB | — | Prepare SemVer releases, changelogs and tag checks. |
| [release-forgejo](skills/release-forgejo/SKILL.md) | 8.2 KiB | [release-flow](skills/release-flow/SKILL.md) | Publish releases and build artifacts with Forgejo Actions. |
| [release-github](skills/release-github/SKILL.md) | 11.8 KiB | [release-flow](skills/release-flow/SKILL.md) | Publish releases and build artifacts with GitHub Actions. |
| [repo-setup](skills/repo-setup/SKILL.md) | 7.6 KiB | [gitflow](skills/gitflow/SKILL.md) | Configure or audit CI, Git hooks and branch protection. |

## Install all skills

```sh
npx skills add Linguisto/vcs-skills --all
```

## Install one skill

```sh
npx skills add Linguisto/vcs-skills --skill gitflow
```

## License

[MIT](LICENSE)
