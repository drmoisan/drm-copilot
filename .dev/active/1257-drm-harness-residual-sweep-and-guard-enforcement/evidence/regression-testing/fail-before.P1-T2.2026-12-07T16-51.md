# Fail-Before Run [P1-T2]

Timestamp: 2026-12-07T16-51
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/product-rename/ProductRename.Mapping.Tests.ps1
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary: Run with the new case added and ProductRename.Mapping.psm1 unchanged. Passed 133, failed 1. The only failure is `counts case-variant from keys drmCopilotExtension and drmcopilotextension separately`: `$result.Counts['drmCopilotExtension']` is 2, expected 1, because the case-insensitive dictionary collapses the two keys.
