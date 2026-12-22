#!/bin/bash
set -euo pipefail

case "$PLATFORM_NAME" in
    iphonesimulator) target=aarch64-apple-ios-sim ;;
    iphoneos) target=aarch64-apple-ios ;;
    *) echo "Unsupported iOS SDK: $PLATFORM_NAME" >&2; exit 1 ;;
esac
export PATH="$HOME/.cargo/bin:$PATH"
export IPHONEOS_DEPLOYMENT_TARGET="$IPHONEOS_DEPLOYMENT_TARGET"
export CARGO_TARGET_DIR="$DERIVED_FILE_DIR/cargo"
cd "$SRCROOT/../.."
cargo clippy --locked --target "$target" -p foldermesh --bin foldermesh -- -D warnings
cargo build --locked --target "$target" -p foldermesh --bin foldermesh
install -m 755 "$CARGO_TARGET_DIR/$target/debug/foldermesh" "$TARGET_BUILD_DIR/$EXECUTABLE_PATH"
