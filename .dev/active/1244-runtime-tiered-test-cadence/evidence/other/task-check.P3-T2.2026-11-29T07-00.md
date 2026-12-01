# Task Check: P3-T2

Timestamp: 2026-11-29T07-00
Command: sh SCRATCH/issue-1244-retry.sh <out> pester -TestPath tests/scripts/claude-hooks/enforce-epic-merge-gate-direct.Tests.ps1 tests/scripts/codex-hooks/enforce-epic-merge-gate-direct.Tests.ps1; SCRATCH/issue-1244-psqc.ps1 .claude/hooks/enforce-epic-merge-gate-direct.ps1; npx prettier --check on both core.json files
EXIT_CODE: 0
Output Summary:
- Created .claude/hooks/enforce-epic-merge-gate-direct.ps1 (640 lines, below 700) with Get-EpicMergeGateDirectMergeDecision -CommandText -GetSessionRoot -ReadEpicCheckpointText -ReadChildCheckpointText returning Applies, Allowed, Reason: DEC-21 classification through Get-CommandLineInvocation (the session root is read only after a candidate is found); a pure porcelain parser that drops prunable entries and normalizes separators, dot segments, and trailing slashes; stages T, X, A, F, S, O, M, P, C, R, L1, L2, L3 in DEC-2 order with DEC-3, DEC-4, and DEC-5; first failure denies; a catch denies with the verification-error reason.
- Stages R to L3 call Test-EpicMergeGateReviewModeConcurrent, Get-EpicMergeGateLastReviewOutcome, Test-EpicMergeGateReviewObjectId, Get-EpicMergeGateReviewHeadState, Test-EpicMergeGateChildCiObjectId, Test-EpicMergeGateReviewFeatureFolder, Test-EpicMergeGateChildCiEvidencePath, Get-EpicMergeGateChildLocalQcReviewedHead, and Get-EpicMergeGateChildLocalQcEvidenceDetail; FM and every key read use Get-EpicMergeGateChildCiOrdinalProperty; the child predicate uses Test-EpicMergeGateChildCiOptOut. No gh call.
- PD-1: the file contains no Get-Content, ReadAllText, ReadAllLines, artifacts/, or quoted .ps1/.psm1 literal (grep found none).
- Copied byte-identically (cp) to .codex/hooks/, the claude-customizations bundle .claude/hooks/, and the codex-and-agents bundle .codex/hooks/. Listed .claude/hooks/enforce-epic-merge-gate-direct.ps1 after the .claude/hooks/enforce-epic-merge-gate-release.ps1 entry of the claude-customizations core.json and .codex/hooks/enforce-epic-merge-gate-direct.ps1 after the .codex/hooks/enforce-epic-merge-gate-release.ps1 entry of the codex-and-agents core.json (CD-6).
- Pester: Claude suite 244/244 passed; Codex suite 244/244 passed (all 236 entries in each, plus probe, bound, D33, stage-order, and four data-integrity rows).
- Static: Invoke-Formatter no change; PSScriptAnalyzer 0 findings.
- ACs checked (#1246): AC-5, AC-6, AC-7, AC-8, AC-9, AC-19. AC-4 waits for the gate dot-sources of P3-T3 and P3-T4.
