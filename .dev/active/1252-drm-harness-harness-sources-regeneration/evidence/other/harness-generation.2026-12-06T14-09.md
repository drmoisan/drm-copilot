# Harness Generation (write, then check)

Timestamp: 2026-12-06T14-03
Command: pwsh -NoProfile -File scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Surface all ; pwsh -NoProfile -File scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check (run through sh SCRATCH/issue-1252-gen.sh harness)
EXIT_CODE: 0
Output Summary: write mode exit 0, printed "harness-generation: no drift" and wrote no file (git status --porcelain count unchanged apart from evidence files: the P1-T1 sweep had already rewritten every source, generated target, and bundle copy under extensions/drm-harness/resources/ consistently, because all are harness-owned paths). -Check exit 0, printed "harness-generation: no drift". Get-HarnessBundlePath (scripts/harness-generation/HarnessGeneration.psm1) builds paths from 'extensions/drm-harness/resources', and Get-HarnessInstructionPathSet (HarnessInstructions.psm1) names 'extensions/drm-harness/resources/codex-and-agents-customizations/AGENTS.md'; no generator code was edited by hand. Task-check selection tests/scripts/harness-generation (8 files, including HarnessGeneration.Tests.ps1 and HarnessGeneration.RepoGate.Tests.ps1): 183 tests, 183 passed, 0 failed.

