# Bug: npm publish verify window too short, and a re-run of a successful publish cannot succeed (#723, reopened)

- Work Mode: minor-audit
- Issue: #723 (reopened 2026-11-21; reopen comment https://github.com/drmoisan/drm-copilot/issues/723#issuecomment-7086899546)

## Problem / Why

The first fix for #723 raised the "Verify the published version resolves on the registry" poll in `.github/workflows/publish-mcp-npm.yml` to 14 attempts (about 630 seconds). On the 2.0.0 release (run #137, run id 44856771393) npm accepted the upload at 2026-11-21T02:38:58Z, the verify step gave up at 02:49:33Z, and the version first resolved at 02:59:17Z, about 20 minutes after the publish. The run went red after a successful publish.

Re-runs of the same run then fail at "Publish to npm" with `npm error You cannot publish over the previously published versions: 2.0.0.`, so the run can never turn green.

## Implementation Intent

Change only `.github/workflows/publish-mcp-npm.yml` (and any test that pins its text):

1. Idempotent publish: before `npm publish`, query `npm view <pkg>@<version> version`. When it returns the version, skip the publish with a `::notice::` and continue; otherwise publish as today.
2. Non-failing propagation timeout: when the publish step succeeded (or was skipped as already published) and the version is still not resolvable when the poll ends, emit `::warning::` and exit 0. A resolvable version that differs from the tag version remains a hard failure (`::error::`, exit 1).
3. Longer poll: extend the verify poll to about 40 minutes, with `timeout-minutes` on the step set above the poll schedule.

## Acceptance Criteria

- [ ] AC1: When `npm view <pkg>@<version> version` already returns the tag version, the publish step does not run `npm publish`, emits a `::notice::` naming the version, and succeeds.
- [ ] AC2: When the version is not yet published, the publish step runs `npm publish --provenance --access public` exactly as before.
- [ ] AC3: When the verify poll ends without the version resolving, the step emits `::warning::` (not `::error::`) and exits 0.
- [ ] AC4: When the registry resolves a version that differs from the tag version, the step emits `::error::` and exits 1.
- [ ] AC5: The verify poll schedule covers at least 40 minutes, and the step `timeout-minutes` exceeds that schedule.
- [ ] AC6: Every `pwsh` step that runs an expected-failing `npm view` resets `$LASTEXITCODE` or exits explicitly, per `.claude/rules/ci-workflows.md`.
- [ ] AC7: `actionlint` passes on the changed workflow, and any existing test that pins the workflow text is updated and passes.

## Dependencies / Risks

- No local stage runs a workflow `run:` block; the `modified-workflow-needs-green-run` review rule applies to the PR head. The publish job runs only on `mcp-server-v*` tag pushes, so its tag-only steps are verified by text and by any extracted-script test, not by a live publish.
- A warning-only timeout could mask a publish that npm silently dropped; the warning text must tell the operator to confirm with `npm view` before pushing the paired extension tag.

## Verification Steps

- `actionlint` on the workflow.
- Existing Pester or Jest tests that read `publish-mcp-npm.yml`, run through the test-execution launcher in parallel.

## Evidence Checklist
- [ ] baseline
- [ ] targeted verification
- [ ] end-state