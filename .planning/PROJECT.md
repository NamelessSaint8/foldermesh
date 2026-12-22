# Foldermesh

Foldermesh is a Rust and Slint LAN folder sync app for Windows, macOS, iOS, and Android. An embedded Turso index stores metadata, versions, pending work, and peer state. The [MVP plan](../MVP-PLAN.md) defines scope and acceptance.

## Current milestone

Milestone 0 builds the workspace, proves an embedded database round trip and native file access, and makes the GitHub checks mandatory before feature work.

## Decisions

| Decision | Reason |
| --- | --- |
| Map MVP Milestone 0 to GSD phase `01` | GSD's roadmap parser starts phase numbering at 1. The MVP milestone numbers stay as written in the acceptance contract. |
| Track planning artifacts and run GSD sequentially for this bootstrap | The repository should retain the decisions, verification, and open dependencies. |
| Use an initial `main` commit containing the supplied files | The bootstrap PR can exercise the checks against the whole scaffold. |
| Use a storage-only smoke record and read-only provider fixtures | These isolate persistence and platform integration before sync feature work. |

The project pins Rust 1.99.1, Slint 1.19.1, and Turso 0.6.0 for the bootstrap. Ratification requires builds on all four targets.
