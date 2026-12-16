# Forge settings: commands (repo-setup)

Replace `OWNER/REPO` with the repository from its Git remote. Use `gh` for GitHub and `fj` for Forgejo or Gitea. See `fjord-cli` for Fjord usage. Read current settings and apply only the changes authorized for that repository.

| Setting | Solo | Team |
| --- | --- | --- |
| Protected branches | `main` | `main` and `develop` |
| Default branch | `main` | `develop` |
| Approvals | 0 | 1, dismiss stale approvals and block rejected reviews |
| Status checks | Require existing PR job contexts | Same, plus block merges on outdated branches |
| Merge policy and branch cleanup | Follow `gitflow` and enable deletion of merged head branches | Same |

Keep short-lived branches deletable. Use the existing owner bypass policy for rare direct follow-ups and release commits.

## Forgejo

```bash
# state
fj api repos/OWNER/REPO | jq '{merge:.allow_merge_commits,squash:.allow_squash_merge,rebase:.allow_rebase,rebase_merge:.allow_rebase_explicit,ff:.allow_fast_forward_only_merge,default:.default_merge_style,del:.default_delete_branch_after_merge,default_branch}'
fj api repos/OWNER/REPO/branch_protections | jq '.[] | {rule_name,enable_push,required_approvals,status_check_contexts}'

# apply the gitflow merge policy and enable branch deletion after merge
fj api -X PATCH repos/OWNER/REPO -F allow_merge_commits=true -F allow_squash_merge=false \
  -F allow_rebase=false -F allow_rebase_explicit=false -F allow_fast_forward_only_merge=false \
  -f default_merge_style=merge -F default_delete_branch_after_merge=true

# status checks that really run: contexts on the head of the last merged PR
sha=$(fj api repos/OWNER/REPO/pulls -f state=closed -f limit=10 | jq -r '[.[]|select(.merged)][0].head.sha')
fj api repos/OWNER/REPO/commits/$sha/statuses | jq -r '[.[].context]|unique|.[]'

# protect main (solo). CHECKS = JSON array of the contexts above; [] when the repo has no CI
CHECKS='["PR checks / Conventional commits (pull_request)","ci / check (pull_request)"]'
jq -n --argjson c "$CHECKS" '{rule_name:"main",branch_name:"main",enable_push:false,
  required_approvals:0,apply_to_admins:false,block_on_outdated_branch:false,
  enable_status_check:($c|length>0),status_check_contexts:$c}' \
| fj api -X POST repos/OWNER/REPO/branch_protections --input -

# team: create the same rule for develop (the POST above with rule_name/branch_name "develop"),
# then tighten both rules. No rule on release/*: it must be deletable after its merge.
for b in main develop; do
  fj api -X PATCH repos/OWNER/REPO/branch_protections/$b -F required_approvals=1 \
    -F dismiss_stale_approvals=true -F block_on_rejected_reviews=true -F block_on_outdated_branch=true
done
fj api -X PATCH repos/OWNER/REPO -f default_branch=develop

# remove a rule (rule names with / or * are URL-encoded: epic/* → epic%2F%2A)
fj api -X DELETE "repos/OWNER/REPO/branch_protections/epic%2F%2A"
```

Notes:

- `apply_to_admins:false` lets admins (the owner) push rare direct follow-ups and the release
  commit; everyone else goes through PRs. Set it to `true` only if the user wants no exception
  at all.
- An existing rule is edited with `PATCH .../branch_protections/<rule>`; creating a rule that
  already exists fails.
- A protected branch can't be deleted, which is why `epic/*`, `release/*` and the other
  short-lived branches get no rule.
- The forge-side repo name can differ from the local folder: read it from
  `git remote get-url origin`.

## GitHub

- Apply the gitflow merge policy and enable branch deletion after merge:
  `gh repo edit OWNER/REPO --enable-merge-commit --enable-squash-merge=false --enable-rebase-merge=false --delete-branch-on-merge`
- Protection: Settings → Rules → Rulesets → branch ruleset on `main` (team: also `develop`):
  *Require a pull request* (0 approvals solo, 1 team, dismiss stale approvals in team),
  *Require status checks* (the checks that run on PRs), *Allowed merge methods: Merge*.
  *Bypass list* = Repository admin, Always, so the owner can push rare follow-ups and the
  release commit directly.
- Status-check names: `gh pr checks <N>` on a recent PR.
- Team default branch: `gh repo edit OWNER/REPO --default-branch develop`.
