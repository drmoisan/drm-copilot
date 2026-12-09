# Exclusion and Frozen-Identifier Invariants [P2-T3]

Timestamp: 2026-12-06T21-04
Command: sh SCRATCH/issue-1257-invariants.sh (for each path group: git diff --name-status <merge base> HEAD -- <paths> and git status --porcelain -- <paths>; merge base = git merge-base origin/epic/drm-harness-rename-integration HEAD = 06332e613e1d90897fd2a067253747cfbc2a1348); sh SCRATCH/issue-1257-x1-check.sh Count 747e5d12ea50b322b275077dd913ebf64d628241 2b5f0cf4fe8dec1e9dad3087e3ac6b8759fb799c (git grep -o -F -I occurrence totals per protected-span value at the pre-apply and apply commits)
EXIT_CODE: 0
Output Summary: Every exclusion diff listing and every porcelain listing is empty (OUTCOME PASS). Every X-1 span value, including the `drmoisan/drm-copilot` slug, has an equal occurrence count over all text files at the pre-apply and apply commits; the five path-qualified spans (X-5, X-12) have equal counts within their qualified paths. The apply commit message holds no `gh` write verb, and the tool's only `gh` call is the read-only `gh issue view <N> --json state` (Invoke-GhExe in Invoke-ProductRename.ps1); no issue body was edited.

## Exclusion diffs (merge base to HEAD)

| Path group | `git diff --name-status` rows | `git status --porcelain` rows |
| --- | --- | --- |
| finished-work records (.dev/completed/, .dev/archive/, .dev/potential/promoted/) | 0 | 0 |
| epic home (.dev/epics/drm-harness-rename/) | 0 | 0 |
| drm-harness potentials (.dev/potential/2026-11-29-drm-harness-*; none present) | 0 | 0 |
| epic children folders 1250-1256 | 0 | 0 |
| evidence trees (.dev/active/*/evidence/), excluding this child's own | 0 | 0 |
| runbook (docs/drm-harness-rename-runbook.md) | 0 | 0 |
| X-4 legacy-identity exclusions (extensions/*/src/legacy-identity/**, extensions/*/test/legacy-identity/**, legacy-name-mapping.ts and its test) | 0 | 0 |
| the 122 excluded .dev/active folders of the dry run, excluding this child's own | 0 | 0 |
| this child's folder in the apply commit (747e5d12e..2b5f0cf4f) | 0 | - |
| this child's folder from the merge base, other than its plan and evidence | 0 | - |

This child's own folder changes only through its plan check-offs and its own new evidence files (written by this executor, not by the tool); the tool excluded it as `epic-child`.

## X-1 counts (pre-apply 747e5d12e, apply 2b5f0cf4f)

| Span value | Scope | Pre-apply | Apply | Result |
| --- | --- | --- | --- | --- |
| `urn:drm-copilot:` | all text files | 2303 | 2303 | equal |
| `https://drm-copilot.dev/schemas/` | all text files | 46 | 46 | equal |
| `drm-copilot.dev/schemas/` | all text files | 63 | 63 | equal |
| `semantic-tool:drm-copilot.` | all text files | 33 | 33 | equal |
| `drm-copilot/discovery` | all text files | 102 | 102 | equal |
| `drm-copilot&#92;discovery` | all text files | 4 | 4 | equal |
| `'drm-copilot', 'discovery'` | all text files | 21 | 21 | equal |
| `"drm-copilot", "discovery"` | all text files | 6 | 6 | equal |
| `drm-copilot/test-execution` | all text files | 52 | 52 | equal |
| `drm-copilot&#92;test-execution` | all text files | 4 | 4 | equal |
| `'drm-copilot', 'test-execution'` | all text files | 18 | 18 | equal |
| `"drm-copilot", "test-execution"` | all text files | 5 | 5 | equal |
| `drm-copilot.generation` | all text files | 42 | 42 | equal |
| `drm-copilot.migration-v1` | all text files | 38 | 38 | equal |
| `drmoisan/drm-copilot` | all text files | 3160 | 3160 | equal |
| `drm-copilot CI Required Gate` (X-5 a) | qualified paths only | 3 | 3 | equal |
| `drmCopilotExtension.` (X-5 b) | qualified paths only | 2 | 2 | equal |
| `drm_copilot_discovery-2.0.0-py3-none-any.whl` (X-12) | qualified paths only | 7 | 7 | equal |
| `drm-copilot.vsix` (X-12) | qualified paths only | 2 | 2 | equal |
| `danmoisan-drm-copilot-mcp-1.1.22.tgz` (X-12) | qualified paths only | 2 | 2 | equal |

(`&#92;` stands for a backslash.) A path-qualified span protects its value only in its listed paths, so the tool rewrites the same literal elsewhere by design; over all text files `drmCopilotExtension.` went from 1028 to 953 and the wheel name from 239 to 237, all outside the qualified paths.
