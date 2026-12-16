# VCS skills

Project-installable skills for Git workflows, repository setup and release automation.

| Skill | Purpose |
| --- | --- |
| [gitflow](skills/gitflow/SKILL.md) | Branching, commit preparation and PR merge policy |
| [forgejo-fj](skills/forgejo-fj/SKILL.md) | Forgejo and Gitea operations with Fjord |
| [repo-setup](skills/repo-setup/SKILL.md) | Repository configuration, protection and CI |
| [release-flow](skills/release-flow/SKILL.md) | Versioning, release scripts and Git hooks |
| [release-forgejo](skills/release-forgejo/SKILL.md) | Forgejo release workflows |
| [release-github](skills/release-github/SKILL.md) | GitHub release workflows |

From your project root, choose the skills you need and pin a published tag:

```sh
npx --yes skills@1.11.0 add Linguisto/vcs-skills@v0.1.0 --project --skill gitflow --agent codex claude-code --gitignore --yes
```

Commit `skills-lock.json` and the generated ignore rules. Restore the install in a fresh checkout:

```sh
npx --yes skills@1.11.0 install --frozen-lockfile
```
