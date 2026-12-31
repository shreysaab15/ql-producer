#!/bin/bash
# Installs QuickLurk, or updates it if it's there already:
#   curl -fsSL https://raw.githubusercontent.com/shreysaab15/ql-producer/main/install.sh | bash
# It downloads the newest version, checks that it's complete and signed by its maker, quits and deletes every older copy in
# the Applications folders, also from when it was called QL Producer or WAVEQL, and opens the new one. Settings and crops stay.

# All in a function, so nothing runs if the download of this script stops half way.
main() {
  set -euo pipefail
  local list="${QLP_LIST:-https://github.com/shreysaab15/ql-producer/releases/latest/download/latest.json}"
  local signed='identifier "com.shrey.waveql" and certificate leaf = H"dab0d657aa304f366ca5023a5e3b1c4dae377e70"'
  local name="QuickLurk.app" folder="${QLP_FOLDER:-/Applications}" tools=/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support
  # A test with QLP_FOLDER stays inside that folder.
  local home="${QLP_FOLDER:+$QLP_FOLDER/home}" old place app extracted=""
  home="${home:-$HOME}"
  stop() { echo "$1" >&2; exit 1; }

  [[ "$(uname)" == Darwin ]] || stop "QuickLurk is a Mac app."
  [[ "$(sw_vers -productVersion | cut -d. -f1)" -ge 14 ]] || stop "QuickLurk needs macOS 14 or later."
  # Without admin rights, your own Applications folder works as well.
  if [[ ! -w "$folder" ]]; then folder="$home/Applications"; mkdir -p "$folder"; fi

  work="$(mktemp -d)"
  staged=""
  installTarget="$folder/$name"
  cleanup() {
    rm -rf "$work"
    if [[ -n "$staged" ]]; then
      # Keep the old app on disk if the new app could not be moved into place.
      if [[ -d "$staged/previous.app" && ! -d "$installTarget" ]]; then
        if ! mv "$staged/previous.app" "$installTarget"; then
          echo "The previous app is at $staged/previous.app." >&2
          return
        fi
      fi
      rm -rf "$staged"
    fi
  }
  trap cleanup EXIT
  curl -fsSL "$list" -o "$work/latest.json" || stop "The download page can't be reached. Check your connection and try again."
  local version url sum
  version="$(plutil -extract version raw "$work/latest.json")"
  url="$(plutil -extract url raw "$work/latest.json")"
  sum="$(plutil -extract sha256 raw "$work/latest.json")"

  echo "Downloading QuickLurk ${version}…"
  curl -fL --progress-bar "$url" -o "$work/app.zip" || stop "The download stopped. Try again."
  [[ "$(shasum -a 256 "$work/app.zip" | cut -d' ' -f1)" == "$sum" ]] || stop "The download is damaged. Try again."
  ditto -x -k "$work/app.zip" "$work/new"
  for candidate in "$work/new/$name" "$work/new/QL Producer.app"; do
    if [[ -d "$candidate" ]]; then extracted="$candidate"; break; fi
  done
  [[ -n "$extracted" ]] || stop "The download didn't contain QuickLurk, so it wasn't installed."
  codesign --verify --deep --strict -R="$signed" "$extracted" 2>/dev/null || stop "The download isn't signed by the maker of QuickLurk, so it wasn't installed."

  # The new copy is complete before the old one is touched.
  staged="$(mktemp -d "$folder/.qlp-install.XXXXXX")"
  ditto "$extracted" "$staged/incoming.app"
  if [[ -z "${QLP_FOLDER:-}" ]]; then
    for old in QuickLurk "QL Producer" WAVEQL; do
      pkill -x "$old" 2>/dev/null || continue
      for _ in 1 2 3 4 5 6 7 8 9 10; do pgrep -x "$old" >/dev/null || break; sleep 0.3; done
      pkill -9 -x "$old" 2>/dev/null || true
    done
  fi
  if [[ -d "$folder/$name" ]]; then mv "$folder/$name" "$staged/previous.app"; fi
  mv "$staged/incoming.app" "$folder/$name"
  # Two copies would confuse macOS about which one to open. Only ones that are really this app, whatever their name.
  for place in "$folder" "$home/Applications" "${QLP_FOLDER:-/Applications}"; do
    for app in "$place/$name" "$place/QL Producer.app" "$place/WAVEQL.app"; do
      [[ "$app" != "$folder/$name" && -d "$app" ]] || continue
      [[ "$(plutil -extract CFBundleIdentifier raw "$app/Contents/Info.plist" 2>/dev/null)" == com.shrey.waveql ]] || continue
      "$tools/lsregister" -u "$app" 2>/dev/null || true
      rm -rf "$app" 2>/dev/null && echo "Deleted the old $(basename "$app" .app) in ${place}." || echo "Couldn't delete ${app}. Drag it to the Trash."
    done
  done
  if [[ -n "${QLP_FOLDER:-}" ]]; then echo "Put version $version in $folder."; return; fi
  "$tools/lsregister" -f "$folder/$name"
  pluginkit -a "$folder/$name/Contents/PlugIns/QLProducerPreview.appex" 2>/dev/null || true
  # Nobody but the person at the Mac can give the permission for Space, and only once: updates and installing again keep it. So the
  # first time the app goes straight to it, and whoever has it isn't asked.
  if [[ "$(defaults read com.shrey.waveql didFinishSetup 2>/dev/null)" == 1 ]]; then
    open "$folder/$name"
    echo "Done. QuickLurk $version is open. It updates itself."
  else
    open "$folder/$name" --args --setup
    echo "Done. QuickLurk $version is open, and updates itself from now on."
    echo "One switch is left, and macOS asks for it only once: click Open System Settings and switch on QuickLurk. After that, Space plays sounds in Finder."
  fi
}
main "$@"
