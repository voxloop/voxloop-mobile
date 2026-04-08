#!/bin/bash
set -euo pipefail

strip_codesign_blockers() {
  local framework="$1"
  local touched=0

  if /usr/bin/xattr -p com.apple.FinderInfo "$framework" >/dev/null 2>&1; then
    /usr/bin/xattr -dr com.apple.FinderInfo "$framework" || true
    touched=1
  fi

  if /usr/bin/xattr -p "com.apple.fileprovider.fpfs#P" "$framework" >/dev/null 2>&1; then
    /usr/bin/xattr -dr "com.apple.fileprovider.fpfs#P" "$framework" || true
    touched=1
  fi

  if /usr/bin/xattr -p com.apple.ResourceFork "$framework" >/dev/null 2>&1; then
    /usr/bin/xattr -dr com.apple.ResourceFork "$framework" || true
    touched=1
  fi

  if (( touched )); then
    echo "Stripped codesign-blocking extended attributes from $framework"
  fi
}

scan_framework_dir() {
  local dir="$1"

  [[ -d "$dir" ]] || return 0

  while IFS= read -r -d '' framework; do
    strip_codesign_blockers "$framework"
  done < <(/usr/bin/find "$dir" -maxdepth 1 -type d -name '*.framework' -print0)
}

project_root="${FLUTTER_APPLICATION_PATH:-$SRCROOT/..}"
flutter_build_dir="${FLUTTER_BUILD_DIR:-build}"

scan_framework_dir "${TARGET_BUILD_DIR:-}"
scan_framework_dir "${TARGET_BUILD_DIR:-}/${FRAMEWORKS_FOLDER_PATH:-}"
scan_framework_dir "$project_root/$flutter_build_dir/native_assets/ios"
