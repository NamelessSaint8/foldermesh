# Requirements

The [MVP plan](../MVP-PLAN.md) governs acceptance. The present requirements apply to Milestone 0.

- **M0-01** Initialize Git and GSD, preserve the supplied inputs, and verify Ponytail Ultra and OpenWolf start-up.
- **M0-02** Commit pinned Rust, Slint, and Turso dependencies. Exercise a write, commit, close, reopen, and read on Windows x64, macOS arm64, iOS arm64, and Android arm64. Simulator and emulator smoke jobs must also run.
- **M0-03** Prove an iOS File Provider request while the app is suspended, App Group handoff and recovery, and an Android document open on physical devices. Confirm Apple signing, desktop packaging, and local-network permissions.
- **M0-04** Use CodeHealth MCP on the checked-in config, staged source, and the PR change set. GitHub must enforce CodeScene quality gates, new source ≥9.5, modified source ≥9.0, no score drop, and no new findings under the tightened rules.
- **M0-05** Require `code-health`, `rust-quality`, `core-coverage`, and `platform-builds` on `main`. Measure at least 90% line coverage in each of core and storage. Show a clean PR passing and an intentional regression blocking merge. Exercise docs-only, rename, and analyzer failure paths.
- **M0-06** Freeze the reference hardware, OS builds, 500,000-file fixture, timing boundaries, and sample counts for later performance testing.

When subsequent phases add sync behavior, extend the required coverage checks to conflicts, deletion safety, scope enforcement, queue fairness, disconnects, and interrupted filesystem and database commits as those behaviors land.
