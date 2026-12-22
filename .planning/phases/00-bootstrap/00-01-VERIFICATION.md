---
phase: 00-bootstrap
status: open
date: 2026-12-22
---

# Milestone 0 verification

| Requirement | Evidence | Status |
| --- | --- | --- |
| M0-01 | GSD 1.25.0 located phase `00` and resolved plan `00-01`. GitHub `main` starts from acceptance commit `eba2eb7`. Ponytail 5.4.0 startup hook loaded `ultra` from `%APPDATA%/ponytail/config.json` for a new session ID. OpenWolf 2.5.3 reported a live PM2 heartbeat and its installed session-start hook emitted context for a new session ID. | Local tooling verified |
| M0-02 | Windows built and passed three workspace tests. Simulator, emulator, and native targets are tracked below as evidence becomes available. | Open |
| M0-03 | iOS File Provider and Android DocumentsProvider are read-only fixture probes. Pending signed iPhone suspension and App Group recovery, physical Android document open, and LAN permissions. | Open |
| M0-04 | MCP validated one ruleset with seven threshold overrides, passed six installation checks including OAuth and Cloud connectivity, and checked five staged Rust files with no findings in the first preflight. CI pins the same CLI build, 1.0.66 (`ef04f6d`). | Full PR scan pending |
| M0-05 | [Active main ruleset](https://github.com/NamelessSaint8/foldermesh/rules/30266183) requires `code-health`, `rust-quality`, `core-coverage`, and `platform-builds` from GitHub Actions. It requires PRs and up-to-date checks with no bypass actors. Windows `cargo llvm-cov` 0.9.4 measured sync core 100.00% and storage 90.08%. | Live PR enforcement proofs pending |
| M0-06 | Benchmark protocol captured in [PERFORMANCE.md](PERFORMANCE.md). | Reference hardware and OS assignments pending |

## Current dependencies

- GitHub Actions CodeScene CLI credentials come from the `CS_ACCESS_TOKEN` repository secret. The owner will connect the new repository to CodeScene and confirm the secret is configured. RustMap is the observed precedent for a CodeScene App check, `cs-coverage` submission, and an Actions secret of the same name.
- A signed physical iPhone run needs an Apple Developer team, registered app and extension IDs, matching App Group entitlement and provisioning, and access to a device. A physical Android run needs an arm64 device with USB debugging or an equivalent test service.
- The iOS snapshot proof keeps Turso app-owned and publishes one atomic file plus an extension receipt in the App Group. Shared Turso access, process recovery, and LAN permissions require separate evidence before closing this milestone.
