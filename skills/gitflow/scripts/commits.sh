#!/usr/bin/env bash
# Conventional Commits check, shared by the commit-msg hook and PR CI.
#   commits.sh msg <file>          commit-msg hook: lenient while working - fixup!/squash!/
#                                  amend! commits pass locally; see gitflow for PR preparation
#   commits.sh range <base> <head> PR CI: every non-merge commit in base..head must be
#                                  conventional; leftover fixup!/squash!/amend! commits fail
set -euo pipefail

TYPES='feat|fix|perf|refactor|docs|test|build|ci|chore|style|revert'
CONVENTIONAL_RE="^(${TYPES})(\([a-z0-9._/-]+\))?!?: [^[:space:]]"
GIT_GENERATED_RE='^(Merge |Revert ")'
AUTOSQUASH_RE='^(fixup|squash|amend)! '

short() { if [[ "$1" =~ ^[0-9a-f]{40}$ ]]; then printf '%s' "${1:0:9}"; else printf '%s' "$1"; fi; }

usage() {
  cat >&2 <<EOF
expected  <type>(<scope>)!: <description>   type one of: ${TYPES//|/, }
e.g.      feat(api): add session resume
          fix!: reject trailing newlines
EOF
}

case "${1:-}" in
  msg)
    subject="$(sed -e '/^#/d' -e '/^[[:space:]]*$/d' "${2:?usage: commits.sh msg <file>}" | head -n 1)"
    if [[ "$subject" =~ $GIT_GENERATED_RE || "$subject" =~ $AUTOSQUASH_RE || "$subject" =~ $CONVENTIONAL_RE ]]; then
      exit 0
    fi
    echo "commit-msg: not a Conventional Commit:" >&2
    echo "  ${subject}" >&2
    usage
    exit 1
    ;;
  range)
    base="${2:?usage: commits.sh range <base> <head>}"; head="${3:?usage: commits.sh range <base> <head>}"
    bad=0
    while IFS=$'\t' read -r sha subject; do
      [[ -n "$sha" ]] || continue
      if [[ "$subject" =~ $AUTOSQUASH_RE ]]; then
        echo "::error::${sha:0:9} ${subject}  <- fold in with: git rebase -i --autosquash $(short "$base")" >&2
        bad=1
      elif [[ ! "$subject" =~ $CONVENTIONAL_RE && ! "$subject" =~ $GIT_GENERATED_RE ]]; then
        echo "::error::${sha:0:9} ${subject}  <- not a Conventional Commit" >&2
        bad=1
      fi
    done < <(git log --no-merges --format='%H%x09%s' "${base}..${head}")
    if [[ "$bad" == 1 ]]; then
      usage
      echo "Clean up locally (git rebase -i $(short "$base")), then force-push the branch." >&2
      exit 1
    fi
    echo "all commits in $(short "$base")..$(short "$head") are conventional"
    ;;
  *) sed -n '2,7p' "$0" >&2; exit 2 ;;
esac
