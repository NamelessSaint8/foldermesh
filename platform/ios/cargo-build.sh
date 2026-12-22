#!/bin/bash
set -euo pipefail

case "$PLATFORM_NAME" in
    iphonesimulator) target=aarch64-apple-ios-sim ;;
    iphoneos) target=aarch64-apple-ios ;;
    *) echo "Unsupported iOS SDK: $PLATFORM_NAME" >&2; exit 1 ;;
esac
export PATH="$HOME/.cargo/bin:$PATH"
export CARGO_TARGET_DIR="$BUILD_DIR/foldermesh-cargo"
cd "$SRCROOT/../.."
cargo clippy --locked --target "$target" -p foldermesh --bin foldermesh -- -D warnings
if [[ "$CONFIGURATION" == Debug ]]; then
    profile=dev
    directory=debug
else
    profile=release
    directory=release
fi
cargo build --locked --target "$target" --profile "$profile" -p foldermesh --bin foldermesh
install -m 755 "$CARGO_TARGET_DIR/$target/$directory/foldermesh" "$TARGET_BUILD_DIR/$EXECUTABLE_PATH"
