# Bug: npm publish verify window too short; move the npm dependency gate into the extension workflow (#723)

- Work Mode: full-bug
- Issue: #723 (reopened 2026-11-21; reopen comment https://github.com/drmoisan/drm-copilot/issues/723#issuecomment-7086899546)

## Problem / Why

1. `publish-mcp-npm.yml` "Verify the published version resolves on the registry" polls about 630 seconds. npm took about 20 minutes to list 2.0.0 (run 44856771393) and about 1 hour 50 minutes to list 2.0.3 (run 47189975260: accepted 19:56Z, listed 21:46:36Z). Both runs went red after a successful publish, and a re-run fails at "Publish to npm" with `You cannot publish over the previously published versions`.
2. `scripts/dev-tools/Invoke-ReleaseTagPush.ps1` pushes `mcp-server-v<ver>`, waits up to 20 minutes for the npm publish step and up to 10 minutes (`Invoke-ReleaseVerification.ps1` check c) for npm to list the version, and only then creates `v<ver>`. With the observed npm latency the script stops before the extension tag, and a re-run aborts with `VERSION_CONSUMED_ELSEWHERE` because the version now resolves. The operator must push the extension tag by hand.

The ordering exists for one reason: the bundled Codex configuration `extensions/drm-copilot/resources/codex-and-agents-customizations/.codex/config.toml` pins `@danmoisan/drm-copilot-mcp@<ver>` exactly, so an extension published before npm lists that version gives users a Codex MCP server that cannot start. The Claude `.mcp.json` is unpinned and is not affected.

## Owner decision (2026-12-04)

Keep the guarantee, but enforce it in CI instead of in the operator's local script: push both tags at once and let `publish-extension.yml` wait for the pinned npm version before it publishes to the Marketplace. Fold the original #723 fixes into the same change and close #723.

## Implementation Intent

1. `publish-extension.yml`: on tag runs only, add a step before "Publish to Marketplace" that reads the pinned version from the bundled Codex `config.toml` (the file packaged into the VSIX) and polls `npm view @danmoisan/drm-copilot-mcp@<ver> version` until it returns that version, for several hours (GitHub-hosted job limit is 6 hours; set step and job `timeout-minutes` consistently above the poll schedule). On timeout, fail with `::error::` naming the missing version and the recovery (re-run the failed job once npm lists it; the Marketplace publish never ran, so a re-run is safe). Fail fast with a clear error when the pin is absent or malformed. PR runs keep skipping the publish path.
2. `publish-mcp-npm.yml` (original #723 intent):
   - Idempotent publish: when `npm view <pkg>@<version> version` already returns the tag version, skip `npm publish` with `::notice::`.
   - The propagation poll no longer turns a successful publish red: on timeout emit `::warning::` and exit 0, stating that the extension workflow gates on the listing. A resolved version different from the tag version stays `::error::`, exit 1.
   - Each `pwsh` step running an expected-failing `npm view` resets `$LASTEXITCODE` or exits explicitly (`.claude/rules/ci-workflows.md`).
3. `Invoke-ReleaseTagPush.ps1`: keep the confirmation token, `git pull origin main`, version reads, and the `VERSION_CONSUMED_ELSEWHERE` pre-check. Then create and push both tags (`mcp-server-v<ver>` first, then `v<ver>`) without waiting for npm, confirm that each tag's workflow run started (run-existence check only), print the run URLs, and exit. Add a resume path: when `mcp-server-v<ver>` already exists on origin at the same commit and `v<ver>` does not, push only `v<ver>` (the pre-check must not block this case). Trim `Invoke-ReleaseVerification.ps1` to what the script still uses, or remove the unused checks with their tests.
4. Documentation: `README.md` release section, `extensions/drm-copilot/PUBLISHING.md`, and any release task description in `.vscode/tasks.json`.

## Acceptance Criteria

- [ ] AC1: On a tag run, `publish-extension.yml` runs an npm gate step before "Publish to Marketplace" that reads the pinned MCP version from the bundled Codex `config.toml` and polls npm until that exact version resolves.
- [ ] AC2: The gate's poll schedule covers at least 4 hours; the step and job `timeout-minutes` exceed the schedule and do not exceed 360.
- [ ] AC3: The gate fails with `::error::` naming the version when the poll ends without a match, and when the pin is missing or malformed; the error text states the safe recovery.
- [ ] AC4: On a pull-request run the gate and the publish step do not run.
- [ ] AC5: `publish-mcp-npm.yml` skips `npm publish` with `::notice::` when the tag version already resolves, and otherwise publishes exactly as before.
- [ ] AC6: The npm verify poll emits `::warning::` and exits 0 on timeout; a resolved version that differs from the tag version emits `::error::` and exits 1.
- [ ] AC7: Every `pwsh` step that runs an expected-failing `npm view` resets `$LASTEXITCODE` or exits explicitly.
- [ ] AC8: `Invoke-ReleaseTagPush.ps1` pushes both tags without waiting for npm or the publish step, confirms each workflow run exists, and exits 0 when both runs started.
- [ ] AC9: The script's resume path pushes only `v<ver>` when `mcp-server-v<ver>` already exists on origin at the same commit, and the `VERSION_CONSUMED_ELSEWHERE` pre-check still aborts a fresh release whose version already resolves.
- [ ] AC10: Unused verification code and its tests are removed or the remaining code is fully covered; Pester tests cover the script and the structural workflow assertions; `actionlint` passes.
- [ ] AC11: `README.md` and `extensions/drm-copilot/PUBLISHING.md` describe the new flow, including the recovery for a gate timeout.
- [ ] AC12: CI on the PR head is green; the PR closes #723.

## Dependencies / Risks

- The publish jobs run only on tag pushes, so tag-only steps are verified by text, by extracted-script tests, and by the green PR run; the first live proof is the next release.
- A multi-hour gate holds a runner for that time; acceptable for a release job.
- A warning-only npm timeout could hide a publish npm silently dropped; the extension gate covers that case because it refuses to publish until the pinned version resolves.

## Verification Steps

- `actionlint` on both workflows.
- Pester tests that read the workflows and test the scripts, through the test-execution launcher in parallel.
