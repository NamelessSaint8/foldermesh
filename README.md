# Foldermesh

Foldermesh is a four-platform LAN folder sync project. The current milestone proves that the Slint app can commit a record in embedded Turso, close the database, reopen it, and show the recovered record. See the [MVP plan](MVP-PLAN.md) and [verification record](.planning/phases/00-bootstrap/00-01-VERIFICATION.md) for acceptance and evidence.

```sh
cargo build --locked --workspace
cargo run --locked -p foldermesh
cargo run --locked -p foldermesh -- --smoke ./target/smoke-data
```

## Working on Foldermesh

Use GSD for milestone work. Run `openwolf init --agent codex` from the repository root after each new clone to generate the machine-local hook paths. Trust the workspace in Codex, then review and trust the installed OpenWolf hooks in `/hooks`. New sessions in the trusted workspace load `AGENTS.md` and invoke OpenWolf's `SessionStart` handler. OpenWolf also keeps a local PM2 daemon for the workspace.

Ponytail's Windows default loads from `%APPDATA%/ponytail/config.json` once its plugin hooks are trusted. Set `defaultMode` to `ultra` in that file to use the same default on a new machine. A configured `PONYTAIL_DEFAULT_MODE` environment variable takes precedence.

## Platform proofs

- Windows uses a ZIP containing the native x64 executable. macOS uses an ad hoc signed arm64 `.app` bundle. The platform jobs launch each desktop build and wait for the recovered record.
- iOS uses Xcode 16.4 and XcodeGen 2.44.1. Run `xcodegen generate --spec platform/ios/project.yml`, then build the `Foldermesh` scheme. On a provisioned iPhone, run the app once, wait for the database result, send it to the background, wait for suspension, and open `smoke.txt` in Files under Foldermesh. Check the App Group `fetch-receipt.txt` timestamp against the device trace. After relaunch, use Files’ **Remove Download** before opening again, and confirm the receipt advanced.
- Android uses Gradle 8.9, JDK 21, Android API 35, NDK 30.0.16248370, and `cargo-ndk` 4.1.2. The NDK pin matches the C++ runtime used by Slint's prebuilt Skia. The CI recipe builds APKs with both arm64 and emulator libraries. With a physical arm64 device attached through ADB, run `bash platform/android/smoke.sh` from the root. Also browse Foldermesh in the system document picker and open `smoke.txt` after backgrounding the app.

## GitHub checks

The `main` ruleset requires `code-health`, `rust-quality`, `core-coverage`, and `platform-builds`. Configure the CLI token under repository **Settings → Secrets and variables → Actions → Repository secrets** as `CS_ACCESS_TOKEN`. Fork source changes require maintainer review and a trusted branch in the base repository to run the token-backed check. Docs-only changes validate the rules and report the empty app-source scope.
