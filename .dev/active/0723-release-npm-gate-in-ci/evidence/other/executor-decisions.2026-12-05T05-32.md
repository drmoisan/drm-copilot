# Executor decisions (2026-12-05T05-32)

ED5: Coverage shortfall fixed ahead of [P6-T1].
- Observation: the [P3-T2] and [P4-T1] selection runs reported scripts/dev-tools/Invoke-ReleaseTagPush.ps1 at 97.2% (104 covered, 3 missed: lines 80 and 81, the Invoke-GitExe body that the baseline also misses, and line 178, the `continue` for a non-matching line in ConvertFrom-LsRemoteTagOutput). The [P0-T2] baseline is 97.40%, so [P6-T2] would record a drop for an existing file.
- Decision: [P6-T2] states that a shortfall is fixed and the loop restarts at [P6-T1]. The fix is applied before the first [P6-T1] run instead of after a full Pester run that would certainly report it. One It, "skips blank lines and lines that are not tag references", is added to the existing parser context of tests/scripts/dev-tools/Invoke-ReleaseTagPush.Resume.Tests.ps1. No production file changes.
- Verification: the [P6-T1] static stage covers the edited test file, and [P6-T2] measures the coverage.
