# Executor decisions (autonomous mode)

Timestamp: 2026-12-04T13-23
Plan: .dev/active/0723-release-npm-gate-in-ci/plan.2026-12-04T07-03.md

## ED1 - Write-PinnedMcpLine writes with Write-Information (P1-T1)

- Plan text: Write-PinnedMcpLine "writes through `Write-Host`, the information stream that reaches runner stdout, outside the function return value".
- Observation: scripts/powershell/PoshQC/settings/pssa.settings.psd1 enables PSAvoidUsingWriteHost, so a Write-Host call fails the lint stage unless it carries a suppression attribute.
- Decision (recommended option): use `Write-Information -MessageData $Message -InformationAction Continue`. It writes to the same information stream (stream 6), reaches the runner log, is captured by `6>&1` as exactly one record, and stays outside the return value. It is the convention of the existing workflow scripts scripts/ci/Invoke-NpmAuditGate.ps1 and scripts/ci/Invoke-CiRequiredGate.ps1, and it needs no analyzer suppression. The assertions of the plan (one record under `6>&1` equal to the written text) are unchanged.

## ED2 - Run URL output of Invoke-ReleaseTagPush.ps1 (P3-T2)

- Plan text: "print each run URL".
- Decision (recommended option): the URL is written with `Write-Information -InformationAction Continue`, so it reaches the operator's console while the function still returns only its integer exit code. The Resume tests mock Write-Information to observe the URL line.
