# Pending-Integration Closure

Timestamp: 2026-12-06T21-17
Command: sh SCRATCH/issue-1257-pending-nodes.sh (extracts every node id from the 11 sibling pending-integration files, one row per sibling, runner, test file, and node name, deduplicated per sibling); the post-apply selection runs of the Phase 2 gate (launcher pester -TestPath, pytest, and jest-extension, after the P2-T1 apply and the P2-T2 generation checks); sh SCRATCH/issue-1257-closure.sh p2 (matches each node to the JUnit or Jest JSON case results; a node with no case at its recorded name is retried with the product-name mapping applied to its file and name, for test cases the sweeps renamed)
EXIT_CODE: 1
Output Summary: 1011 sibling nodes collected (1251: 342, 1252: 330, 1253: 302, 1254: 6, 1256: 31; 1250: none; 1255: two acceptance criteria, no test node). 1009 ran: 1005 passed and 4 failed; 2 are bats nodes on a CI-only Linux suite (pending integration CI, not run); 0 were not found. The 4 failures are two Pester cases of tests/scripts/dev-tools/ProcessReductionChain.Ledger.Tests.ps1 listed by both #1252 and #1253. Every other residual-owned node passes. 15 nodes matched only under their renamed names (test names that the sweeps rewrote). The aggregate exit is 1 because the two ledger-chain cases still fail.

## Sources read

- .dev/active/1251-drm-harness-python-discovery-runtime/evidence/other/pending-integration.2026-12-06T14-12.md, pending-integration.2026-12-06T14-44.md, pending-integration-ci.2026-12-06T09-24.md, pending-integration-ci.2026-12-06T09-28.md
- .dev/active/1252-drm-harness-harness-sources-regeneration/evidence/other/pending-integration.2026-12-06T15-12.md
- .dev/active/1253-drm-harness-push-down-compatibility/evidence/other/pending-integration.2026-12-06T19-27.md, pending-integration.2026-12-06T19-56.md
- .dev/active/1254-drm-harness-release-and-deprecation/evidence/other/pending-integration.2026-12-06T14-34.md (no node), pending-integration.2026-12-06T14-59.md
- .dev/active/1255-drm-harness-rename-runbook/evidence/other/pending-integration.2026-12-06T05-27.md (criteria only: the runbook permanent exclusion, satisfied and verified in halt-check.2026-12-06T20-49.md condition 2; `docs-validation / Documentation Validation` on the integration PR, pending integration CI)
- .dev/active/1256-drm-harness-extension-and-mcp-identity/evidence/other/pending-integration.2026-12-06T10-33.md
- 1250: a search of .dev/active/1250-drm-harness-rename-tool-and-guard/evidence/other/ for `pending*` returned no file. SearchScope: that folder. SearchPatterns: `pending*`. SearchResult: none.

File-level entries (a module-level pytest entry of #1251 and the case-count rows of #1254) count as one node each and pass only when every case of the file passes.

## Counts per sibling

| Sibling | Nodes collected | Nodes run | Passed | Failed | Pending integration CI (not run) | Not found |
| --- | --- | --- | --- | --- | --- | --- |
| #1251 | 342 | 342 | 342 | 0 | 0 | 0 |
| #1252 | 330 | 328 | 326 | 2 | 2 | 0 |
| #1253 | 302 | 302 | 300 | 2 | 0 | 0 |
| #1254 | 6 | 6 | 6 | 0 | 0 | 0 |
| #1256 | 31 | 31 | 31 | 0 | 0 | 0 |
| Total | 1011 | 1009 | 1005 | 4 | 2 | 0 |

(Run = executed locally; the two bats nodes are counted as collected and not run. The two failed cases are the same two node ids listed by both #1252 and #1253.)

By runner over all siblings: pytest 366 nodes (all passed); Pester 604 nodes (602 passed, 2 failed, both listed twice); Jest 39 nodes (all passed); bats 2 nodes (pending integration CI).

## Failures

| Node id | Pre-rename token | Path | Owning surface |
| --- | --- | --- | --- |
| tests/scripts/dev-tools/ProcessReductionChain.Ledger.Tests.ps1 :: Committed process-reduction ledger chain.PRC-LEDGER-CHAIN-HOLDS reverts every entry newest-first with no error | none: no product-name token remains; the replay fails on the pinned SHA-256 digest text of `PINNED_FROZEN_SURFACE_HASHES` that #1252 re-baselined (`RE-BASELINED by issue #1252`) without a ledger later-landing record | `.dev/engineering/process-reductions/0017-epic-fast-mode.md`, `0015-epic-child-ci-opt-out.md`, and `patches/0010-early-dependent-starts.patch`, against `tests/scripts/dev_tools/parallel_orchestrator_surface_expectations.py` | ledger files: residual; the re-baselined file: harness (#1252) |
| tests/scripts/dev-tools/ProcessReductionChain.Ledger.Tests.ps1 :: Committed process-reduction ledger chain.PRC-LEDGER-SUBCHAIN-HOLDS reverts the newer entries and later landings before each stored patch with no error | same | same | same |

Before the apply, these cases failed earlier in the chain on pre-rename skill text in the ledger 0017 revert blocks; the residual sweep fixed that text (the third case, PRC-LEDGER-NO-EXCEPTIONS, now passes), which exposed the digest mismatch. This is finding F-1257-2: the fix is a ledger record change (a `### Later Landing: #1252` block, or equivalent, in the affected entries), which is neither a tool-data change nor a residual sweep edit; the plan's Test Plan directs that a ledger replay failure is reported, not hand-fixed. It is returned to the orchestrator for the remediation loop and is also recorded by node id in evidence/other/pending-integration.2026-12-06T21-17.md.

## Pending integration CI (not run locally)

- tests/shell/test_codex_web_setup_source_safety.bats :: codex-web-setup.sh naming banner uses drm-copilot (now named `... uses drm-harness` after the sweep; the test greps `drm-harness setup:`, which `.github/codex/codex-web-setup.sh` holds)
- tests/shell/test_codex_web_setup_pypi_connectivity.bats :: codex-web-maintenance.sh naming banner uses drm-copilot (now `... uses drm-harness`; `.github/codex/codex-web-maintenance.sh` holds `drm-harness [maintenance]`)

Both run only in `shell-coverage / Shell Coverage (Bats + kcov)` on Linux CI.

## Nodes matched under renamed names (15)

#1252 pytest test_push_down_codex_and_agents_resource_contracts.py::test_codex_config_files_retain_full_drm_copilot_transport (now `..._drm_harness_transport`); #1252 and #1256 Jest test/extension.push-down-claude-customizations.test.ts cases of the `drm-copilot pushDownClaudeCustomizations command` block (now `drm-harness ...`, 6 nodes); #1256 Jest test/lib/validate/semantic-mcp-identity.test.ts parity cases for `mcp__drm_copilot__*` and `mcp__drm-copilot__*` (now `mcp__drm_harness__*` and `mcp__drm-harness__*`, 8 nodes). Each renamed case passed.
