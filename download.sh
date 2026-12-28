set -euo pipefail
repo=nutstore/obsidian-nutstore-sync
if [[ $# == 0 ]]; then
  gh api "repos/$repo/releases/latest" > release.json
else
  cd "$1"
fi
tag=$(jq -er '.tag_name' release.json)
[[ "$tag" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]
gh release download "$tag" -R "$repo" -D assets -p main.js -p manifest.json -p styles.css
for file in main.js manifest.json styles.css; do
  test -s "assets/$file"
  size=$(jq -er --arg name "$file" '.assets[] | select(.name == $name) | .size' release.json)
  [[ $(wc -c < "assets/$file") -eq "$size" ]]
  digest=$(jq -er --arg name "$file" '.assets[] | select(.name == $name) | (.digest // "missing")' release.json)
  # GitHub did not supply digests for the first 19 releases.
  if [[ "$digest" == missing && "$tag" =~ ^0\.([0-6]\.[0-9]+|7\.0)$ ]]; then
    continue
  fi
  [[ "$digest" =~ ^sha256:[a-f0-9]{64}$ ]]
  printf '%s  %s\n' "${digest#sha256:}" "assets/$file" | shasum -a 256 -c -
done
jq -e --arg tag "$tag" '.id == "nutstore-sync" and .version == $tag' assets/manifest.json
