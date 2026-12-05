# Task Check: R2 P1-T8

Timestamp: 2026-12-05T09-01
Plan: remediation-plan.2026-12-05T07-21.md
Command: sh SCRATCH/issue-1272-r2-root-format-check.sh config/push-down-privacy-patterns.json; sh SCRATCH/issue-1272-r2-ps-static.sh tests/scripts/ci/PushDownPrivacyScan.Tests.ps1; sh SCRATCH/issue-1272-r2-sel.sh r2-t8 tests/scripts/ci/PushDownPrivacyScan.Tests.ps1,tests/scripts/ci/PushDownPrivacy.RepoGate.Tests.ps1 'test/lib/push-down/push-down-privacy-guard\.test\.ts'
EXIT_CODE: 0
Output Summary:
- Changed files:
  - config/push-down-privacy-patterns.json: the PD5 `normalization` step (2) now reads that NFC is skipped for an unpaired surrogate, U+FFFE, or a code point of push-down-privacy-nfc-skip.json. It states what that file lists: the code points unassigned in Unicode 17.0, and the code points newer than the named baseline B = 14.0 that have a canonical decomposition, a non-zero canonical combining class, or are a component of a decomposition.
  - tests/scripts/ci/PushDownPrivacyScan.Tests.ps1: `declares the PD5 normalization` also requires `push-down-privacy-nfc-skip.json`.
- Static (one clean pass):
  - Root Prettier check of the config: exit 0.
  - PoshQC format: exit 0, 0 rewritten.
  - PSScriptAnalyzer: exit 0, 0 findings.
  - Non-ASCII lines in the config: 0.
- Selection and rule: the task's named check, made up of the Pester files PushDownPrivacyScan.Tests.ps1 and PushDownPrivacy.RepoGate.Tests.ps1 and the Jest file push-down-privacy-guard.test.ts.
- Pester (attempt 1, 132 s):
  - Exit 0; merged JUnit has 134 tests, 0 failures, 0 errors.
  - Passing cases include `declares the PD5 normalization` and `does not match any of its own source texts`.
  - PushDownPrivacyScan.psm1 line coverage: 178 covered, 0 missed (100.00%).
- jest-extension (attempt 6, after five queue timeouts with exit 75): exit 0, 86 passed, including `privacy pattern constants`.
- Root jest (attempt 1): exit 0, 86 passed.
