#!/usr/bin/env bash
# update-watch: follow gchq/CyberChef releases for charts/cyberchef appVersion.
# patch/minor delta -> branch update/cyberchef-<ver> + PR (appVersion, chart
# version, README cells). Major delta -> issue only. Never downgrade, never
# auto-merge.
#
# Environment:
#   GITHUB_TOKEN     fine-grained PAT scoped to this repo (contents+pull
#                    requests) so the created PR triggers CI; export as
#                    UPDATE_TOKEN in the workflow.
#   GITHUB_REPOSITORY, BASE_BRANCH (main), DRY_RUN=1 (plan only),
#   CHART_DIR (charts/cyberchef), README (README.md), REPO_DIR (cwd).
set -euo pipefail
if [ -z "${GITHUB_TOKEN:-}" ]; then
  printf 'missing env: %s\n' "GITHUB_TOKEN" >&2; exit 1
fi
if [ -z "${GITHUB_REPOSITORY:-}" ]; then
  printf 'missing env: %s (owner/name)\n' "GITHUB_REPOSITORY" >&2; exit 1
fi

API="${GITHUB_API_URL:-https://api.github.com}"
REPO="$GITHUB_REPOSITORY"
OWNER="${REPO%%/*}"
DRY_RUN="${DRY_RUN:-0}"
CHART_DIR="${CHART_DIR:-charts/cyberchef}"
README="${README:-README.md}"
REPO_DIR="${REPO_DIR:-$(pwd)}"
BASE_BRANCH="${BASE_BRANCH:-main}"
UPSTREAM="gchq/CyberChef"
TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT

log() { printf '%s\n' "$*"; }

# empty "$@" under set -u breaks "${@:2}" on bash 3.2 - shift instead
api() { # api <path> [curl args...] -> stdout; HTTP code in API_CODE
  local path=$1; shift
  API_CODE=$(curl -sS -o "$TMP/resp" -w '%{http_code}' \
    -H "Authorization: Bearer $GITHUB_TOKEN" -H 'Accept: application/vnd.github+json' \
    "$API$path" "$@")
  cat "$TMP/resp"
}

semver_split() { echo "$1" | sed -E 's/^([0-9]+)\.([0-9]+)\.([0-9]+)(.*)$/\1 \2 \3 \4/'; }

# tier <cur> <new> -> skip | patch | minor | major | odd
tier() {
  local c n cm mm pm sm cn mn pn sn
  c=$(semver_split "$1"); n=$(semver_split "$2")
  { [ "$c" != "$1" ] && [ "$n" != "$2" ]; } || { echo odd; return; }
  read -r cm mm pm sm <<<"$c"
  read -r cn mn pn sn <<<"$n"
  if [ "$cm" -gt "$cn" ] ||
     { [ "$cm" -eq "$cn" ] && [ "$mm" -gt "$mn" ]; } ||
     { [ "$cm" -eq "$cn" ] && [ "$mm" -eq "$mn" ] && [ "$pm" -gt "$pn" ]; }; then
    echo skip; return
  fi
  [ "$cm" -lt "$cn" ] && { echo major; return; }
  [ "$mm" -lt "$mn" ] && { echo minor; return; }
  [ "$pm" -lt "$pn" ] && { echo patch; return; }
  echo skip
}

# bump_chart_version <x.y.z> -> x.y.(z+1)
bump_chart_version() {
  local a b c
  IFS=. read -r a b c <<<"$1"
  echo "$a.$b.$((c + 1))"
}

chart_yaml="$REPO_DIR/$CHART_DIR/Chart.yaml"
app_pinned=$(sed -nE 's/^appVersion: *"?([0-9][0-9A-Za-z._-]*)"?.*/\1/p' "$chart_yaml")
chart_version=$(sed -nE 's/^version: *"?([0-9][0-9A-Za-z._-]*)"?.*/\1/p' "$chart_yaml")
[ -n "$app_pinned" ] || { log "appVersion not found in $chart_yaml"; exit 1; }

tag=$(api "/repos/$UPSTREAM/releases/latest" | jq -r '.tag_name // empty')
[ -n "$tag" ] || { log "cyberchef: $UPSTREAM did not return releases/latest"; exit 1; }
new="${tag#v}"
tr=$(tier "$app_pinned" "$new")
log "cyberchef: pinned=$app_pinned latest=$new -> $tr"
case "$tr" in
  skip) exit 0 ;;
  odd)  log "cyberchef: version format '$new' not understood - check manually"; exit 0 ;;
esac

if [ "$tr" = major ]; then
  title="cyberchef: app version $app_pinned -> $new available (major)"
  dup=$(api "/repos/$REPO/issues?state=open&per_page=100" |
        jq -r --arg t "$title" '[.[] | select(.title==$t)][0].number // empty')
  [ -n "$dup" ] && { log "cyberchef: issue #$dup already open"; exit 0; }
  [ "$DRY_RUN" = 1 ] && { log "DRY: would open issue: $title"; exit 0; }
  api "/repos/$REPO/issues" -X POST -d "$(jq -n \
    --arg t "$title" \
    --arg b "Upstream [$UPSTREAM](https://github.com/$UPSTREAM) released \`$new\`; chart pins \`$app_pinned\`. Major bump: compatibility is checked manually, no automatic PR is opened for majors on purpose." \
    '{title:$t, body:$b, labels:["enhancement"]}')" >/dev/null
  log "cyberchef: issue opened"; exit 0
fi

branch="update/cyberchef-$new"
st=$(api "/repos/$REPO/pulls?state=all&per_page=100&head=$OWNER:$branch" | jq -r '.[0].state // empty')
if [ "$st" = open ]; then log "cyberchef: PR already open - skipping"; exit 0; fi
if [ "$st" = closed ]; then
  [ "$DRY_RUN" = 1 ] && { log "DRY: would open reminder issue (PR was closed)"; exit 0; }
  api "/repos/$REPO/issues" -X POST -d "$(jq -n \
    --arg t "cyberchef: app version $new update skipped earlier" \
    --arg b "A PR to \`$new\` was opened before and closed without merging. If that decision still stands - close this issue; if not, bump manually." \
    '{title:$t, body:$b}')" >/dev/null
  log "cyberchef: PR was closed before -> reminder issue opened"; exit 0
fi

newchart=$(bump_chart_version "$chart_version")
if [ "$DRY_RUN" = 1 ]; then
  log "DRY: branch $branch; appVersion $app_pinned -> $new; chart version $chart_version -> $newchart"
  exit 0
fi

git -C "$REPO_DIR" fetch -q origin "$BASE_BRANCH"
git -C "$REPO_DIR" checkout -q -b "$branch" "origin/$BASE_BRANCH"
sed -E "s/^appVersion:.*/appVersion: \"$new\"/" "$chart_yaml" > "$TMP/Chart.yaml"
sed -E "s/^version:.*/version: $newchart/" "$TMP/Chart.yaml" > "$TMP/Chart.yaml.2"
mv "$TMP/Chart.yaml.2" "$chart_yaml"
sed -E "s|(<td markdown=\"span\">)$chart_version(</td>)|\1$newchart\2|; s|(<td markdown=\"span\">)$app_pinned(</td>)|\1$new\2|" \
  "$REPO_DIR/$README" > "$TMP/README.md"
mv "$TMP/README.md" "$REPO_DIR/$README"
git -C "$REPO_DIR" -c user.name='update-watch' -c user.email='update-watch@users.noreply.github.com' \
  commit -q -am "cyberchef: app version $app_pinned -> $new"
PUSHURL="https://x-access-token:${GITHUB_TOKEN}@github.com/${REPO}.git"
git -C "$REPO_DIR" push -q "$PUSHURL" "$branch" || { log "cyberchef: push failed"; exit 1; }

body="Upstream released \`$new\` (chart pins \`$app_pinned\`; delta tier: **$tr**).

| | before | after |
|---|---|---|
| appVersion | \`$app_pinned\` | \`$new\` |
| chart version | \`$chart_version\` | \`$newchart\` |

The CI checks on this PR are the only validation; merge manually after they
turn green. No automatic merge is performed."
pr=$(api "/repos/$REPO/pulls" -X POST -d "$(jq -n \
  --arg t "cyberchef: app version $app_pinned -> $new" --arg h "$branch" \
  --arg b "$body" '{title:$t, head:$h, base:env.BASE_BRANCH, body:$b}')" |
  jq -r '.number // empty')
[ -n "$pr" ] && log "cyberchef: PR #$pr created" || log "cyberchef: PR creation failed (HTTP $API_CODE)"
