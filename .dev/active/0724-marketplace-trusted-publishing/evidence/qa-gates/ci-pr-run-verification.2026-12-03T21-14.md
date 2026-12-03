# PR run verification for AC-10 and modified-workflow-needs-green-run

Timestamp: 2026-12-03T21-14
Command: gh run view 47200870864 --json jobs; gh run view 47200870864 --log (filtered to the Publish to Marketplace job); gh run list --branch bug/marketplace-publish-node22-724
EXIT_CODE: 0
Output Summary: The `pull_request` run 47200870864 of `publish-extension.yml` at head d07b76f27 concluded success. In job `Publish to Marketplace`, `actions/setup-node` ran with `node-version: 22` and reported node v22.23.5 and npm 10.9.9. `Install extension dependencies` (`npm ci`) succeeded and added 437 packages. `Build extension bundle` succeeded. `Package extension` ran `npx --yes @vscode/vsce@^4.1.1 package` and reported `Packaged: drm-copilot-2.0.3.vsix (1215 files, 4.68 MB)`. Step `Publish to Marketplace` was skipped by its tag guard. The test jobs `Extension Tests (ubuntu-latest)` and `Extension Tests (windows-latest)` ran on Node 20 and succeeded. The repository `CI` run 47200871259 at the same head concluded success, including `CI Required Gate`.

## Criteria covered

- AC-10: satisfied by the run above.
- AC-7 (green PR run half): confirmed at head d07b76f27.
- modified-workflow-needs-green-run: satisfied by the green run of the modified workflow on the branch head.
