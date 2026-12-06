Timestamp: 2026-12-06T18-57
Command: git hash-object <4 Python files> extensions/drm-harness/src/lib/push-down-integration/workflow-yaml-reader.ts; sh SCRATCH/issue-1253-linecount.sh (awk NR per file touched since the merge base 4a3e5c9bc of origin/epic/drm-harness-rename-integration and HEAD, plus the staged marker; evidence excluded)
EXIT_CODE: 0
Head: 45c2d75e0
Output Summary: the four Python hashes equal the P1-T1 apply artifact values; workflow-yaml-reader.ts equals the P0-T1 value; 70 touched files, largest 573 logical lines (integration-detect.ts), every file at or below 800.

## Hashes

| File | git hash-object | Reference | Equal |
| --- | --- | --- | --- |
| scripts/dev_tools/push_down_claude_gitignore_merge.py | 10a3a1b929ffb163fbd01703cfc14b9935236a00 | P1-T1 apply | yes |
| tests/scripts/dev_tools/test_push_down_claude_gitignore_merge.py | 1c39c2f67d679fa0f8b35d571c481c5a66c72e98 | P1-T1 apply | yes |
| tests/scripts/dev_tools/test_push_down_claude_gitignore_parity.py | a5916643d309a970bf7a739bc0ca032ea996a0de | P1-T1 apply | yes |
| tests/scripts/dev_tools/test_push_down_claude_gitignore_delivery.py | 5f2d70497ffb53b2841d42bc8b35762f37097dba | P1-T1 apply | yes |
| extensions/drm-harness/src/lib/push-down-integration/workflow-yaml-reader.ts | 0b19f2030349d010916b112b58735f7f02d92bee | P0-T1 | yes |

## Logical Line Counts (every touched file)

| Lines | File |
| --- | --- |
| 573 | extensions/drm-harness/src/lib/push-down-integration/integration-detect.ts |
| 553 | extensions/drm-harness/test/lib/push-down/push-down-apply.test.ts |
| 511 | extensions/drm-harness/test/lib/push-down-integration/integration-detect.test.ts |
| 500 | extensions/drm-harness/test/lib/push-down/push-down-ci-contract.test-helpers.ts |
| 494 | extensions/drm-harness/test/lib/push-down/claude-config-carriage.test.ts |
| 425 | extensions/drm-harness/test/lib/push-down/push-down-integration-needed.test.ts |
| 406 | extensions/drm-harness/src/lib/push-down/push-down-ci-workflows.ts |
| 395 | extensions/drm-harness/test/lib/push-down/push-down-harness.ci-workflows.test.ts |
| 392 | extensions/drm-harness/src/lib/push-down/claude-blast-radius-derive-core.ts |
| 375 | extensions/drm-harness/test/lib/push-down/push-down-ci-workflows.test.ts |
| 369 | extensions/drm-harness/test/lib/push-down-integration/integration-legacy-names.test.ts |
| 363 | extensions/drm-harness/test/lib/push-down-integration/integration-items.test.ts |
| 343 | extensions/drm-harness/test/lib/push-down/push-down-legacy-conversion.test.ts |
| 327 | extensions/drm-harness/test/lib/push-down/push-down-ci-contract.test.ts |
| 325 | tests/scripts/dev_tools/test_push_down_claude_gitignore_delivery.py |
| 308 | tests/scripts/ci/Set-CiRequiredChecks.Tests.ps1 |
| 305 | extensions/drm-harness/src/lib/push-down/claude-blast-radius-derive.ts |
| 300 | extensions/drm-harness/test/extension.push-down-claude-customizations.test.ts |
| 289 | extensions/drm-harness/src/lib/push-down-integration/integration-validate-artifacts.ts |
| 288 | extensions/drm-harness/src/lib/push-down/push-down-integration-needed.ts |
| 282 | extensions/drm-harness/test/lib/push-down-integration/integration-validate.test.ts |
| 280 | .dev/active/1253-drm-harness-push-down-compatibility/spec.md |
| 267 | extensions/drm-harness/test/lib/push-down/copilot-customizations.test.ts |
| 262 | extensions/drm-harness/src/lib/push-down-integration/integration-legacy-names.ts |
| 257 | extensions/drm-harness/test/lib/push-down-integration/integration-validate-artifacts.test.ts |
| 256 | extensions/drm-harness/test/lib/push-down/claude-gitignore-merge.test.ts |
| 244 | extensions/drm-harness/src/lib/push-down/push-down-apply.ts |
| 236 | extensions/drm-harness/src/lib/push-down/reference-rewrites.ts |
| 231 | extensions/drm-harness/src/lib/push-down-integration/integration-items.ts |
| 229 | tests/scripts/dev_tools/test_push_down_claude_gitignore_merge.py |
| 222 | extensions/drm-harness/test/lib/push-down/reference-rewrites.test.ts |
| 220 | extensions/drm-harness/src/lib/push-down/push-down-ci-layer.ts |
| 212 | scripts/ci/Set-CiRequiredChecks.ps1 |
| 212 | extensions/drm-harness/resources/ci-workflows/Set-CiRequiredChecks.ps1 |
| 190 | extensions/drm-harness/src/lib/push-down/claude-gitignore-merge.ts |
| 187 | extensions/drm-harness/test/repo-automation-command-registration-admin.push-down.test.ts |
| 176 | scripts/dev_tools/push_down_claude_gitignore_merge.py |
| 169 | extensions/drm-harness/test/lib/push-down/legacy-name-mapping.test.ts |
| 167 | extensions/drm-harness/src/lib/push-down/legacy-name-mapping.ts |
| 157 | extensions/drm-harness/test/mcp-tool-inputs.push-down-ci-workflows.test.ts |
| 156 | extensions/drm-harness/test/lib/push-down/push-down-ci-layer.test.ts |
| 153 | .github/workflows/harness-dotnet.yml |
| 145 | extensions/drm-harness/test/lib/push-down-integration/integration-detect-legacy.test.ts |
| 144 | extensions/drm-harness/test/lib/push-down-integration/integration-test-helpers.ts |
| 143 | extensions/drm-harness/test/lib/push-down-integration/integration-end-to-end.test.ts |
| 134 | .dev/active/1253-drm-harness-push-down-compatibility/plan.2026-11-28T21-24.md |
| 124 | extensions/drm-harness/test/mcp-server.push-down-integration-tools.test.ts |
| 119 | extensions/drm-harness/test/lib/push-down/push-down-ci-legacy-paths.test.ts |
| 114 | extensions/drm-harness/test/repo-automation-service-push-down-integration-tools.test.ts |
| 114 | .github/workflows/harness-powershell.yml |
| 97 | .github/workflows/harness-python.yml |
| 88 | extensions/drm-harness/test/packaging/push-down-integration-exposure.test.ts |
| 86 | extensions/drm-harness/jest.push-down-coverage.json |
| 75 | .dev/active/1253-drm-harness-push-down-compatibility/user-story.md |
| 69 | tests/scripts/dev_tools/test_push_down_claude_gitignore_parity.py |
| 66 | extensions/drm-harness/src/push-down-command-support.ts |
| 63 | extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/push-down-integration/SKILL.md |
| 63 | extensions/drm-harness/resources/claude-customizations/.claude/skills/push-down-integration/SKILL.md |
| 63 | .claude/skills/push-down-integration/SKILL.md |
| 63 | .agents/skills/push-down-integration/SKILL.md |
| 59 | tests/fixtures/push_down/gitignore-merge-parity.json |
| 57 | .github/workflows/harness-typescript.yml |
| 54 | extensions/drm-harness/test/push-down-command-support.test.ts |
| 38 | extensions/drm-harness/resources/ci-workflows/caller/drm-harness-ci.template.yml |
| 8 | extensions/drm-harness/resources/ci-workflows/ci-required-checks.json |
| 4 | scripts/product-rename/enforced/push-down.json |
| 4 | extensions/drm-harness/resources/ci-workflows/caller/jobs/typescript.yml |
| 4 | extensions/drm-harness/resources/ci-workflows/caller/jobs/python.yml |
| 4 | extensions/drm-harness/resources/ci-workflows/caller/jobs/powershell.yml |
| 4 | extensions/drm-harness/resources/ci-workflows/caller/jobs/dotnet.yml |
