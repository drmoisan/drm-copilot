# Pending Integration - #1257, Remediation Cycle 1 [P1-T7]

Timestamp: 2026-12-07T17-03
Command: classification of the CI-dependent items from remediation-inputs.2026-12-06T22-00.md, pending-integration.2026-12-06T21-17.md, and coordinator-decision-cr6-cr7.2026-12-07T16-39.md
EXIT_CODE: 0
Output Summary: CR-6, CR-7, and two bats nodes are UNVERIFIED, pending integration CI. None of them has passed. They are non-blocking for this child under the coordinator decision, and the integration pull request into main may not merge without them green. No CI was dispatched. EXIT_CODE is the result of writing this record, not of any pending item.

| Item | Status | What closes it |
| --- | --- | --- |
| CR-6 | UNVERIFIED, pending integration CI | A green `ci.yml` run, including `drm-harness-extension-tests`, at the integration head, under the modified-workflow-needs-green-run rule and the coordinator deferral recorded for #1254. The ruleset update for the renamed required check is an owner action. |
| CR-7 | UNVERIFIED, pending integration CI | A green `shell-coverage / Shell Coverage (Bats + kcov)` job and its kcov artifact on the integration pull request. |
| tests/shell/test_codex_web_setup_source_safety.bats :: codex-web-setup.sh naming banner uses drm-harness | UNVERIFIED, pending integration CI | The same Linux-only job |
| tests/shell/test_codex_web_setup_pypi_connectivity.bats :: codex-web-maintenance.sh naming banner uses drm-harness | UNVERIFIED, pending integration CI | The same Linux-only job |

Shell-tool absence from P0-T4: none. shfmt and shellcheck are both present on the host.

Closed since the earlier record: the two `ProcessReductionChain.Ledger.Tests.ps1` nodes listed there now pass (task-check.P1-T1.2026-12-07T16-48.md). `.devcontainer/` is outside the discovery roots of `scripts/bash/shell-qc.sh`, so the shell-coverage job does not lint or measure `.devcontainer/post-create.sh`; its checks are the local ones in task-check.P1-T5.2026-12-07T17-02.md.
