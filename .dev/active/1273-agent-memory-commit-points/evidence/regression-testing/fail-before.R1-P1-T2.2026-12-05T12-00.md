# fail-before.R1-P1-T2

Timestamp: 2026-12-05T12-00
Plan: remediation-plan.2026-12-05T11-29.md
Command: sh SCRATCH/r1/issue-1273-r1-probe.sh before (creates the scratch git repository SCRATCH/r1/issue-1273-r1-repo-before holding the untracked note .claude/agent-memory/ex/café.md, name written from its UTF-8 bytes through octal escapes, text containing the synthetic address user@example.invalid; then pwsh -NoProfile -Command "<record [Console]::OutputEncoding.WebName>; [Console]::OutputEncoding = [System.Text.Encoding]::GetEncoding(437); & '<this worktree>/.claude/lib/agent-memory/Invoke-AgentMemoryCommitCheck.ps1' -WorktreeRoot 'SCRATCH/r1/issue-1273-r1-repo-before'; exit $LASTEXITCODE"; both streams decoded with code page 437)
EXIT_CODE: 0
Output Summary:
- Entry point: unchanged (before the R2 fix).
- Observed WebName before forcing: ibm437 (forced to code page 437 for the run).
- stdout (1 line): {"mode":"tracked","paths":[".claude/agent-memory/ex/caf├⌐.md"],"scan":{"pattern_source":"baseline","result":"clean"}}
- stderr: empty (0 bytes).
- Neither stream contains the synthetic address.
- Defect reproduced: git's UTF-8 status output for café.md is decoded with code page 437 to caf├⌐.md, the file read of that name returns no text, the note is skipped, and the check exits 0 with result clean although the note holds an email address.
- Worktree: git status --porcelain after the probe equals the status before it (the probe wrote nothing into the worktree); this evidence file is the only addition.
