# actionlint: publish-extension.yml (P2-T1)

Timestamp: 2026-12-06T13-57
Command: scripts/dev-tools/run-actionlint.ps1 .github/workflows/publish-extension.yml (through a sh file under SCRATCH)
EXIT_CODE: 0
Output Summary: actionlint exit 0, 0 findings. State read from the file: the step `Publish to Marketplace` runs `vsce publish --oidc` behind the `startsWith(github.ref, 'refs/tags/v')` guard; the publish job has `permissions` `contents: read` and `id-token: write`; `needs` names `drm-harness-extension-tests`, an existing job; no `VSCE_PAT`, `NPM_TOKEN`, or `NODE_AUTH_TOKEN` text. These properties were already present on this base (issue #724) and were not changed by this child except for the sweep; see executor-decisions item 5.
