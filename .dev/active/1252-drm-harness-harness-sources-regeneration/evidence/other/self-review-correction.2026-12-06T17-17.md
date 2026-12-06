# Self-Review Correction: row 3C (bats)

Timestamp: 2026-12-06T17-17
Corrects: evidence/qa-gates/self-review.2026-12-06T16-50.md, row `| 3C | bats | N/A | ... |`
Source finding: F1 of remediation-inputs.2026-12-06T17-05.md (PA-1, CR-1)

The self-review states that the two `.github/codex` scripts have no bats tests. That statement is incorrect. Three bats files read `.github/codex/codex-web-setup.sh` or `.github/codex/codex-web-maintenance.sh`:

- `tests/shell/test_codex_web_setup_apt_helpers.bats` (sources `codex-web-setup.sh`; 5 cases)
- `tests/shell/test_codex_web_setup_pypi_connectivity.bats` (sources `codex-web-setup.sh` and greps `codex-web-maintenance.sh`; 4 cases)
- `tests/shell/test_codex_web_setup_source_safety.bats` (greps `codex-web-setup.sh`; 2 cases)

The part of the row that remains correct: the `.github/codex/` folder is outside the shell-QC discovery roots and the kcov include pattern of `scripts/bash/shell-qc.sh`, so the CI coverage job does not measure the two scripts.

Corrected row 3C (bats): PASS under the pending-integration rule. Remediation cycle 1 ran the three files under kcov (evidence/qa-gates/bats-codex-web.2026-12-06T17-16.md): 11 cases, 9 passed, and the 2 failing banner cases are residual-owned and recorded in the 2026-12-06T17-17 addendum of evidence/other/pending-integration.2026-12-06T15-12.md. kcov line coverage of `codex-web-setup.sh` is 15.0% at the head and at the merge base; `codex-web-maintenance.sh` is not executed by any case.

The original self-review file is not edited; this note supersedes its row 3C bats entry.
