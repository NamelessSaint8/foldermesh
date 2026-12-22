# Foldermesh MVP plan

*Foldermesh is the working name for the four-platform beta.*

## What ships

A user pairs a Windows PC, Mac, iPhone, or Android phone with an approved peer on the same LAN, shares a folder, and can see which files are pending on each device. After reconnecting, a recently opened document should move ahead of routine backlog. The app should remain responsive during login and during a large initial scan. The first release is a signed four-platform beta, with Windows x64, Apple silicon Mac, iOS arm64, and Android arm64 as the proposed initial targets.

| Platform | MVP experience |
| --- | --- |
| Windows | Sync user-selected folders with Explorer. Optional launch at sign-in. Read the user's Recent Items shortcuts on demand and match stored target paths to pending files. Run bulk workers in Windows background mode. |
| macOS | Sync user-selected Finder folders. Optional launch at login. Query Spotlight's `kMDItemLastUsedDate` within shared roots and replay FSEvents from the last committed cursor where possible. Schedule bulk work with background QoS. |
| iOS | Browse, pin for offline use, and sync shared files in Slint. Expose them in Files through a File Provider extension. Prioritize content requests and sync on foreground resume, with system-scheduled background catch-up. |
| Android | Browse, pin for offline use, and sync shared files in Slint. Expose them in the system file picker through `DocumentsProvider`. Prioritize document opens and use constrained WorkManager jobs for background catch-up. |

Platform references are available for [Windows Recent Items](https://learn.microsoft.com/en-us/windows/desktop/api/shlobj_core/nf-shlobj_core-shaddtorecentdocs), [Windows background scheduling](https://learn.microsoft.com/en-us/windows/desktop/api/processthreadsapi/nf-processthreadsapi-setthreadpriority), [Spotlight last-used dates](https://developer.apple.com/documentation/coreservices/kmditemlastuseddate), [FSEvents replay](https://developer.apple.com/library/archive/documentation/Darwin/Conceptual/FSEvents_ProgGuide/UsingtheFSEventsFramework/UsingtheFSEventsFramework.html), and [macOS QoS](https://developer.apple.com/documentation/apple-silicon/tuning-your-code-s-performance-for-apple-silicon).

Ship manual pairing and a direct connection to a reachable peer as the baseline. A desktop can serve as a reachable peer for either phone, and already verified pinned copies remain usable offline. The launch scope includes regular files and directories, two-way edits, renames, deletes, conflicts, resumable transfers, and per-peer status. Later releases can add public discovery and relays, Syncthing protocol compatibility, desktop on-demand placeholders, and additional OS or CPU targets.

## Shared engine and state

- Use Rust for the index, file versioning, reconciliation, work queue, and peer transport. Use Slint for device setup, folder status, pending files, conflicts, pause, and **Sync first**. Keep filesystem notifications, mobile document providers, lifecycle scheduling, and permissions in platform adapters. Pin a compatible Rust, Slint, and Turso toolchain once builds are proven on all targets. [Slint mobile platforms](https://docs.slint.dev/latest/docs/slint/guide/platforms/mobile/general/) · [Turso local Rust SDK](https://docs.turso.tech/sdk/rust/quickstart)
- Use one embedded Turso index per installation, opened outside the UI thread. Store metadata, versions, local change sequences, per-peer cursors and confirmations, pending work, and resumable transfer state. File contents live in the filesystem or the mobile cache. Peers exchange versioned index updates and file contents directly. Use an established authenticated transport library and explicit device approval.
- Use a unique `(folder_id, relative_path)` key for file lookup, `(folder_id, change_seq)` for ordered updates, and `(folder_id, peer_id, file_id)` for unresolved work. Keep per-peer summaries in the same transaction as pending-work changes. Store resume cursors with their index generation and fall back to a fresh index exchange if a cursor is stale. Keep deletion records sufficient for safe reconnects.
- Stage incoming data, verify it, and apply the replacement with an OS-appropriate atomic operation. Recover interrupted installs and acknowledge only once the file and its applied version are recorded. Use version vectors for concurrent edits and preserve conflicts visibly. An unavailable root, revoked permission, or interrupted enumeration must never be interpreted as a folder-wide delete. Verify path containment, case and Unicode collisions, and replay safety on real filesystems.
- For iOS, prove the app and extension can coordinate shared state in an App Group before implementing the rest of the provider. Test serialized database access, handoff, termination, and recovery on a physical device. If a shared database fails that test, keep an app-owned index and publish snapshots to the shared container. Let the extension fetch requested content from an approved peer and write a durable receipt for the app to apply on resume. Test the local-network permission in the foreground and verify the extension can serve a file while the app is suspended. [Apple App Groups](https://developer.apple.com/documentation/xcode/configuring-app-groups) · [Apple local-network privacy](https://developer.apple.com/documentation/technotes/tn3179-understanding-local-network-privacy) · [Apple File Provider requests](https://developer.apple.com/documentation/fileprovider/nsfileproviderreplicatedextension/fetchcontents%28for%3Aversion%3Arequest%3Acompletionhandler%3A%29) · [Android document opens](https://developer.android.com/reference/android/provider/DocumentsProvider#openDocument(java.lang.String,java.lang.String,android.os.CancellationSignal))

## Startup and scheduling

1. **Open quickly.** Load folder summaries and the last confirmed peer state, start watchers, and return control to Slint. Show **Checking changes** when the cached state is stale. Start routine catch-up after the login burst and resume scans in bounded, persisted batches. Use a throttled scan when the OS journal is unavailable or has gaps. Space verification scans across folders.
2. **Limit bulk work across all folders.** Start with one scanner and one hashing worker per device, bounded outstanding reads, and short Turso write transactions. Coalesce duplicate events, reuse hashes when the file's identity and change metadata still agree, and keep a normal-priority turn for live edits. Let bulk work yield between batches or transfer chunks. Keep mobile catch-up resumable and constrain routine work by network and power. [Apple background scheduling](https://developer.apple.com/documentation/backgroundtasks/choosing-background-strategies-for-your-app) · [Android WorkManager](https://developer.android.com/develop/background-work/background-tasks/persistent)
3. **Boost recent work at the receiving device.** An explicit open or **Sync first** outranks recently opened files. Recent opens outrank routine backlog, with recent edits as a fallback and a boost that expires. Give ordinary transfers a guaranteed share of the queue. Reordering affects eligible transfers only, after conflict and dependency checks. On mobile, record local recency from Slint opens and content requests through the native providers. Deduplicate repeated requests and keep listing and thumbnail activity out of the signal.
4. **Use OS recents on demand.** On Windows, read a bounded set of stored shortcut targets without opening target files. On macOS, run a short, folder-scoped Spotlight query on the existing index. On peer reconnect or when the queue becomes active, allow a bounded refresh before choosing the next bulk transfer. Reuse a short-lived in-memory result and continue with the existing queue if the lookup times out. Match against the sync index, keep the usage signal on-device, and update priorities only for matching pending rows. OS coverage varies by application and indexing settings.

## Proposed performance acceptance targets

Use release builds, a fixed 500,000-file fixture with mostly 1–8 KiB files and a nested directory tree, a reachable peer on the same LAN, and fixed Windows and Mac reference machines with SSDs. Test on at least one physical iPhone and Android phone. Freeze the fixture, hardware profile, OS versions, timing boundaries, and sample counts during the first milestone. Treat the numbers below as proposed beta gates. Record absolute metrics and the before/after comparison in the release report.

| Gate | Acceptance target |
| --- | --- |
| Desktop startup | p95 of **1.5 s** from cold app launch to interactive Slint with the last indexed summary. The folder walk runs separately. |
| Login and foreground responsiveness | p95 launch time of the same browser or editor rises by at most **10% or 100 ms, whichever is larger**, with sync enabled. Run once after sign-in and again during bulk indexing. |
| Idle desktop use | Over 15 minutes with all peers current and no folder activity, average CPU stays below **1% of one logical core**. The trace shows zero scheduled recents refreshes and zero full scans in that window, using the default maintenance schedule outside the window. |
| Single small edit under load | p95 from saving a stable local edit to visible pending status is **500 ms**. p95 to confirmed application by an already-connected peer is **3 s** for a file up to 64 KiB, while the receiver has a bulk backlog. |
| Recent-file priority | Open a synced file normally in Explorer or Finder, then reconnect with its newer version and a bulk backlog pending. An eligible recent file is chosen before ordinary queued files at the next available scheduling opportunity. Prove ordinary work still advances during repeated priority requests. |
| Mobile availability and resume | With a reachable desktop peer and a backlogged queue, p95 to open a requested uncached file up to 64 KiB is **3 s** after the provider receives the request on the reference LAN with the connection established. A pinned file opens offline. Interrupt a transfer by suspending the app or losing Wi-Fi and verify it resumes from its last verified checkpoint. |

Capture watcher-to-queue, hash, database commit, transport, and peer-apply timings. Use Turso `EXPLAIN QUERY PLAN` to verify file lookups, cursor deltas, and pending work use the intended indexes at fixture size. Run deterministic ordering and recovery checks on every PR. Run timing gates on dedicated Windows and Mac hardware and physical phones for beta candidates, with a smaller repeatable benchmark in CI. [Turso query optimizer](https://github.com/tursodatabase/turso/blob/main/core/translate/optimizer/OPTIMIZER.md)

## Code quality and GitHub enforcement from the first feature PR

Reuse the team's existing CodeScene organization, GitHub integration, CI authentication, and ownership conventions. Keep the same CodeScene release in MCP and CI where the tooling allows it. Put this project's policy under version control and use tighter thresholds for this greenfield codebase. CodeHealth MCP provides local feedback and GitHub required checks enforce the merge policy. [CodeScene GitHub Checks](https://helpcenter.codescene.com/en/help/articles/4323238-integrating-codescene-with-github-checks) · [CodeScene CLI](https://www.codescene.io/docs/cli/index.html) · [GitHub rulesets](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets/available-rules-for-rulesets)

| Required check | Merge policy |
| --- | --- |
| `code-health` | New handwritten app-source files score **≥ 9.5**. Modified files score **≥ 9.0** and their score cannot drop. CodeScene quality gates must pass and newly introduced findings from the tightened complexity, nesting, and size rules block merge. Apply this to supported handwritten source, including Rust, Swift, and Kotlin. Exclude generated and vendored code and deliberate analyzer fixtures by explicit path. |
| `rust-quality` | `cargo fmt --all --check`, Clippy with `-D warnings` on supported targets and feature sets, and locked dependency builds and tests. Use a separate run per platform when features are platform-specific. |
| `core-coverage` | **≥ 90% line coverage in each** of the sync engine and storage crates using `cargo llvm-cov`. Require behavior tests for conflicts, deletion safety, scope enforcement, queue fairness, disconnects, and interrupted filesystem and database commits. [cargo-llvm-cov](https://github.com/taiki-e/cargo-llvm-cov) |
| `platform-builds` | Required Windows and macOS builds and smoke tests, iOS simulator build and smoke test, Android APK build and emulator smoke test. Compile Slint UI and run migration tests through the pinned Turso engine. Gate signed beta artifacts on real-device checks. [GitHub runner reference](https://docs.github.com/en/actions/reference/runners/github-hosted-runners) |

### Validated CodeScene rules

CodeHealth MCP validated the following configuration and reported all seven overrides for Rust, Swift, and Kotlin. The original function thresholds were 9 for complexity warnings, 4 for nesting depth, and 70 lines for length warnings. The numbers below are analyzer trigger values. The GitHub score floor and no-regression rule are enforced separately. [CodeScene rule configuration](https://helpcenter.codescene.com/en/articles/0926097-how-to-customize-code-health-rules-with-codescenecode-health-rulesjson)

Keep the validated configuration in [code-health-rules.json](.codescene/code-health-rules.json).

| CodeScene rule | Warning | Alert |
| --- | --- | --- |
| Function cyclomatic complexity | 7 | 12 |
| Function nesting depth | 3 | |
| Function lines of code | 50 | 100 |
| File lines of code | 450 | 900 |

### Day-zero pipeline

1. Use MCP `pre_commit_code_health_safeguard` on staged source and `analyze_change_set` against the PR base before handoff. Use `code_health_review` for flagged files and `rules_config_validate` whenever the policy changes. Put the team's usual local instructions in the new repo during bootstrap.
2. In GitHub Actions, validate the config, identify applicable changed files from the PR or merge-group base and candidate SHAs, and run the pinned CLI's `cs delta --output-format json --include-metadata` and `cs review --output-format json` commands. Inspect the delta's status and coverage. Compare per-file base and candidate scores under the same effective rules and account for renames. Fail on missing results for expected files, tool failures, or an unmet gate. A docs-only change reports why it has zero analyzable files and still posts the check. [CodeScene command reference](https://codescene.io/docs/cli/command-reference.html)
3. Make all four jobs required on `main` through the existing ruleset pattern. Trigger on every PR and on `merge_group` if using a merge queue. Keep credentials scoped to trusted workflows and use the team's approved CodeScene path for fork PRs. Require the same policy for any submission path. Route changes to metrics, exclusions, and workflow logic through the existing code owners. [GitHub required-check behavior](https://docs.github.com/en/pull-requests/how-tos/merge-and-close-pull-requests/troubleshooting-required-status-checks) · [GitHub fork workflow permissions](https://docs.github.com/en/actions/reference/security/securely-using-pull_request_target)
4. Prove the gates before feature work. Open a clean bootstrap PR and a temporary PR with an intentional maintainability regression. Confirm one passes and the other cannot merge. Also exercise docs-only, rename, and analyzer-failure paths. Record the check results alongside the pinned CLI version.

## Delivery milestones

| Milestone | Exit criteria |
| --- | --- |
| **0. Bootstrap and platform proof** | Required GitHub checks and CodeHealth preflight work. All four targets build and reopen an embedded Turso database with a committed row. Prove a File Provider request with the iOS app suspended and an Android document open on real devices. Confirm Apple signing, desktop packaging, and LAN permissions early. |
| **1. End-to-end desktop sync** | Windows and macOS pair and converge after create, edit, rename, delete, conflicting edits, and interruption. Slint shows the last confirmed version per peer. Indexed small deltas and single-file lookups work against the large fixture. |
| **2. Responsive desktop and recents** | Startup scheduling, bounded workers, and OS recents are integrated. An ordinary Explorer and Finder open each promotes a pending file. Both desktop performance gates and queue fairness pass on reference hardware. |
| **3. Mobile sync and native files** | iOS and Android pair to a desktop peer, can open and pin files, sync supported edits back, and resume after suspension or loss of connectivity. Provider calls and lifecycle constraints are verified on real devices. |
| **4. Signed four-platform beta** | Install and upgrade each package. Pass Windows↔Mac, iOS↔desktop, and Android↔desktop scenarios, including two devices editing offline and a phone reconnecting to a large backlog. Publish beta artifacts and the correctness and performance results through the team's release process. |

The first repository decision is which existing CodeScene project and GitHub ruleset to use as the reference. The validated rules are ready in this workspace. Live GitHub checks and target builds are milestone 0 deliverables.
