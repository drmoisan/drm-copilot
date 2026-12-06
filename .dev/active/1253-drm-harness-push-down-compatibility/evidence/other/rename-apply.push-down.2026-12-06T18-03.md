Timestamp: 2026-12-06T18-03
Command: pwsh -NoProfile -File scripts/product-rename/Invoke-ProductRename.ps1 -Surface push-down -Apply (through sh SCRATCH/issue-1253-apply.sh)
EXIT_CODE: 0
Head before apply: df625f9e8
Output Summary: apply; 47 files rewritten (251 occurrences) and 1 git mv; git status --porcelain lists 47 entries, every one a push-down surface (PD1) path; no file was edited by hand.

## Post-Apply Checks

- git hash-object after apply (for the P4-T1 comparison):
  - scripts/dev_tools/push_down_claude_gitignore_merge.py = 10a3a1b929ffb163fbd01703cfc14b9935236a00
  - tests/scripts/dev_tools/test_push_down_claude_gitignore_merge.py = 1c39c2f67d679fa0f8b35d571c481c5a66c72e98
  - tests/scripts/dev_tools/test_push_down_claude_gitignore_parity.py = a5916643d309a970bf7a739bc0ca032ea996a0de
  - tests/scripts/dev_tools/test_push_down_claude_gitignore_delivery.py = 5f2d70497ffb53b2841d42bc8b35762f37097dba
- RulesetName defaults: the script param block and the Invoke-SetCiRequiredChecks param block of scripts/ci/Set-CiRequiredChecks.ps1 and of extensions/drm-harness/resources/ci-workflows/Set-CiRequiredChecks.ps1 carry drm-harness CI Required Gate; the bundle copy is byte-identical (cmp).
- The same-name fixtures of "reports an existing ruleset of the same name and issues no write", "issues no PUT, PATCH or DELETE in any case", and "finds a same-name ruleset on the second page and issues no write" carry drm-harness CI Required Gate.
- Remaining occurrences of the legacy ruleset name in the three PD5a files: 0, 0, 0 (grep -c).

## Changed Paths (git status --porcelain)

- .github/workflows/harness-dotnet.yml
- .github/workflows/harness-powershell.yml
- .github/workflows/harness-python.yml
- .github/workflows/harness-typescript.yml
- extensions/drm-harness/resources/ci-workflows/Set-CiRequiredChecks.ps1
- extensions/drm-harness/resources/ci-workflows/caller/drm-harness-ci.template.yml
- extensions/drm-harness/resources/ci-workflows/caller/jobs/dotnet.yml
- extensions/drm-harness/resources/ci-workflows/caller/jobs/powershell.yml
- extensions/drm-harness/resources/ci-workflows/caller/jobs/python.yml
- extensions/drm-harness/resources/ci-workflows/caller/jobs/typescript.yml
- extensions/drm-harness/resources/ci-workflows/ci-required-checks.json
- extensions/drm-harness/src/lib/push-down-integration/integration-validate-artifacts.ts
- extensions/drm-harness/src/lib/push-down/claude-blast-radius-derive-core.ts
- extensions/drm-harness/src/lib/push-down/claude-blast-radius-derive.ts
- extensions/drm-harness/src/lib/push-down/claude-gitignore-merge.ts
- extensions/drm-harness/src/lib/push-down/push-down-ci-workflows.ts
- extensions/drm-harness/src/lib/push-down/reference-rewrites.ts
- extensions/drm-harness/src/push-down-command-support.ts
- extensions/drm-harness/test/extension.push-down-claude-customizations.test.ts
- extensions/drm-harness/test/lib/push-down-integration/integration-detect.test.ts
- extensions/drm-harness/test/lib/push-down-integration/integration-end-to-end.test.ts
- extensions/drm-harness/test/lib/push-down-integration/integration-items.test.ts
- extensions/drm-harness/test/lib/push-down-integration/integration-test-helpers.ts
- extensions/drm-harness/test/lib/push-down-integration/integration-validate-artifacts.test.ts
- extensions/drm-harness/test/lib/push-down-integration/integration-validate.test.ts
- extensions/drm-harness/test/lib/push-down/claude-config-carriage.test.ts
- extensions/drm-harness/test/lib/push-down/copilot-customizations.test.ts
- extensions/drm-harness/test/lib/push-down/push-down-ci-contract.test-helpers.ts
- extensions/drm-harness/test/lib/push-down/push-down-ci-contract.test.ts
- extensions/drm-harness/test/lib/push-down/push-down-ci-layer.test.ts
- extensions/drm-harness/test/lib/push-down/push-down-ci-workflows.test.ts
- extensions/drm-harness/test/lib/push-down/push-down-harness.ci-workflows.test.ts
- extensions/drm-harness/test/lib/push-down/push-down-integration-needed.test.ts
- extensions/drm-harness/test/lib/push-down/reference-rewrites.test.ts
- extensions/drm-harness/test/mcp-server.push-down-integration-tools.test.ts
- extensions/drm-harness/test/mcp-tool-inputs.push-down-ci-workflows.test.ts
- extensions/drm-harness/test/packaging/push-down-integration-exposure.test.ts
- extensions/drm-harness/test/push-down-command-support.test.ts
- extensions/drm-harness/test/repo-automation-command-registration-admin.push-down.test.ts
- extensions/drm-harness/test/repo-automation-service-push-down-integration-tools.test.ts
- scripts/ci/Set-CiRequiredChecks.ps1
- scripts/dev_tools/push_down_claude_gitignore_merge.py
- tests/fixtures/push_down/gitignore-merge-parity.json
- tests/scripts/ci/Set-CiRequiredChecks.Tests.ps1
- tests/scripts/dev_tools/test_push_down_claude_gitignore_delivery.py
- tests/scripts/dev_tools/test_push_down_claude_gitignore_merge.py
- tests/scripts/dev_tools/test_push_down_claude_gitignore_parity.py

## Tool Report (verbatim)

# Product Rename Report

- Mode: apply
- Surface: push-down
- Scope: full-mapping
- Mapping version: 1

## Summary

| Metric | Value |
| --- | --- |
| Files changed | 47 |
| Occurrences | 251 |
| Path renames | 1 |
| .dev/active folders included | 3 |
| .dev/active folders excluded | 122 |
| Skipped files | 0 |

## Files

| Path | Surface | Occurrences | Detail |
| --- | --- | --- | --- |
| .github/workflows/harness-dotnet.yml | push-down | 1 | `drm-copilot` x1 |
| .github/workflows/harness-powershell.yml | push-down | 4 | `drm-copilot` x4 |
| .github/workflows/harness-python.yml | push-down | 1 | `drm-copilot` x1 |
| .github/workflows/harness-typescript.yml | push-down | 1 | `drm-copilot` x1 |
| extensions/drm-harness/resources/ci-workflows/Set-CiRequiredChecks.ps1 | push-down | 5 | `drm-copilot` x5 |
| extensions/drm-harness/resources/ci-workflows/caller/drm-copilot-ci.template.yml | push-down | 4 | `DRM_COPILOT` x2; `drm-copilot` x2 |
| extensions/drm-harness/resources/ci-workflows/caller/jobs/dotnet.yml | push-down | 2 | `DRM_COPILOT` x2 |
| extensions/drm-harness/resources/ci-workflows/caller/jobs/powershell.yml | push-down | 2 | `DRM_COPILOT` x2 |
| extensions/drm-harness/resources/ci-workflows/caller/jobs/python.yml | push-down | 2 | `DRM_COPILOT` x2 |
| extensions/drm-harness/resources/ci-workflows/caller/jobs/typescript.yml | push-down | 2 | `DRM_COPILOT` x2 |
| extensions/drm-harness/resources/ci-workflows/ci-required-checks.json | push-down | 1 | `drm-copilot` x1 |
| extensions/drm-harness/src/lib/push-down-integration/integration-validate-artifacts.ts | push-down | 2 | `drm-copilot` x2 |
| extensions/drm-harness/src/lib/push-down/claude-blast-radius-derive-core.ts | push-down | 1 | `drm-copilot` x1 |
| extensions/drm-harness/src/lib/push-down/claude-blast-radius-derive.ts | push-down | 1 | `drm-copilot` x1 |
| extensions/drm-harness/src/lib/push-down/claude-gitignore-merge.ts | push-down | 6 | `drm-copilot` x6 |
| extensions/drm-harness/src/lib/push-down/push-down-ci-workflows.ts | push-down | 12 | `DRM_COPILOT` x4; `drm-copilot` x8 |
| extensions/drm-harness/src/lib/push-down/reference-rewrites.ts | push-down | 12 | `drmCopilotExtension` x6; `drm-copilot` x6 |
| extensions/drm-harness/src/push-down-command-support.ts | push-down | 1 | `drm-copilot` x1 |
| extensions/drm-harness/test/extension.push-down-claude-customizations.test.ts | push-down | 9 | `drmCopilotExtension` x8; `drm-copilot` x1 |
| extensions/drm-harness/test/lib/push-down-integration/integration-detect.test.ts | push-down | 7 | `drm-copilot` x7 |
| extensions/drm-harness/test/lib/push-down-integration/integration-end-to-end.test.ts | push-down | 3 | `drm-copilot` x3 |
| extensions/drm-harness/test/lib/push-down-integration/integration-items.test.ts | push-down | 3 | `drm-copilot` x3 |
| extensions/drm-harness/test/lib/push-down-integration/integration-test-helpers.ts | push-down | 1 | `drm-copilot` x1 |
| extensions/drm-harness/test/lib/push-down-integration/integration-validate-artifacts.test.ts | push-down | 6 | `drm-copilot` x6 |
| extensions/drm-harness/test/lib/push-down-integration/integration-validate.test.ts | push-down | 2 | `drm-copilot` x2 |
| extensions/drm-harness/test/lib/push-down/claude-config-carriage.test.ts | push-down | 2 | `drm-copilot` x2 |
| extensions/drm-harness/test/lib/push-down/copilot-customizations.test.ts | push-down | 1 | `drmCopilotExtension` x1 |
| extensions/drm-harness/test/lib/push-down/push-down-ci-contract.test-helpers.ts | push-down | 6 | `drm-copilot` x6 |
| extensions/drm-harness/test/lib/push-down/push-down-ci-contract.test.ts | push-down | 4 | `drm-copilot` x4 |
| extensions/drm-harness/test/lib/push-down/push-down-ci-layer.test.ts | push-down | 19 | `DRM_COPILOT` x3; `drm-copilot` x16 |
| extensions/drm-harness/test/lib/push-down/push-down-ci-workflows.test.ts | push-down | 8 | `drm-copilot` x8 |
| extensions/drm-harness/test/lib/push-down/push-down-harness.ci-workflows.test.ts | push-down | 16 | `drm-copilot` x16 |
| extensions/drm-harness/test/lib/push-down/push-down-integration-needed.test.ts | push-down | 2 | `drm-copilot` x2 |
| extensions/drm-harness/test/lib/push-down/reference-rewrites.test.ts | push-down | 8 | `drmCopilotExtension` x7; `drm-copilot` x1 |
| extensions/drm-harness/test/mcp-server.push-down-integration-tools.test.ts | push-down | 1 | `drm-copilot` x1 |
| extensions/drm-harness/test/mcp-tool-inputs.push-down-ci-workflows.test.ts | push-down | 7 | `DRM_COPILOT` x4; `drm-copilot` x3 |
| extensions/drm-harness/test/packaging/push-down-integration-exposure.test.ts | push-down | 4 | `drm-copilot` x4 |
| extensions/drm-harness/test/push-down-command-support.test.ts | push-down | 1 | `drm-copilot` x1 |
| extensions/drm-harness/test/repo-automation-command-registration-admin.push-down.test.ts | push-down | 10 | `drmCopilotExtension` x6; `drm-copilot` x4 |
| extensions/drm-harness/test/repo-automation-service-push-down-integration-tools.test.ts | push-down | 1 | `drm-copilot` x1 |
| scripts/ci/Set-CiRequiredChecks.ps1 | push-down | 5 | `drm-copilot` x5 |
| scripts/dev_tools/push_down_claude_gitignore_merge.py | push-down | 4 | `drm-copilot` x4 |
| tests/fixtures/push_down/gitignore-merge-parity.json | push-down | 31 | `drm-copilot` x31 |
| tests/scripts/ci/Set-CiRequiredChecks.Tests.ps1 | push-down | 4 | `drm-copilot` x4 |
| tests/scripts/dev_tools/test_push_down_claude_gitignore_delivery.py | push-down | 2 | `drm-copilot` x2 |
| tests/scripts/dev_tools/test_push_down_claude_gitignore_merge.py | push-down | 22 | `drm-copilot` x22 |
| tests/scripts/dev_tools/test_push_down_claude_gitignore_parity.py | push-down | 2 | `drm-copilot` x2 |

## Path Renames

| Old | New | Unit | Status |
| --- | --- | --- | --- |
| extensions/drm-harness/resources/ci-workflows/caller/drm-copilot-ci.template.yml | extensions/drm-harness/resources/ci-workflows/caller/drm-harness-ci.template.yml | file | applied |

## .dev/active Folders

| Folder | Issue | State | Decision | Reason |
| --- | --- | --- | --- | --- |
| 0004-epic-1019-main-sync | - | UNRESOLVED | exclude | unresolved |
| 0527-poshqc-coverage-denominator-not-reproducible | #527 | CLOSED | exclude | closed |
| 0723-release-npm-gate-in-ci | - | UNRESOLVED | exclude | unresolved |
| 0724-marketplace-trusted-publishing | #724 | CLOSED | exclude | closed |
| 0973-ci-docs-only-pr-runs-full-ci | #973 | CLOSED | exclude | closed |
| 0977-current-codex-model-routing | #977 | OPEN | include | open |
| 0980-legacy-discovery-and-parity | #980 | CLOSED | exclude | closed |
| 0984-completion-helpers-missing-from-core-pack-manifest | #984 | CLOSED | exclude | closed |
| 0989-pr-author-issue-link-target-derivation-and-view-allowlist | #989 | CLOSED | exclude | closed |
| 0990-tiered-file-size-policy-500-700-800 | #990 | CLOSED | exclude | closed |
| 0992-completion-gate-rejects-adopted-feature-folder | #992 | CLOSED | exclude | closed |
| 0995-parallel-run-leaves-uncommitted-records-and-worktrees | #995 | CLOSED | exclude | closed |
| 0996-npm-audit-gate-release-1-1-23 | #996 | CLOSED | exclude | closed |
| 0997-standalone-orchestration-merge-on-green | #997 | CLOSED | exclude | closed |
| 1001-merge-gate-epic-mode-string-false-treated-as-true | #1001 | CLOSED | exclude | closed |
| 1002-parallel-planner-leaves-scratch-worktrees | #1002 | CLOSED | exclude | closed |
| 1003-new-claude-worktree-session-commands-concatenated-in-container | #1003 | CLOSED | exclude | closed |
| 1006-parallel-scheduling-false-hard-edges-from-shared-surface-and-sheet1 | #1006 | CLOSED | exclude | closed |
| 1009-batch-budget-hooks-use-coordinator-root-not-target-worktree | #1009 | CLOSED | exclude | closed |
| 1010-preimplementation-gate-denies-item-worktree-with-valid-checkpoint | #1010 | CLOSED | exclude | closed |
| 1011-pr-author-impossible-from-session-not-rooted-in-item-worktree | #1011 | CLOSED | exclude | closed |
| 1012-completion-stop-hook-traps-session-after-rejected-parallel-mutation | #1012 | CLOSED | exclude | closed |
| 1013-parallel-scheduling-balance-speed-against-integration-cost | #1013 | CLOSED | exclude | closed |
| 1016-move-development-docs-to-dev-root-and-reserve-docs-for-production | #1016 | CLOSED | exclude | closed |
| 1020-docs-profile-and-artifact-schemas | #1020 | CLOSED | exclude | closed |
| 1021-docs-page-quality-checker | #1021 | CLOSED | exclude | closed |
| 1022-docs-surface-analyzers-python-config | #1022 | CLOSED | exclude | closed |
| 1023-docs-coverage-ledger-and-receipt | #1023 | CLOSED | exclude | closed |
| 1024-docs-reference-generator | #1024 | CLOSED | exclude | closed |
| 1025-harness-survey-gold-standard-contracts-parity-matrix | #1025 | CLOSED | exclude | closed |
| 1026-cleanup-worktrees-workflow-blocked-by-checkpoint-gates | #1026 | CLOSED | exclude | closed |
| 1027-cleanup-preserve-copies-older-snapshot-over-newer-main | #1027 | CLOSED | exclude | closed |
| 1028-shared-source-generators-skills-rules-mcp-agents | #1028 | CLOSED | exclude | closed |
| 1029-push-down-consolidation-and-ecosystem-packs | #1029 | CLOSED | exclude | closed |
| 1030-hook-parity-across-claude-codex-copilot | #1030 | CLOSED | exclude | closed |
| 1031-docs-surface-analyzer-python-native | #1031 | CLOSED | exclude | closed |
| 1032-retire-github-skills-and-thin-copilot-layer | #1032 | CLOSED | exclude | closed |
| 1033-docs-surface-analyzers-typescript-dotnet | #1033 | CLOSED | exclude | closed |
| 1034-docs-enforcement-and-ci | #1034 | CLOSED | exclude | closed |
| 1035-dev-docs-root-resolver-and-feature-folder-name-parser | #1035 | CLOSED | exclude | closed |
| 1036-docs-mcp-tools | #1036 | CLOSED | exclude | closed |
| 1037-docs-authoring-workflow | #1037 | CLOSED | exclude | closed |
| 1038-documentation-estate-template-and-onboarding | #1038 | CLOSED | exclude | closed |
| 1047-parallel-add-and-plan-resume-prepared-items-without-replanning | #1047 | CLOSED | exclude | closed |
| 1048-pytest-xdist-parallel-test-cycle | - | UNRESOLVED | exclude | unresolved |
| 1049-pushed-down-vendored-code-coverage-carve-out | #1049 | CLOSED | exclude | closed |
| 1050-push-down-ci-workflows-per-ecosystem-pack | #1050 | CLOSED | exclude | closed |
| 1051-push-down-integration-mcp-tools-and-skill | #1051 | CLOSED | exclude | closed |
| 1066-run-actionlint-test-path-env-leak | #1066 | CLOSED | exclude | closed |
| 1067-pester-fixtures-platform-independent | #1067 | CLOSED | exclude | closed |
| 1069-refresh-host-tooling | #1069 | OPEN | include | open |
| 1074-ci-single-required-gate-docs-only-skip | #1074 | CLOSED | exclude | closed |
| 1080-epic-progress-report-script | #1080 | CLOSED | exclude | closed |
| 1082-devcontainer-current-baseline | #1082 | OPEN | include | open |
| 1093-epic-progress-report-skill | #1093 | CLOSED | exclude | closed |
| 1094-parallel-only-test-gates-and-leak-scan | #1094 | CLOSED | exclude | closed |
| 1096-pester-static-leak-scan | #1096 | CLOSED | exclude | closed |
| 1097-reduce-feature-cycle-time-with-revertible-ledger | #1097 | CLOSED | exclude | closed |
| 1105-hooks-read-main-checkout-not-item-worktree | #1105 | CLOSED | exclude | closed |
| 1106-policy-file-consistency-mstest-pester6 | #1106 | CLOSED | exclude | closed |
| 1114-codex-review-coverage-hook-reads-stale-or-foreign-artifacts | #1114 | CLOSED | exclude | closed |
| 1117-epic-main-sync-plain-merge | #1117 | CLOSED | exclude | closed |
| 1118-progress-report-orchestration-step-model | #1118 | CLOSED | exclude | closed |
| 1127-worktree-agent-inherits-main-venv | #1127 | CLOSED | exclude | closed |
| 1128-runbook-commands-not-checked-against-pinned-tool-versions | #1128 | CLOSED | exclude | closed |
| 1129-epic-plan-cites-unshipped-wave-computation-script | #1129 | CLOSED | exclude | closed |
| 1130-epic-child-pr-merges-without-ci | #1130 | CLOSED | exclude | closed |
| 1136-preimpl-gate-blocks-post-fanin-integration-writes | #1136 | CLOSED | exclude | closed |
| 1138-epic-preparation-orchestrators-lack-agent-tool-at-depth | #1138 | CLOSED | exclude | closed |
| 1139-owner-directive-relay | #1139 | CLOSED | exclude | closed |
| 1141-preimpl-gate-demands-checkpoint-for-merged-feature-followup | #1141 | CLOSED | exclude | closed |
| 1145-orchestrator-stop-hook-validates-wrong-worktree-checkpoint | #1145 | CLOSED | exclude | closed |
| 1153-progress-report-critical-path-velocity | #1153 | CLOSED | exclude | closed |
| 1156-regenerate-after-integration-merge | #1156 | CLOSED | exclude | closed |
| 1157-owner-directive-pass-down | #1157 | CLOSED | exclude | closed |
| 1158-test-execution-policy-machine-lock | #1158 | CLOSED | exclude | closed |
| 1159-hook-dispatcher-process-cost | #1159 | CLOSED | exclude | closed |
| 1160-preimplementation-gate-false-positives | #1160 | CLOSED | exclude | closed |
| 1161-planner-worktree-removal-authorization | #1161 | CLOSED | exclude | closed |
| 1162-cross-epic-dependencies | #1162 | CLOSED | exclude | closed |
| 1163-hook-session-root-resolution | #1163 | CLOSED | exclude | closed |
| 1164-parallel-planner-time-based-edge-rule | #1164 | CLOSED | exclude | closed |
| 1165-cd-chained-command-recurring-deny | #1165 | CLOSED | exclude | closed |
| 1167-orchestration-test-cadence-targeted-per-task | #1167 | CLOSED | exclude | closed |
| 1169-documentation-workflow-end-to-end-runnable | #1169 | CLOSED | exclude | closed |
| 1173-documentation-workflow-tooling-defects-part-b | #1173 | CLOSED | exclude | closed |
| 1179-prettier-format-check-fails-on-docs-fixtures | #1179 | CLOSED | exclude | closed |
| 1182-parallel-close-records-pr-blocked-by-routing-receipt | #1182 | CLOSED | exclude | closed |
| 1187-owner-directive-pass-down-fails-on-non-ascii-text | #1187 | CLOSED | exclude | closed |
| 1188-preimplementation-gate-resolves-sibling-worktree-bash-to-session-root | #1188 | CLOSED | exclude | closed |
| 1190-ci-shard-powershell-and-python-coverage | #1190 | CLOSED | exclude | closed |
| 1192-test-launcher-drops-positional-jest-path | #1192 | CLOSED | exclude | closed |
| 1195-preimplementation-gate-wrapped-shell-commands-and-test-rows | #1195 | CLOSED | exclude | closed |
| 1201-release-commit-allowance-preimplementation-gate | #1201 | CLOSED | exclude | closed |
| 1204-npm-audit-gate-advisory-exception | #1204 | CLOSED | exclude | closed |
| 1218-docs-family-profile-model | #1218 | CLOSED | exclude | closed |
| 1219-docs-prose-markdown-lint | #1219 | CLOSED | exclude | closed |
| 1220-docs-review-cadence | #1220 | CLOSED | exclude | closed |
| 1221-docs-family-gate-and-ia | #1221 | CLOSED | exclude | closed |
| 1222-docs-family-page-templates | #1222 | CLOSED | exclude | closed |
| 1223-docs-epic-scale-routing | #1223 | CLOSED | exclude | closed |
| 1228-targeted-test-cadence | #1228 | CLOSED | exclude | closed |
| 1231-pr-author-release-exemption | #1231 | CLOSED | exclude | closed |
| 1233-epic-child-ci-opt-out | #1233 | CLOSED | exclude | closed |
| 1234-merge-gate-release-exemption | #1234 | CLOSED | exclude | closed |
| 1244-runtime-tiered-test-cadence | #1244 | CLOSED | exclude | closed |
| 1245-progress-report-eastern-timestamp-and-next-tasks | #1245 | CLOSED | exclude | closed |
| 1246-epic-fast-mode-direct-child-merge | #1246 | CLOSED | exclude | closed |
| 1247-bundled-ci-workflows-generated-and-exercised | #1247 | CLOSED | exclude | closed |
| 1248-additive-memory-index-conflict-resolver | #1248 | CLOSED | exclude | closed |
| 1250-drm-harness-rename-tool-and-guard | #1250 | OPEN | exclude | epic-child |
| 1251-drm-harness-python-discovery-runtime | #1251 | OPEN | exclude | epic-child |
| 1252-drm-harness-harness-sources-regeneration | #1252 | OPEN | exclude | epic-child |
| 1253-drm-harness-push-down-compatibility | #1253 | OPEN | exclude | epic-child |
| 1254-drm-harness-release-and-deprecation | #1254 | OPEN | exclude | epic-child |
| 1255-drm-harness-rename-runbook | #1255 | OPEN | exclude | epic-child |
| 1256-drm-harness-extension-and-mcp-identity | #1256 | OPEN | exclude | epic-child |
| 1257-drm-harness-residual-sweep-and-guard-enforcement | #1257 | OPEN | exclude | epic-child |
| 1262-docs-init-pyproject-blank-lines | #1262 | CLOSED | exclude | closed |
| 1270-push-down-privacy-leaks | #1270 | CLOSED | exclude | closed |
| 1272-privacy-followups | #1272 | CLOSED | exclude | closed |
| 1273-agent-memory-commit-points | #1273 | CLOSED | exclude | closed |
| 1274-epic-child-resume-after-abnormal-stop | #1274 | CLOSED | exclude | closed |
| 2026-11-06-docs-tokenizer-scaling-1019 | - | UNRESOLVED | exclude | unresolved |
| 2026-11-06-execution-env-test-worktree-filter-1019 | - | UNRESOLVED | exclude | unresolved |

## Skipped Files

None.

## Cross-Surface References

None.

## Hash-Coupled Advisories

| Path Glob | Owner Surface | Note |
| --- | --- | --- |
| examples/discovery/v2/**/scn-*.feature | residual | named by content hash |
| packages/discovery-runtime/src/*/_build_manifest.json | python | records sha256 of package files |
| tests/scripts/dev_tools/parallel_orchestrator_surface_expectations.py | harness | pins byte hashes of harness files |

## .dev Areas Outside D1a

| Area | Files With Tokens |
| --- | --- |
| .dev/engineering/ | 17 |
| .dev/epics/ | 11 |
| .dev/parallel/ | 3 |
| .dev/potential/ | 5 |
| .dev/research/ | 22 |
