# Task Check P3-T4

Timestamp: 2026-12-04T04-11
Command: sh SCRATCH/issue-1270-ps-edit.sh (edit and copy to the bundle); sh SCRATCH/issue-1270-ps2.sh (PoshQC format check-only, per-file PSSA); sh SCRATCH/issue-1270-sel.sh p3t4 (launcher pester -TestPath the four potential-entry suites)
EXIT_CODE: 0
Output Summary:
- Production: scripts/dev-tools/new-potential-entry.ps1 and its byte-identical copy extensions/drm-copilot/resources/templates/new-potential-entry.ps1: optional [string] $Author script parameter; Get-AuthorName -Author returns the trimmed override or 'repository owner' and throws "Aborted: Author must ..." naming the rule for empty, multi-line, or angle-bracketed values; the GetCommand, GetGitConfig, and GetEnvironmentVariable seams and every git config and USERNAME read removed; the author is resolved before any file is written (Get-AuthorName is called before Copy-Item, New-Item, and Set-Content)
- Tests: tests/scripts/dev-tools/new-potential-entry.Tests.ps1 (Get-AuthorName git and USERNAME cases replaced by default, trimmed override, and three rejection cases; AST checks that the script has no git command and no USERNAME constant and that Get-AuthorName declares only Author; script-level cases assert the written "- Author: repository owner" default and "- Author: Example Author" for the padded override through a Set-Content parameter filter); new-potential-entry.EntryGuards.Tests.ps1 (three rejection rows: exact rule message, value not echoed, no Copy-Item, Set-Content, or New-Item call); new-potential-entry.TemplateRoot.Tests.ps1 and new-potential-entry.CopyParity.Tests.ps1 unchanged
- First pass: the two script-level written-line cases failed (the mock captured into a script-scope variable of a different scope); fixed by asserting through Should -Invoke Set-Content -ParameterFilter; loop restarted
- Clean pass: format drift 0, PSSA findings 0 (6 files); copies byte-identical (cmp)
- Selection rule: mirrored test files of the changed script and its copy
- Pester: EXIT_CODE 0; 61 tests, 0 failures
- Selection coverage (not gate evidence): scripts/dev-tools/new-potential-entry.ps1 87 covered, 6 missed, 93.55 percent line (Phase 0 baseline 91.21 percent)
