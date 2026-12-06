# mechanical-checks

Timestamp: 2026-12-05T11-08
Command: sh artifacts/issue-1273/mechanical.sh (git merge-base origin/main HEAD; git diff --numstat, --name-only, --diff-filter=A against the merge base and the working tree; git status --porcelain --untracked-files=all); pwsh -File scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check; the Codex agent variant generator with --check; SCRATCH/p6/privacy-scan.ps1 (Find-AgentMemoryPrivacyFinding with the baseline patterns, config/push-down-privacy-patterns.json, and the git user name)
EXIT_CODE: 0
Output Summary:
- Merge base 19da8dc70f3b196c5fe9d4885634d00ed98ecee8; HEAD 796325f96d92831079438d924b3f0c77bbba86ee; diffs compare the merge base with the working tree.
- AC-05: numstat 1 added, 1 removed for each of .claude/hooks/enforce-orchestration-preimplementation-gate.ps1, .codex/hooks/enforce-orchestration-preimplementation-gate.ps1, and their two bundle copies under extensions/drm-copilot/resources/claude-customizations/ and extensions/drm-copilot/resources/codex-and-agents-customizations/; PASS.
- AC-15 and AC-32: diff names for scripts/ci/PushDownPrivacyScan.psm1, config/push-down-privacy-patterns.json, extensions/drm-copilot/src/lib/push-down/push-down-privacy-guard.ts, .gitignore, and extensions/drm-copilot/src/lib/additive-index/: 0; the porcelain listing names none of them; PASS.
- AC-23: added .py files 0; untracked .py entries 0; PASS.
- AC-33: .gitattributes diff lines 0; porcelain entries naming .gitattributes 0; PASS.
- AC-40: config/agent-memory.json absent (CONFIG_PRESENT=0); PASS.
- AC-37: Invoke-HarnessGeneration.ps1 -Check exit 0 ('harness-generation: no drift'); Codex variant generator --check exit 0 (GEN_RC=0); PASS.
- Porcelain listing (13 entries): the plan file and 10 evidence files under .dev/active/1273-agent-memory-commit-points/, plus tests/scripts/claude-hooks/enforce-pr-author-skill.Cleanup.Tests.ps1. Recorded scope deviation: that test file is outside the plan's file set. It was edited during P7-T2 because the planned AC-09 docs-only rule (P2) admits .claude/agent-memory/ paths and made 10 cleanup-leg rows exempt before they reached the cleanup leg; the fixture now denies the docs-only diff check through its seam for diffs that name a memory path, and the full Pester confirmation pass is green. No other path outside the plan's file set appears.
- AC-41: added lines of the merge-base diff plus untracked files: 233 files, 11 patterns, 5 findings, all dispositioned synthetic: research.2026-12-04T12-40.md HT5 and PD4 (documented example value user@example.invalid); spec.md HT5 and PD4 (the same documented example value in the privacy rule text and AC-13 text); tests/scripts/claude-lib/agent-memory/Invoke-AgentMemoryCommitCheck.Tests.ps1 HT6 (a literal environment-variable placeholder fixture that exercises the HT6 rule; it names no host path). No personal data, destination-specific name, or absolute host path found; PASS.
- Failing rows: none.
