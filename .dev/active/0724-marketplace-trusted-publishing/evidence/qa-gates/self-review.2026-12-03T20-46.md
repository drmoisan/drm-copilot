# Self-review (issue 724, second remediation: Node 22 and vsce pin)

Timestamp: 2026-12-03T20-46
Plan: plan.2026-12-03T15-02.md
Command: walk of the policy-audit, code-review, and feature-audit templates under .dev/templates/policy_audit/ against the branch diff from the merge base of origin/main and HEAD (git diff of the merge base against HEAD, excluding the feature folder)
EXIT_CODE: 0
Output Summary: no FAIL row. Change set outside the feature folder: .github/workflows/publish-extension.yml (3 lines, job publish only) and tests/scripts/workflows/PublishExtensionWorkflow.Tests.ps1 (3 new cases, 1 updated case, header comment). Feature-folder documents: spec.md (AC-8 to AC-10, Revision 0.3), plan, preflight fix record, evidence.

## Policy audit
| Item | Result | Evidence |
|---|---|---|
| Unit test principles (independence, isolation, determinism) | PASS | The suite reads the workflow as text only; cases share read-only script-scope text set in BeforeAll |
| Scenario completeness | PASS | Node floor, pin lower bound, package and publish pin equality, each with a failing-parse guard; fail-before confirmed on four cases (fail-before artifact) |
| Coverage baseline and no regression | PASS | coverage-comparison: 96.95 percent baseline and final, 0 failures in both |
| New-code coverage and per-file thresholds | N/A | No production source file changed; the test file is outside the coverage population |
| External dependencies and temporary files | PASS | No temporary file, process, or network in the test |
| Test file location | PASS | tests/scripts/workflows/ mirrors the .github/workflows/ source |
| File size | PASS | Test file 149 logical lines, under the 500-line guidance |
| Tonality | PASS | Comments and evidence prose are factual and neutral |
| Toolchain loop | PASS | final-qc-static-powershell (0 format changes, 0 findings) and final-qc-pester (exit 0) in one pass, no restart |
| Evidence locations and append-only | PASS | New files only under evidence kinds; UTC clock-read stamps; no absolute path recorded |

## Code review
| Item | Result | Evidence |
|---|---|---|
| Change minimal and scoped | PASS | Only job publish changed; test job Node 20, triggers, paths, permissions, tag guard, working directories unchanged |
| No assertion weakened | PASS | The one updated case still asserts the publish --oidc command under the Publish to Marketplace step and now also requires a pinned spec; no other existing case changed |
| No PAT reference | PASS | Search of the workflow for --pat and VSCE_PAT returns nothing |
| Mirror, generator, bundle parity | N/A | publish-extension.yml has no mirror or generator |
| Secrets and security | PASS | No secret added; permissions unchanged (contents read, id-token write) |
| No new Python | PASS | PowerShell, YAML, and Markdown only |
| Pinned range correct | PASS | Both invocations use @vscode/vsce@^4.1.1, lower bound 4.1.1 where --oidc first exists |

## Feature audit
| AC | Result | Evidence |
|---|---|---|
| AC-1 to AC-7 | PASS | Unchanged lines; all ten cases pass and the full gate has no new failure |
| AC-8 job publish Node 22 or later | PASS | Case "publish job setup-node uses Node 22 or later" failed before, passes after (task-check.P1-T3) |
| AC-9 vsce pinned the same in package and publish | PASS | Cases "publish step pins vsce to a range with lower bound at least 4.1.1" and "package step uses the same vsce pin as the publish step" failed before, pass after |
| AC-10 PR run green, npm ci and vsce package under Node 22 | N/A | CI-dependent; unchecked until S9 by the orchestrator |

## Pre-mortem
- Review checklists: PASS
- Coverage: PASS (no production code changed; no drop)
- Mirror parity: PASS (not applicable with reason)
- File size: PASS
- Test isolation: PASS (launcher runs only; one full parallel gate at Phase 0 and one at the end)
- CI-only behavior: PASS locally; PR run of publish-extension.yml is the confirmation at S9 (AC-10)
- Evidence: PASS
