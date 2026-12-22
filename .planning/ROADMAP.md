# Roadmap

- [ ] **Phase 1: Bootstrap and platform proof** — MVP Milestone 0. See [verification](phases/01-bootstrap/01-01-VERIFICATION.md).
- [ ] **Phase 2: End-to-end desktop sync** — MVP Milestone 1.
- [ ] **Phase 3: Responsive desktop and recents** — MVP Milestone 2.
- [ ] **Phase 4: Mobile sync and native files** — MVP Milestone 3.
- [ ] **Phase 5: Signed four-platform beta** — MVP Milestone 4.

## Phase Details

### Phase 1: Bootstrap and platform proof

**Goal**: Prove the four-platform bootstrap and required merge checks before sync feature work.
**Requirements**: M0-01, M0-02, M0-03, M0-04, M0-05, M0-06
**Plans**: 1 plan

**Success Criteria** (what must be TRUE):
1. Windows x64, macOS arm64, iOS, and Android build and recover the same committed Turso record.
2. Physical iOS and Android devices pass their native file-access proofs. The Apple signing, desktop packages, and LAN permission behavior are recorded.
3. GitHub enforces the four checks on `main`. The bootstrap and intentional regression PRs demonstrate the two outcomes with the pinned analyzer.
4. The repeatable fixture, reference devices and LAN, timing boundaries, and sample counts are recorded.

Plans:
- [ ] 01-01-PLAN.md — Build, verify, and enforce the bootstrap.

### Phase 2: End-to-end desktop sync

**Goal**: Windows and macOS pair and converge through file changes, conflicts, and interruptions.
**Depends on**: Phase 1

### Phase 3: Responsive desktop and recents

**Goal**: Startup scheduling, bounded workers, native recents, and queue fairness meet the performance gates.
**Depends on**: Phase 2

### Phase 4: Mobile sync and native files

**Goal**: Both mobile clients pair, open, pin, and resume through system providers and lifecycle transitions.
**Depends on**: Phase 3

### Phase 5: Signed four-platform beta

**Goal**: Signed installs and upgrades pass cross-device tests and the planned performance checks.
**Depends on**: Phase 4
