#!/usr/bin/env bash
# Render one mapping and publish it as a GitHub release.
#
#   scripts/release.sh <mapping-folder> [--dry-run]
#
# The folder holds exactly one .tsi, a mapping.json and a notes.md (see README).
# Renders layer diagrams with k3-tsi-editor (EDITOR_DIR, default ../k3-tsi-editor),
# then creates the release <folder>-v<N>, N being one more than the last release.
# --dry-run renders and assembles the assets in dist/<folder>/ without releasing.
set -euo pipefail

dir=${1:?usage: scripts/release.sh <mapping-folder> [--dry-run]}
dry=${2:-}
root=$(cd "$(dirname "$0")/.." && pwd)
dir=$(cd "$dir" && pwd)
slug=$(basename "$dir")
editor=$(cd "${EDITOR_DIR:-$root/../k3-tsi-editor}" && pwd)
out=$root/dist/$slug

shopt -s nullglob
tsis=("$dir"/*.tsi)
[ ${#tsis[@]} -eq 1 ] || { echo "$slug: expected exactly one .tsi, found ${#tsis[@]}" >&2; exit 1; }
for f in mapping.json notes.md; do
  [ -f "$dir/$f" ] || { echo "$slug: missing $f" >&2; exit 1; }
done

info=$dir/mapping.json
title=$(jq -er .title "$info")
titles=$(jq -r '[.layers[]?.title // ""] | join(",")' "$info")
descs=$(jq -r '[.layers[]?.description // ""] | join("|")' "$info")

# Next version: one more than the highest existing <slug>-v<N> tag.
last=$(git -C "$root" tag -l "$slug-v*" | sed "s/^$slug-v//" | grep -E '^[0-9]+$' | sort -n | tail -1 || true)
version=$(( ${last:-0} + 1 ))
tag=$slug-v$version

echo "== $slug → $tag"
rm -rf "$out" && mkdir -p "$out"
(cd "$editor" && K3_TSI="${tsis[0]}" npm run -s tsi -- render "$out" \
  --titles "$titles" --descriptions "$descs" --title "$title" >/dev/null)
rm -f "$out"/*.html
ls "$out"/*.png >/dev/null 2>&1 || { echo "$slug: render produced no PNGs (is Chrome installed?)" >&2; exit 1; }

cp "${tsis[0]}" "$out/$slug.tsi"
jq --arg slug "$slug" --argjson version "$version" --arg tag "$tag" \
  '. + {slug: $slug, version: $version, tag: $tag}' "$info" > "$out/mapping.json"

if [ "$dry" = "--dry-run" ]; then
  echo "dry run, not releasing. Assets in $out:"
  ls -1 "$out"
  exit 0
fi

gh release create "$tag" "$out"/* \
  --target "${GITHUB_SHA:-$(git -C "$root" rev-parse HEAD)}" \
  --title "$title · v$version" \
  --notes-file "$dir/notes.md"
