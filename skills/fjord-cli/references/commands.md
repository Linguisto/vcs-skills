# Fjord command examples

| Task | Command |
| --- | --- |
| Search repositories | `fj search repos <text>` |
| Show default branch | `fj api repos/OWNER/REPO -q .default_branch` |
| Open draft PR | `fj pr create -R OWNER/REPO -B <base> -H <head> -t "<title>" -F <body-file> --draft` |
| Merge and delete head branch | `fj pr merge <N> --style merge --delete-branch` |
| Schedule merge after checks | Add `--auto` to the merge command |
| Update PR from its base | `fj pr update-branch <N>` |
| Open an issue | `fj issue create -t "<title>" -b "<body>"` |
| Publish release notes | `fj release create <tag> -t "<title>" -F <notes-file>` |
| Inspect failed Actions jobs | `fj run view <run-id> --log-failed` |
| Read branch protection | `fj protect view <branch> -R OWNER/REPO` |

If a PR unexpectedly reports conflicts after its base changed, refresh the base and verify the merge locally against the PR's actual target. Use a clean throwaway checkout or `git merge-tree` to avoid mutating the author's working tree. Recheck the PR before treating a stale status as a conflict.
