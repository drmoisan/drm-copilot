# probe-non-ascii-note.R1

Timestamp: 2026-12-05T12-10
Plan: remediation-plan.2026-12-05T11-29.md
Command: sh SCRATCH/r1/issue-1273-r1-probe.sh after (same script as fail-before.R1-P1-T2: scratch git repository SCRATCH/r1/issue-1273-r1-repo-after with the untracked note .claude/agent-memory/ex/café.md holding the synthetic address user@example.invalid; pwsh -NoProfile -Command "<record [Console]::OutputEncoding.WebName>; [Console]::OutputEncoding = [System.Text.Encoding]::GetEncoding(437); & '<this worktree>/.claude/lib/agent-memory/Invoke-AgentMemoryCommitCheck.ps1' -WorktreeRoot 'SCRATCH/r1/issue-1273-r1-repo-after'; exit $LASTEXITCODE"; both streams decoded with code page 437)
EXIT_CODE: 3
ExpectedExitCode: 3
Output Summary:
- Entry point: changed (R2 fix, default git seam decoding UTF-8 through ProcessStartInfo.StandardOutputEncoding).
- Observed WebName before forcing: ibm437 (forced to code page 437 for the run).
- stdout: empty (0 bytes); no stdout line.
- stderr (67 bytes, one line, decoded with code page 437, line terminator removed): AGENT_MEMORY_PRIVACY_FINDING: .claude/agent-memory/ex/café.md HT5
- Neither stream contains the synthetic address.
- The unreadable and deletion cases are proven by the P1-T4 unit rows, not by this probe.
- Worktree: git status --porcelain after the probe equals the status before it; this evidence file is the only addition. The record names no host path.
