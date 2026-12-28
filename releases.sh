set -euo pipefail
upstream=nutstore/obsidian-nutstore-sync
api=https://gitee.com/api/v5/repos/miaobuao/obsidian-nutstore-sync-unofficial-mirror/releases
files=(main.js manifest.json styles.css)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

# Read public metadata without credentials. Only send the token to Gitee POSTs.
post() {
  local url=$1
  shift
  printf %s "$GITEE_TOKEN" |
    curl --http1.1 -H "Expect:" --silent --show-error --fail --connect-timeout 20 --max-time 360 \
      --write-out '%{stderr}Gitee HTTP %{http_code}, uploaded %{size_upload} bytes in %{time_total}s\n' \
      --form 'access_token=<-' "$@" "$url"
}

gh api --paginate "repos/$upstream/releases?per_page=100" |
  jq -sc 'add | map(select(.draft == false and .prerelease == false)) | sort_by(.published_at)[]' > "$work/releases"

page=1
while true; do
  curl -fsS --retry 3 "$api?page=$page&per_page=100" > "$work/page"
  jq -e 'type == "array"' "$work/page" >/dev/null
  jq -c '.[]' "$work/page" >> "$work/existing"
  if jq -e 'length == 0' "$work/page" >/dev/null; then break; fi
  page=$((page + 1))
done

# Publish new versions in order so the last release stays current.
# Repair partially uploaded versions after publishing new ones.
jq -sc --slurpfile existing "$work/existing" '
  ($existing | map(.tag_name)) as $tags |
  sort_by(.tag_name as $tag | ($tags | index($tag)) != null)[]' "$work/releases" > "$work/ordered"

failed=0
while IFS= read -r release; do
  tag=$(jq -er .tag_name <<< "$release")
  [[ "$tag" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]
  current=$(jq -c --arg tag "$tag" 'select(.tag_name == $tag)' "$work/existing")
  missing=()
  for file in "${files[@]}"; do
    if [[ -z "$current" ]] || ! jq -e --arg file "$file" 'any(.assets[]; .name == $file)' <<< "$current" >/dev/null; then
      missing+=("$file")
    fi
  done
  if (( ${#missing[@]} == 0 )); then continue; fi

  echo "Sync $tag"
  printf '%s\n' "$release" > "$work/release.json"
  bash download.sh "$work"
  if [[ ${DRY_RUN:-} == 1 ]]; then
    rm -r "$work/assets"
    continue
  fi
  if [[ -z "$current" ]]; then
    current=$(post "$api" -F "tag_name=$tag" -F "name=$tag" -F target_commitish=main \
      -F "body=https://github.com/$upstream/releases/tag/$tag")
  fi
  id=$(jq -er '.id | numbers' <<< "$current")
  for file in "${missing[@]}"; do
    echo "Uploading $tag/$file"
    if ! post "$api/$id/attach_files" -F "file=@$work/assets/$file" >/dev/null; then
      echo "::error::Upload failed for $tag/$file"
      failed=1
    fi
  done
  rm -r "$work/assets"
done < "$work/ordered"
exit "$failed"
