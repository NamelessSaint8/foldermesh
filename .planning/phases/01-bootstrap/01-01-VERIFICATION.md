---
phase: 01-bootstrap
status: open
date: 2026-12-22
---

# Milestone 0 verification

| Requirement | Evidence | Status |
| --- | --- | --- |
| M0-01 | GSD 1.25.0 resolved phase `01`, plan `01-01`, and all six requirements for MVP Milestone 0. GitHub `main` starts at `eba2eb7`. Ponytail 5.4.0's startup hook read `ultra` from `%APPDATA%/ponytail/config.json` with a fresh session ID. OpenWolf 2.5.3 reported a live PM2 process and its standalone startup hook emitted context. A fresh Codex thread showed both installed startup hooks enabled and trusted after the owner approved them. | Verified |
| M0-02 | Local Windows x64 Slint launch displayed the reopened record. Windows formatting, Clippy, three tests, and ZIP packaging passed. [macOS arm64 CI](https://github.com/NamelessSaint8/foldermesh/actions/runs/51183945937/job/158085680402) passed Clippy, tests, ad hoc app signing, launch, and record reopen. [Windows CI](https://github.com/NamelessSaint8/foldermesh/actions/runs/51183945937/job/158085679755) also passed. [Android CI](https://github.com/NamelessSaint8/foldermesh/actions/runs/51183945937/job/158085680534) passed Clippy and builds for arm64 and x86_64 with NDK r30, Gradle APK packaging, and the API 35 emulator reopened the record. [iOS CI](https://github.com/NamelessSaint8/foldermesh/actions/runs/51183945937/job/158085681043) passed the unsigned arm64 device build, arm64 simulator build, and simulator database reopen. | Physical arm64 mobile execution pending |
| M0-03 | iOS File Provider and Android DocumentsProvider are read-only fixture probes. Android emulator instrumentation opened the recovered `smoke.txt` through `DocumentsProvider` after leaving the app, with instrumentation result `-1` (`RESULT_OK`). Pending signed iPhone suspension and App Group recovery, physical Android document open, and LAN permissions. | Open |
| M0-04 | MCP validated the supplied seven thresholds and the later Android adapter rule set. It passed six installation checks and reported no findings across 13 eligible files against `origin/main`. CI downloaded and verified the matching CodeScene CLI 1.0.66 (`ef04f6d`). | Local checks passed, authenticated CI pending |
| M0-05 | [Active main ruleset](https://github.com/NamelessSaint8/foldermesh/rules/30266183) requires `code-health`, `rust-quality`, `core-coverage`, and `platform-builds` from GitHub Actions with up-to-date PR checks and no bypass actors. Windows and [Linux CI](https://github.com/NamelessSaint8/foldermesh/actions/runs/51182162971/job/158079483757) measured 100% line coverage in each crate. Windows JSON totals report 14/14 core lines and 55/55 storage lines. Storage region coverage was 90.08%. | Full enforcement demonstration pending |
| M0-06 | Generated the fixture and recorded its digest, the Windows candidate, and sample and timing rules in [PERFORMANCE.md](PERFORMANCE.md). | Reference devices and LAN assignment pending |

## Merge-gate evidence

- The [bootstrap run at `d91c2bc`](https://github.com/NamelessSaint8/foldermesh/actions/runs/51183945937) passed `rust-quality`, `core-coverage`, and `platform-builds`. The only failed required check was `code-health`, which stopped before analysis because the Actions secret was missing.
- [Bootstrap PR](https://github.com/NamelessSaint8/foldermesh/pull/1) and [temporary regression PR](https://github.com/NamelessSaint8/foldermesh/pull/2) both reported `BLOCKED`. GitHub Actions failed CodeHealth at the missing secret, before analysis. MCP independently scored the temporary source file 7.05 and reported complexity 15 against warning threshold 7. The GitHub regression proof still needs a credentialed run that fails on this finding.
- The real CLI validated a docs-only change and the gate reported its empty scope. Local fixtures with simulated analyzer responses exercised rename baseline selection, a drop from 9.6 to 9.2, a nonzero analyzer exit, and a missing delta coverage count. All produced the expected outcomes.
- Android’s `DocumentsProvider` override signatures use Android's required string and primitive arguments. Two argument-type rules are scoped to that Java file. All seven complexity, nesting, and length thresholds also apply there, and the file remains subject to the score floors. MCP rated the adapter 10.0.

## Current dependencies

- GitHub Actions CodeScene CLI credentials come from the `CS_ACCESS_TOKEN` repository secret. The owner will connect the new repository to CodeScene and confirm the secret is configured. RustMap is the observed precedent for a CodeScene App check, `cs-coverage` submission, and an Actions secret of the same name.
- A signed physical iPhone run needs an Apple Developer team, registered app and extension IDs, matching App Group entitlement and provisioning, and access to a device. A physical Android run needs an arm64 device with USB debugging or an equivalent test service.
- The iOS snapshot proof keeps Turso app-owned and publishes one atomic file plus an extension receipt in the App Group. Shared Turso access, process recovery, and LAN permissions require separate evidence before closing this milestone.
- The first iOS simulator install rejected the extension bundle because its `Info.plist` lacked `CFBundleName`. After adding the key to the app and extension, the simulator passed installation, launch, and database reopen. The extension's enumeration capability and App Group declaration match its signing entitlements. These still require the physical device test.
- Direct Android cross-compilation on Windows linked against `advapi32` through the Turso SDK. Linux CI and a local WSL build both use the Linux NDK. The first emulator launch exposed Skia 0.157's newer C++ runtime requirement. NDK `30.0.16248370` matches Slint 1.19.1's pinned Android toolchain and resolves the crash.
