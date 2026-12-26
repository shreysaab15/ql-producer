#!/bin/bash
# Installs QL Producer, or updates it if it's there already:
#   curl -fsSL https://raw.githubusercontent.com/shreysaab15/ql-producer/main/install.sh | bash
# It downloads the newest version, checks that it's complete and signed by its maker, and puts it in Applications.

# All in a function, so nothing runs if the download of this script stops half way.
main() {
  set -euo pipefail
  local list="${QLP_LIST:-https://github.com/shreysaab15/ql-producer/releases/latest/download/latest.json}"
  local signed='identifier "com.shrey.waveql" and certificate leaf = H"dab0d657aa304f366ca5023a5e3b1c4dae377e70"'
  local name="QL Producer.app" folder="${QLP_FOLDER:-/Applications}" tools=/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support
  stop() { echo "$1" >&2; exit 1; }

  [[ "$(uname)" == Darwin ]] || stop "QL Producer is a Mac app."
  [[ "$(sw_vers -productVersion | cut -d. -f1)" -ge 14 ]] || stop "QL Producer needs macOS 14 or later."
  # Without admin rights, your own Applications folder works as well.
  if [[ ! -w "$folder" ]]; then folder="$HOME/Applications"; mkdir -p "$folder"; fi

  work="$(mktemp -d)"
  trap 'rm -rf "$work"' EXIT
  curl -fsSL "$list" -o "$work/latest.json" || stop "The download page can't be reached. Check your connection and try again."
  local version url sum
  version="$(plutil -extract version raw "$work/latest.json")"
  url="$(plutil -extract url raw "$work/latest.json")"
  sum="$(plutil -extract sha256 raw "$work/latest.json")"

  echo "Downloading QL Producer ${version}…"
  curl -fL --progress-bar "$url" -o "$work/app.zip" || stop "The download stopped. Try again."
  [[ "$(shasum -a 256 "$work/app.zip" | cut -d' ' -f1)" == "$sum" ]] || stop "The download is damaged. Try again."
  ditto -x -k "$work/app.zip" "$work/new"
  codesign --verify --deep --strict -R="$signed" "$work/new/$name" 2>/dev/null || stop "The download isn't signed by the maker of QL Producer, so it wasn't installed."

  # The new copy is complete before the old one is touched.
  rm -rf "$folder/.QL-Producer-incoming.app"
  ditto "$work/new/$name" "$folder/.QL-Producer-incoming.app"
  if [[ -z "${QLP_FOLDER:-}" ]]; then pkill -x "QL Producer" 2>/dev/null && sleep 1.5 || true; fi
  if [[ -d "$folder/$name" ]]; then mv "$folder/$name" "$work/old.app"; fi
  mv "$folder/.QL-Producer-incoming.app" "$folder/$name"
  if [[ -n "${QLP_FOLDER:-}" ]]; then echo "Put version $version in $folder."; return; fi
  "$tools/lsregister" -f "$folder/$name"
  pluginkit -a "$folder/$name/Contents/PlugIns/QLProducerPreview.appex" 2>/dev/null || true
  open "$folder/$name"
  echo "QL Producer $version is installed. From now on it updates itself."
}
main "$@"
