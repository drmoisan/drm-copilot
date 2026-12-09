# Remediation Baseline Citation [P0-T5]

Timestamp: 2026-12-06T22-21
Command: none executed (citation of the orchestration's Phase 0 baseline artifacts, selected as the lexicographically greatest match of each pattern under evidence/baseline/)
EXIT_CODE: 0
Output Summary: The remediation cycle reuses the orchestration's Phase 0 baseline and runs no test suite here. Cited files and figures are below. Baseline per-file line coverage: scripts/product-rename/ProductRename.Mapping.psm1 199/199 (100%); scripts/dev-tools/Enter-DrmHarnessShell.ps1 was listed under its pre-sweep name scripts/dev-tools/Enter-DrmCopilotShell.ps1 at 0/6 (0%), the same 0/6 shown under the new name in the final gate.

| Gate | Baseline file | Pass | Fail | Skipped | Repo-wide coverage |
| --- | --- | --- | --- | --- | --- |
| Pester | .dev/active/1257-drm-harness-residual-sweep-and-guard-enforcement/evidence/baseline/gate-pester.2026-12-06T20-38.md | 33687 | 298 | 18 | line 96.92% (51361/52993) |
| pytest | .dev/active/1257-drm-harness-residual-sweep-and-guard-enforcement/evidence/baseline/gate-pytest.2026-12-06T20-42.md | 17144 | 2 | 6 | line 98.03% (35429/36140), branch 95.52% (13124/13740) |
| Jest (extension) | .dev/active/1257-drm-harness-residual-sweep-and-guard-enforcement/evidence/baseline/gate-jest.2026-12-06T20-43.md | 7373 | 2 | 0 | lines 97.73% (79198/81031), branches 95.25% (12722/13356) |

## Per-file baseline coverage (Pester)

| File | Covered | Total | Percent | Source row |
| --- | --- | --- | --- | --- |
| scripts/product-rename/ProductRename.Mapping.psm1 | 199 | 199 | 100 | gate-pester.2026-12-06T20-38.md |
| scripts/dev-tools/Enter-DrmHarnessShell.ps1 | 0 | 6 | 0 | gate-pester.2026-12-06T20-38.md, row `scripts/dev-tools/Enter-DrmCopilotShell.ps1` (pre-sweep name) |
