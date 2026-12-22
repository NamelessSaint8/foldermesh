---
description: Foldermesh session handoff
budget_tokens: 1000
---

# Foldermesh status

Updated 2026-12-22.

Milestone 0 remains open. Read [GSD state](../.planning/STATE.md) and the [verification record](../.planning/phases/01-bootstrap/01-01-VERIFICATION.md).

- The initial acceptance contract is on `main`. The pinned scaffold and workflow are in [PR 1](https://github.com/NamelessSaint8/foldermesh/pull/1). [PR 2](https://github.com/NamelessSaint8/foldermesh/pull/2) is the temporary regression check.
- The four checks are required by the live `main` ruleset. The CodeScene project and CI secret are pending owner setup.
- CI built all four targets. Windows, macOS, the iOS simulator, and the Android API 35 emulator reopened the Turso record. The Android emulator also passed the native provider check. Physical mobile device evidence is tracked in GSD.
- OpenWolf 2.5.3 is installed and running. A fresh Codex thread showed the OpenWolf and Ponytail startup hooks enabled and trusted. Ponytail's configured default is Ultra.
