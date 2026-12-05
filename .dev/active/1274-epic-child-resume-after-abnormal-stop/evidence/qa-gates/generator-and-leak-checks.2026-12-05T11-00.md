# Generator and Leak Checks (issue #1274)

Task: [P6-T5]
Timestamp (UTC, read from the clock at write): 2026-12-05T11-00
Branch: bug/epic-child-resume-1274
Head: ddc29aa33

## Generator Checks

| Check | Command | Exit | Result |
|---|---|---|---|
| Harness generation | `pwsh -NoProfile -File scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check` | 0 | `harness-generation: no drift` |
| Codex agent variants | `env -u VIRTUAL_ENV poetry run python scripts/dev_tools/generate_codex_agent_variants.py --check` | 0 | no drift |

## Leak Scan

Command: `Invoke-PoshQCLeakScan -Root <worktree>` with the default scan folders of `config/poshqc-scan.json` (module `scripts/powershell/PoshQC/PoshQC.psd1`), run from a SCRATCH script.

- Summary line: `Leak scan: 964 files, 80 findings, 78 exempt, 2 allowlisted, 0 failures.`
- Exit: 0 (the function throws only when failures are present).
- Warning: the configured folder `tests/powershell` does not exist in this repository and was skipped by the scanner.
- A first run restricted to three folders (`-ScanFolders tests/scripts/claude-hooks,tests/scripts/claude-lib/child-recovery,tests/scripts/claude-runtime`) reported 2 `stale` allowlist failures for `tests/scripts/dev-tools/run-actionlint.EnvironmentIsolation.Tests.ps1`, a file outside those folders whose allowlist entries are therefore unmatched. That run is superseded by the default-folder run above, which has 0 failures.

## Per-File Findings for the New Test Files

`Invoke-PoshQCLeakScan` prints only its summary line, so per-file counts come from the module-scope `Get-PoshQCLeakFinding` applied to each file's text. A control probe of the text `$env:SAMPLE_VALUE = 1` returned 1 finding, which shows a zero below is not vacuous.

| File | Findings |
|---|---|
| `tests/scripts/claude-hooks/hook-epic-bound-child.Tests.ps1` | 0 |
| `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.BoundChild.Tests.ps1` | 0 |
| `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-child-recovery.Tests.ps1` | 0 |
| `tests/scripts/claude-lib/child-recovery/ChildWorktreeRecovery.Tests.ps1` | 0 |
| `tests/scripts/claude-lib/child-recovery/Invoke-ChildWorktreeRecovery.Tests.ps1` | 0 |
| `tests/scripts/claude-hooks/interrupted-child-scenario.Tests.ps1` | 0 |
| `tests/scripts/claude-runtime/child-worktree-resume-recovery-skill-contract.Tests.ps1` | 0 |

## Result

PASS: both generator checks exit 0, and the leak scan reports zero findings for each of the seven new test files.
