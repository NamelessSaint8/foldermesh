<!-- openwolf:begin -->
# OpenWolf

This project uses OpenWolf for context management. Read and follow .wolf/OPENWOLF.md at session start. Check .wolf/cerebrum.md before generating code. Grep .wolf/anatomy.md for a file's path before reading it (never read the whole index).
<!-- openwolf:end -->

## Milestone workflow

- Use GSD for every milestone. Start with `.planning/STATE.md`, `.planning/ROADMAP.md`, and `MVP-PLAN.md`. The MVP plan is the acceptance contract.
- Use `gsd-plan-phase` to turn acceptance criteria into executable plans, `gsd-execute-phase` to implement them, and `gsd-verify-work` to record dated evidence and blockers. Keep the milestone open until its acceptance criteria pass.
- Run CodeHealth MCP `rules_config_validate` after policy changes, `pre_commit_code_health_safeguard` on staged source, and `analyze_change_set` against the PR base. Review flagged files with `code_health_review`.
- Keep the CodeScene rules, score floors, and coverage floors under review by the repository's quality owners.
