# Runbook Consistency (AC-22), light remediation cycle 1

Timestamp: 2026-12-10T18-40
Command: end-to-end reading of `.dev/active/1254-drm-harness-release-and-deprecation/release-and-deprecation.runbook.md` and `docs/drm-harness-rename-runbook.md` in the order of the `## Start here` sequence table (rows 1 to 8); `pwsh -NoProfile -File scripts/product-rename/Invoke-ProductRenameGuard.ps1`; `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/docs/OwnerRunbookStartHere.Tests.ps1 tests/scripts/product-rename/ProductRename.Surface.Tests.ps1 tests/scripts/product-rename/ProductRename.RepoGate.Tests.ps1 tests/scripts/product-rename/Invoke-ProductRenameGuard.Tests.ps1 tests/scripts/product-rename/Invoke-ProductRename.Apply.Tests.ps1`; `grep -F -c` zero-match searches of both runbooks (script under SCRATCH)
EXIT_CODE: 0
Output Summary: No instruction contradicts another instruction or the `Start here` table after the fixes listed below. No instruction refers to completed or obsolete state as pending; release steps 1 and 2 and owner step 2 carry a completed status, and step 10 carries a deferred status. Every sequence-table row names a step or stage that exists in the named file. Product rename guard: `PRODUCT_RENAME_GUARD_PASS`, exit 0. Pester selection: exit 0, 266 passed, 0 failed (OwnerRunbookStartHere.Tests.ps1: 12 passed). All twelve AC-17 and AC-19 zero-match searches returned 0.

## Fixes applied in this cycle (all outside `## Start here`)

- R1 (release `### Owner step 3`, item 6): the agent starts step 5 only after the owner has also reported step 4 done. The 2-day expiry sentence is kept.
- R2 (release `## Ordered procedure` step 4, `Fallback`): the policy is created in this step; a manual upload follows only an authorization failure of the step 6 extension publish job; later releases use the existing policy.
- R3 (release `### Owner step 2`, item 6): `--tag bootstrap` adds the `bootstrap` label; because this was the first publish, npm also set `latest` to the placeholder (see item 7).
- Further instance, same kind as R2 (release `## Ordered procedure` step 4, `Check`): the alternative "or the manual publish shows the version on the Marketplace page" described the superseded fallback order, in which a manual publish replaced the policy in step 4. The check now reads "the publisher page lists the policy."
- Further instance, contradiction with `Start here` row 8 ("in stage order") and with the rename rule that each stage's Verify completes before the next stage (rename `## Ordering Table`, Stage 5 row): the precondition was Stage 3 Verify, which allowed Stage 5 before Stage 4. It now reads "Row 8: Stage 4 Verify passed."
- Undefined term (AC-17; reviewer non-remediation note): rename `## Placeholder Legend` now defines `<pack>`, which rename Stage 2 step 1 uses.

## Reading by sequence-table row

- Row 1 (release steps 1-2): both carry a completed status; owner step 2 is marked as a record. Item 6 now agrees with item 7, the step 2 `Check`, and H5.
- Row 2 (issue #1286 merge): no runbook step; the package name `@dmoisan/drm-harness-mcp` is used throughout.
- Row 3 (release steps 3-4): step 3 and owner step 3 say release day, immediately before step 5; owner step 3 item 6 now waits for step 4. Step 4 and owner step 4 agree on the policy-first order.
- Row 4 (release steps 5-9): step 5 version `2.0.5` matches `packages/mcp-server/package.json` at `2.0.4`; step 6 needs the owner's instruction; step 9 points to rename Stages 0-1, then step 11, with step 10 deferred.
- Row 5 (rename Stages 0-1): Stage 0 preconditions cite release step 9 and step 7; Stage 1 follows Stage 0 Verify.
- Row 6 (release step 11; step 10 deferred): step 11 and owner step 11 start after rename Stage 1 Verify.
- Row 7 (rename Stage 2): the only repository-rename procedure; release step 12 and owner step 12 only point to it; the 2-day window starts at Stage 2 step 3.
- Row 8 (rename Stages 3-5): preconditions now follow stage order.

## Zero-match searches (AC-17, AC-19)

Each token was counted over both runbooks with `grep -F -c`; every count is 0: `release child`, `extension child`, `rename runbook child`, `(D3)`, `@danmoisan/drm-harness-mcp`, `No step runs during the epic`, `decision P5`, `a day earlier`, `Unverified 9.8`, `does not specify that migration`, `<new-name>`, `only file that names the old listings`.

Terms used by the rename runbook are defined in its `## Terms` list or legend (`dist-tag`, `provenance`, `Trusted Publishing policy`, `sibling worktree`, `epic run`, `<pack>`); it uses no `OD-`, `H5`, `OIDC`, `integration pull request`, or `main-session` label. The release runbook defines each of these in its `## Terms` list.

Paths named by the runbooks were confirmed present: `scripts/dev-tools/Invoke-FullRelease.ps1`, `scripts/dev-tools/Invoke-ReleaseTagPush.ps1`, `.dev/engineering/missed-npm-publish.runbook.md`, the step 1 preconditions evidence file, the three workflows, and the files named in rename Stage 2 step 6.
