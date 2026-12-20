#!/bin/bash
# Dev helper for this Alfred workflow.
#
#   ./dev.sh           build dist/<name>.alfredworkflow and open it (Alfred asks to import/replace)
#   ./dev.sh --sync    copy the files straight into the already-installed workflow (no prompt)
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
  rsync -a --delete --exclude events.js --exclude data.js --exclude data.js.tmp --exclude .DS_Store \
    info.plist icon.png "$ui" "$target"/
  echo "Synced to $target"
  exit 0
fi

mkdir -p dist
out="dist/$name.alfredworkflow"
rm -f "$out"
zip -q -r -X "$out" info.plist icon.png "$ui" -x '*.DS_Store' "$ui/events.js" "$ui/data.js" "$ui/data.js.tmp"
echo "Built $out"
if [ "$mode" != "--build" ] && command -v open >/dev/null 2>&1; then open "$out"; fi
