set -euo pipefail
git clone git@gitee.com:miaobuao/obsidian-nutstore-sync-unofficial-mirror.git mirror
cp README.md assets/{main.js,manifest.json,styles.css} mirror/
cd mirror
git add README.md main.js manifest.json styles.css
if git diff --cached --quiet; then
  exit 0
fi
version=$(jq -er .version manifest.json)
git -c user.name=github-actions[bot] -c user.email=41898282+github-actions[bot]@users.noreply.github.com commit -m "Sync Nutstore Sync $version"
git push origin HEAD
