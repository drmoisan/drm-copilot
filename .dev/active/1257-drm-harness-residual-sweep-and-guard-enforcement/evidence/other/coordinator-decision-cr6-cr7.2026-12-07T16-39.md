# Coordinator Decision: CR-6 and CR-7 (#1257)

Timestamp: 2026-12-07T16-39
Command: read of coordinator entry 2026-12-07T16:37:26Z in artifacts/orchestration/epic-orchestrator-state.json of the integration worktree
EXIT_CODE: 0
Output Summary: The epic coordinator made this decision autonomously at 2026-12-07T16:37:26Z. It is not an owner decision. Text as given to this child:

> The green-run requirement for ci.yml and _drm-harness-extension-tests.yml (CR-6), and the Linux-only shell-coverage (Bats + kcov) evidence (CR-7), are deferred to the integration pull request into main, which may not merge without them green. They are UNVERIFIED, pending integration CI, and non-blocking for the child, consistent with child_ci integration_only. No child CI dispatch.

The deferral covers those two findings only. Their rows are reported as UNVERIFIED, never as passed, and their acceptance criteria stay unchecked.
