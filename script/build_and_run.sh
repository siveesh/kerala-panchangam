#!/usr/bin/env bash
set -euo pipefail
mode="${1:-run}"
case "$mode" in run|--verify|--logs|--telemetry|--debug) ;; *) echo "Usage: $0 [--verify|--logs|--telemetry|--debug]" >&2; exit 2;; esac
project_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$project_root"
app_name="Siveesh's Calendar"
app_bundle="$project_root/.codex/widget-refresh/DerivedData/Build/Products/Debug/$app_name.app"
pkill -x "$app_name" >/dev/null 2>&1 || true
xcodebuild -project MalayalamPanchangamCalendar.xcodeproj -scheme "$app_name" -configuration Debug \
  -derivedDataPath .codex/widget-refresh/DerivedData -allowProvisioningUpdates build
if [[ "$mode" == --debug ]]; then
  exec lldb -- "$app_bundle/Contents/MacOS/$app_name"
fi
/usr/bin/open -n "$app_bundle"
case "$mode" in
 --verify) sleep 2; pgrep -x "$app_name" ;;
 --logs|--telemetry) exec /usr/bin/log stream --info --style compact --predicate 'subsystem == "com.malayalampanchangam.calendar"' ;;
esac
