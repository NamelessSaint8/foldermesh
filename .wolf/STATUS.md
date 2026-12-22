---
description: Foldermesh session handoff
budget_tokens: 1000
---

# Foldermesh status

Updated 2026-12-22.

Milestone 0 remains open. Read [GSD state](../.planning/STATE.md) and the [verification record](../.planning/phases/00-bootstrap/00-01-VERIFICATION.md).

- The initial acceptance contract is on `main`. The pinned scaffold and workflow are in [PR 1](https://github.com/NamelessSaint8/foldermesh/pull/1). [PR 2](https://github.com/NamelessSaint8/foldermesh/pull/2) is the temporary regression check.
- The four checks are required by the live `main` ruleset. The CodeScene project and CI secret are pending owner setup.
- Windows and macOS builds have reopened the Turso record. Local Windows formatting, Clippy, tests, and coverage passed. Apple and Android device evidence is tracked in GSD.
- OpenWolf 2.5.3 is installed. PM2 started its daemon, and the standalone startup hook emitted context. Codex workspace and hook trust need to be confirmed before testing automatic startup.
