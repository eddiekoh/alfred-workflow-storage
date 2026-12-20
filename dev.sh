#!/bin/bash
# Dev helper for this Alfred workflow.
#
#   ./dev.sh           build dist/<name>.alfredworkflow and open it (Alfred asks to import/replace)
#   ./dev.sh --sync    copy the files (minus anything in .gitignore) straight into the already-installed workflow (no prompt)
#   ./dev.sh --build   only build the .alfredworkflow into dist/
#
# --sync needs the workflow imported once first. It overwrites the installed copy, so don't
# edit the same workflow in Alfred's editor at the same time.
set -euo pipefail
cd "$(dirname "$0")"

mode="${1:-}"
ui=$(ls -d ./*.alfredui | head -1 | sed 's#^\./##')
bundle=$(awk '/<key>bundleid<\/key>/{getline; gsub(/.*<string>|<\/string>.*/,""); print; exit}' info.plist)
name=$(awk '/<key>name<\/key>/{getline; gsub(/.*<string>|<\/string>.*/,""); print; exit}' info.plist | tr ' ' '-')
[ -n "$ui" ] && [ -n "$bundle" ] || { echo "Run this from the workflow repo (needs info.plist and a *.alfredui folder)"; exit 1; }

chmod +x "$ui"/scripts/* 2>/dev/null || true

# Files that belong in the package: everything under info.plist, icon.png and the UI folder that
# git doesn't ignore (.gitignore is respected). Falls back to all files outside a git checkout.
package_files() {
  if git rev-parse --git-dir >/dev/null 2>&1; then
    git ls-files -co --exclude-standard -- info.plist icon.png "$ui"
  else
    find info.plist icon.png "$ui" -type f
  fi | grep -v '\.DS_Store$' | while IFS= read -r f; do [ -e "$f" ] && echo "$f"; done
}
ignored_files() { git ls-files -o -i --exclude-standard 2>/dev/null || true; }

if [ "$mode" = "--sync" ]; then
  root=$(defaults read com.runningwithcrayons.Alfred-Preferences syncfolder 2>/dev/null || true)
  root="${root/#\~/$HOME}"
  [ -n "$root" ] || root="$HOME/Library/Application Support/Alfred"
  prefs="${ALFRED_PREFS:-$root/Alfred.alfredpreferences}"
  target=""
  for plist in "$prefs"/workflows/*/info.plist; do
    [ -f "$plist" ] || continue
    if grep -qx "[[:space:]]*<string>$bundle</string>" "$plist"; then target=$(dirname "$plist"); break; fi
  done
  [ -n "$target" ] || { echo "Workflow $bundle is not installed in $prefs. Run ./dev.sh once to import it."; exit 1; }
  [ -x "$target/$ui/scripts/stop" ] && "$target/$ui/scripts/stop" >/dev/null 2>&1 || true
  ignored_files | rsync -a --delete --exclude-from=- --exclude .DS_Store \
    info.plist icon.png "$ui" "$target"/
  echo "Synced to $target"
  exit 0
fi

mkdir -p dist
out="dist/$name.alfredworkflow"
rm -f "$out"
package_files | zip -q -X "$out" -@
echo "Built $out"
if [ "$mode" != "--build" ] && command -v open >/dev/null 2>&1; then open "$out"; fi
