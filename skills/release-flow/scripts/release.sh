#!/usr/bin/env bash
# Release helper for semver + conventional commits; releases are tag pushes.
# Copy into the repo (e.g. ci/release.sh) and call it from CI and the git hooks.
#
#   release.sh prepare [X.Y.Z]          set the version file and write the CHANGELOG.md
#                                       section (version from the argument, a release/X.Y.Z
#                                       branch name, or git-cliff --bumped-version)
#   release.sh check                    CI on a tag push: validate the tag and write
#                                       isRelease/prerelease/version/commitHash outputs
#   release.sh check-tag <tag> <rev>    validate one tag (used by check and the pre-push hook)
#   release.sh notes <tag>              print the release notes for a tag
#
# Tags: vX.Y.Z is stable and must be on a release branch (main; maintained support/X.Y
# branches via RELEASE_BRANCHES); vX.Y.Z-alpha/beta/rc[.N] is a prerelease and may sit
# on any branch. The version file holds X.Y.Z.
# Release routine: run prepare on main, commit "chore(release): vX.Y.Z" (version files +
# CHANGELOG only, pushed directly), tag, push main and the tag.
#
# Settings (environment):
#   VERSION_FILE   package.json | composer.json | buildspec.json | Cargo.toml |
#                  pyproject.toml | VERSION;
#                  auto-detected in that order; set to "" when the tag is the version
#   MAIN_BRANCH    default main
#   RELEASE_BRANCHES  ERE of branches stable tags may sit on; default ^MAIN_BRANCH$
#                  (gitflow maintenance add-on: '^(main|support/[0-9]+\.[0-9]+)$')
#   CHANGELOG      default CHANGELOG.md
#   CLIFF_CONFIG   default cliff.toml
#   ALLOW_ANY_BRANCH=1   skip the branch check (one-off releases from elsewhere)
set -euo pipefail

MAIN_BRANCH="${MAIN_BRANCH:-main}"
RELEASE_BRANCHES="${RELEASE_BRANCHES:-^${MAIN_BRANCH}\$}"
CHANGELOG="${CHANGELOG:-CHANGELOG.md}"
CLIFF_CONFIG="${CLIFF_CONFIG:-cliff.toml}"
SEMVER_RE='^([0-9]+\.[0-9]+\.[0-9]+)(-(alpha|beta|rc)(\.?[0-9]+)?)?$'

die() { echo "error: $*" >&2; exit 1; }
warn() { echo "warning: $*" >&2; }
log() { echo "$*" >&2; }

# ---------------------------------------------------------------- version file
version_file() {
  if [[ -n "${VERSION_FILE+set}" ]]; then printf '%s' "$VERSION_FILE"; return; fi
  local f
  for f in package.json composer.json buildspec.json Cargo.toml pyproject.toml VERSION; do
    if [[ -f "$f" ]]; then printf '%s' "$f"; return; fi
  done
}

# read_version [rev] -> X.Y.Z from the version file (working tree, or at rev); empty if none
read_version() {
  local file content rev="${1:-}"
  file="$(version_file)"
  [[ -n "$file" ]] || return 0
  if [[ -n "$rev" ]]; then
    content="$(git show "${rev}:${file}" 2>/dev/null)" || die "${file} not found in ${rev}"
  else
    content="$(cat "$file")"
  fi
  case "$file" in
    *.json) printf '%s' "$content" | jq -r '.version' ;;
    *.toml) printf '%s\n' "$content" | sed -n 's/^version[[:space:]]*=[[:space:]]*"\([^"]*\)".*/\1/p' | head -n 1 ;;
    *)      printf '%s\n' "$content" | head -n 1 | tr -d '[:space:]' ;;
  esac
}

write_version() {
  local ver="$1" file tmp
  file="$(version_file)"
  [[ -n "$file" ]] || { log "no version file; the tag is the version"; return 0; }
  case "$file" in
    package.json)
      if command -v npm > /dev/null; then   # also updates package-lock.json
        npm version "$ver" --no-git-tag-version --allow-same-version > /dev/null
        return 0
      fi ;;
  esac
  tmp="$(mktemp)"
  case "$file" in
    *.json) awk -v v="$ver" '!done && match($0, /"version"[[:space:]]*:[[:space:]]*"[^"]*"/) {
              m = substr($0, RSTART, RLENGTH); sub(/"[^"]*"$/, "\"" v "\"", m)
              $0 = substr($0, 1, RSTART - 1) m substr($0, RSTART + RLENGTH); done = 1 } { print }' "$file" > "$tmp" ;;
    *.toml) awk -v v="$ver" '!done && /^version[[:space:]]*=/ {
              sub(/"[^"]*"/, "\"" v "\""); done = 1 } { print }' "$file" > "$tmp" ;;
    *)      printf '%s\n' "$ver" > "$tmp" ;;
  esac
  cat "$tmp" > "$file"; rm -f "$tmp"
  [[ "$(read_version)" == "$ver" ]] || die "could not set version in ${file}; edit it by hand"
  log "set ${file} to ${ver}"
}

# ---------------------------------------------------------------- changelog
# changelog_section <X.Y.Z[-pre]> <file> : body of "## [vX.Y.Z]..." / "## X.Y.Z..." etc.
changelog_section() {
  awk -v ver="$1" '
    function matches(line,   h, nc) {
      h = line; sub(/^## +/, "", h); sub(/^\[/, "", h); sub(/^v/, "", h)
      nc = substr(h, length(ver) + 1, 1)
      return index(h, ver) == 1 && nc !~ /[0-9A-Za-z.-]/
    }
    /^## / { if (found) exit; if (matches($0)) { found = 1; next } }
    found {
      if ($0 ~ /^[[:space:]]*$/) { if (started) blanks++; next }
      while (blanks > 0) { print ""; blanks-- }
      print; started = 1
    }' "$2"
}

# notes_from_changelog <tag> <file> : the tag's section, or for a prerelease the X.Y.Z one
notes_from_changelog() {
  local full="${1#v}" body
  body="$(changelog_section "$full" "$2")"
  [[ -n "$body" ]] || body="$(changelog_section "${full%%-*}" "$2")"
  printf '%s' "$body"
}

cliff() { git-cliff --config "$CLIFF_CONFIG" --offline --strip header "$@" 2> /dev/null; }

# notes <tag> [rev] : the tag's CHANGELOG.md section; else git-cliff (HEAD must be on the tag):
# a stable tag gets its own commits (--current), a prerelease everything since the last
# stable tag (--unreleased; cliff.toml's tag_pattern ignores prerelease tags).
notes() {
  local tag="$1" rev="${2:-HEAD}" tmp body="" has_changelog=false
  tmp="$(mktemp)"
  if git show "${rev}:${CHANGELOG}" > "$tmp" 2> /dev/null; then
    has_changelog=true
    body="$(notes_from_changelog "$tag" "$tmp")"
  fi
  rm -f "$tmp"
  if [[ -z "$body" ]]; then
    if [[ "$has_changelog" == true && "$tag" != *-* ]]; then
      die "${CHANGELOG} has no section for ${tag} (run 'release.sh prepare' before tagging)"
    fi
    [[ -f "$CLIFF_CONFIG" ]] || die "no ${CHANGELOG} section and no ${CLIFF_CONFIG} for ${tag}"
    if [[ "$tag" == *-* ]]; then
      body="$(cliff --unreleased --tag "$tag")"
    else
      body="$(cliff --current)"
    fi
    body="$(printf '%s\n' "$body" | sed -e '1{/^## /d;}' -e '/./,$!d')"   # the title carries the version
    [[ -n "$body" ]] || die "git-cliff produced no notes for ${tag} (non-conventional commits?)"
  fi
  printf '%s\n' "$body"
}

# ---------------------------------------------------------------- checks
branches_containing() {
  git branch -a --contains "${1}^{commit}" --format='%(refname:short)' 2> /dev/null \
    | sed -e 's|^remotes/||' -e 's|^origin/||' | sort -u
}

IS_RELEASE=false PRERELEASE=false VERSION=""

check_tag() {
  local tag="$1" rev="$2" v base file_version branches
  v="${tag#v}"
  if [[ "$tag" != v* || ! "$v" =~ $SEMVER_RE ]]; then
    warn "${tag} is not a release tag (vX.Y.Z or vX.Y.Z-alpha/beta/rc.N); nothing to release"
    return 0
  fi
  base="${BASH_REMATCH[1]}"
  [[ -n "${BASH_REMATCH[2]}" ]] && PRERELEASE=true
  IS_RELEASE=true
  VERSION="$v"

  # Stable tags must match the version file; a prerelease may come before "prepare".
  file_version="$(read_version "$rev")"
  if [[ -n "$file_version" && "${file_version%%-*}" != "$base" ]]; then
    if [[ "$PRERELEASE" == true ]]; then
      warn "prerelease ${tag}: $(version_file) still says ${file_version}"
    else
      die "tag ${tag} does not match version ${file_version} in $(version_file)"
    fi
  fi

  if [[ "${ALLOW_ANY_BRANCH:-0}" != 1 ]]; then
    branches="$(branches_containing "$rev")"
    if ! grep -qE "$RELEASE_BRANCHES" <<< "$branches"; then
      [[ "$PRERELEASE" == true ]] \
        || die "stable tag ${tag} is not on a release branch (${RELEASE_BRANCHES}); merge, then tag there"
    fi
  fi

  # Release notes must exist. git-cliff needs HEAD on the tag, so it is checked only then
  # (CI); the commit-msg hook keeps history conventional in the meantime.
  if git cat-file -e "${rev}:${CHANGELOG}" 2> /dev/null \
     || [[ "$(git rev-parse HEAD)" == "$(git rev-parse "${rev}^{commit}")" ]]; then
    notes "$tag" "$rev" > /dev/null
  fi
}

cmd_check() {
  local ref="${GITHUB_REF:?GITHUB_REF not set}" sha="${GITHUB_SHA:-HEAD}"
  case "$ref" in
    refs/tags/*) check_tag "${ref#refs/tags/}" "$sha" ;;
    *) log "${ref}: not a tag; nothing to release" ;;
  esac
  [[ -n "$VERSION" ]] || VERSION="$(read_version)"
  local out="${GITHUB_OUTPUT:-/dev/stdout}"
  {
    echo "isRelease=${IS_RELEASE}"
    echo "prerelease=${PRERELEASE}"
    echo "version=${VERSION}"
    echo "commitHash=$(git rev-parse --short=9 "${sha}^{commit}")"
  } >> "$out"
}

# ---------------------------------------------------------------- prepare
cmd_prepare() {
  local ver="${1:-}" branch section tmp
  branch="$(git rev-parse --abbrev-ref HEAD)"
  if [[ -z "$ver" && "$branch" =~ ^(release|hotfix)/v?([0-9]+\.[0-9]+\.[0-9]+)$ ]]; then
    ver="${BASH_REMATCH[2]}"
  fi
  if [[ -z "$ver" ]]; then
    ver="$(git-cliff --config "$CLIFF_CONFIG" --bumped-version --offline 2> /dev/null || true)"
    ver="${ver#v}"; ver="${ver%%-*}"
    [[ -n "$ver" ]] || ver="0.1.0"
    log "next version from the commits: ${ver}"
  fi
  ver="${ver#v}"
  [[ "$ver" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || die "version must be X.Y.Z, got ${ver}"
  git rev-parse -q --verify "refs/tags/v${ver}" > /dev/null && die "tag v${ver} already exists"

  write_version "$ver"

  if [[ -f "$CHANGELOG" ]] && [[ -n "$(changelog_section "$ver" "$CHANGELOG")" ]]; then
    die "${CHANGELOG} already has a section for ${ver}; edit it, or delete it to regenerate"
  fi
  section="$(cliff --unreleased --tag "v${ver}")"
  [[ -n "$section" ]] || die "no conventional commits since the last tag; nothing to release"
  [[ -f "$CHANGELOG" ]] || printf '# Changelog\n\n' > "$CHANGELOG"
  grep -qiE '^## \[?unreleased' "$CHANGELOG" \
    && warn "${CHANGELOG} has an Unreleased section; merge it into ${ver} by hand"
  tmp="$(mktemp)"
  # Insert before the first "## " heading (after the file's title/intro).
  SECTION="$section" awk '
    !done && /^## / { if (last != "") print ""; print ENVIRON["SECTION"]; print ""; done = 1 }
    { print; last = $0 }
    END { if (!done) { if (last != "") print ""; print ENVIRON["SECTION"] } }' "$CHANGELOG" > "$tmp"
  cat "$tmp" > "$CHANGELOG"; rm -f "$tmp"
  log "wrote ${CHANGELOG} section for v${ver}"

  log ""
  log "Changed: $(git diff --name-only | tr '\n' ' ')"
  log "Next: review/edit ${CHANGELOG}, then"
  log "  git commit -am \"chore(release): v${ver}\""
  if [[ "$branch" =~ $RELEASE_BRANCHES ]]; then
    log "  git tag -a v${ver} -m v${ver} && git push origin ${branch} v${ver}"
    log "  (direct push: the commit touches only version files and ${CHANGELOG})"
  else
    warn "on ${branch}: releases are normally prepared on ${MAIN_BRANCH} at release time;"
    warn "a feature PR carries the release commit only if it is the release itself"
    log "  merge ${branch} into ${MAIN_BRANCH}, then tag there: git tag -a v${ver} -m v${ver}"
  fi
  log "  (prerelease instead: tag v${ver}-rc.1 on any branch and push only that tag)"
}

# ---------------------------------------------------------------- main
case "${1:-}" in
  prepare)   shift; cmd_prepare "$@" ;;
  check)     cmd_check ;;
  check-tag) [[ $# -eq 3 ]] || die "usage: release.sh check-tag <tag> <rev>"
             check_tag "$2" "$3"
             [[ "$IS_RELEASE" == true ]] && log "ok: ${2}" || true ;;
  notes)     [[ $# -ge 2 ]] || die "usage: release.sh notes <tag>"; notes "$2" "${3:-HEAD}" ;;
  *) sed -n '2,28p' "$0" >&2; exit 2 ;;
esac
