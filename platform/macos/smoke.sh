#!/usr/bin/env bash
set -euo pipefail

bundle="$1/Foldermesh.app"
mkdir -p "$bundle/Contents/MacOS"
install -m 755 "$2" "$bundle/Contents/MacOS/foldermesh"
cp platform/macos/Info.plist "$bundle/Contents/Info.plist"
codesign --force --sign - "$bundle"
export FOLDERMESH_DATA_DIR
FOLDERMESH_DATA_DIR=$(mktemp -d)
"$bundle/Contents/MacOS/foldermesh" &
pid=$!
trap 'kill "$pid" 2>/dev/null || true' EXIT
for _ in {1..60}; do
    kill -0 "$pid"
    if test -f "$FOLDERMESH_DATA_DIR/smoke.txt"; then
        grep -Fx 'Foldermesh database reopened successfully' "$FOLDERMESH_DATA_DIR/smoke.txt"
        exit 0
    fi
    sleep 1
done
exit 1
