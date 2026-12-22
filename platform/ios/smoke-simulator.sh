#!/usr/bin/env bash
set -euo pipefail

app=dev.foldermesh.smoke
device=$(xcrun simctl list devices available -j | python3 -c '
import json, sys
devices = json.load(sys.stdin)["devices"]
print(next(device["udid"] for runtime in devices.values() for device in runtime if "iPhone" in device["name"]))
')
xcrun simctl boot "$device"
xcrun simctl bootstatus "$device" -b
xcrun simctl install "$device" "$1"
container=$(xcrun simctl get_app_container "$device" "$app" data)
logs=$(mktemp -d)
xcrun simctl launch --stdout="$logs/stdout" --stderr="$logs/stderr" "$device" "$app"
for _ in {1..60}; do
    result="$container/Library/Application Support/Foldermesh/smoke.txt"
    if test -f "$result"; then
        grep -Fx 'Foldermesh database reopened successfully' "$result"
        exit 0
    fi
    sleep 1
done
cat "$logs/stdout" "$logs/stderr" >&2
echo 'Foldermesh never wrote the simulator smoke record' >&2
exit 1
