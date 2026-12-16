# Mode: solo

One maintainer. Only `main` is long-lived; every other branch starts from `main` (stories from
their epic) and comes back through a PR.

## Repo

- CI, hooks and forge settings: **repo-setup** (solo column). PR checks must also run on PRs
  into `epic/**`, or story PRs merge untested.
- `CLAUDE.md`: the `Branching model: solo (...)` line from SKILL.md.

## Daily flow

```bash
# standalone change
git switch -c feature/thing main
# commits: feat/fix/...; corrections as  git commit --fixup=<sha>
git rebase -i --autosquash main
git push -u origin feature/thing        # open PR into main
# Before merge, fold in any new fixups and push rewritten commits with --force-with-lease.
# Once CI passes on the final PR head, merge with a merge commit and delete the head branch.
git switch main && git pull --prune && git branch -d feature/thing

# epic with stories
git switch -c epic/sys03-d33 main && git push -u origin epic/sys03-d33
git switch -c story/sys03-d33-t01-claims epic/sys03-d33
git push -u origin story/sys03-d33-t01-claims   # PR into epic/sys03-d33
# ...after all stories: PR epic/sys03-d33 → main

# production hotfix
git switch -c hotfix/token-expiry main
git push -u origin hotfix/token-expiry  # PR into main; after merge: patch release (release-flow)
```

`refactor/<slug>` works like `feature/`; if it needs several PRs, make it an epic.

Release: release-flow (prepare on `main`, release commit pushed directly, tag on `main`).
