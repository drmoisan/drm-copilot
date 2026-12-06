# Final QC Summary (#1254)

Timestamp: 2026-12-06T14-34
Command: summary of the final gates: final-static-powershell (format, Invoke-ScriptAnalyzer, actionlint x3), final-pester (one full Invoke-PoshQCParallelTest through the launcher), final-pytest-guard (test_workflow_npm_token_guard.py through the launcher), self-review
EXIT_CODE: 0
Output Summary:
- Static (PowerShell): format 0 rewrites, analyzer 0 findings on 15 changed files, actionlint exit 0 on publish-extension.yml, publish-mcp-npm.yml, and verify-published-releases.yml; product rename guard exit 0.
- Pester: 33951 tests, 0 failed, 18 skipped (baseline 33934 tests, 4 failed); repo-wide line coverage 97.04% against a baseline of 97.04%; Invoke-ReleaseReconciliation.ps1 90.7% against 89.66%.
- pytest guard: 70 passed, 0 failed.
- Self-review: 0 FAIL rows.
- Pending-integration deselections: none. No test failed because of a pre-rename token in a file owned by another surface; pending-integration evidence file is not written because the list is empty.
- Open item: AC15 (workflow behavior of the modified publish and verify workflows on the integration PR) is pending integration CI and stays unchecked.
- Note on stamps: the final-pester, final-pytest-guard, and self-review artifacts carry stamps up to two minutes ahead of the clock reading taken at this summary; the commands ran immediately before each was written.
