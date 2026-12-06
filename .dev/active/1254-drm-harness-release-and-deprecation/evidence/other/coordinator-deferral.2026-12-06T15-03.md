# Coordinator Deferral: modified-workflow-needs-green-run (#1254)

Timestamp: 2026-12-06T15-03
Source: epic coordinator decision recorded in the epic checkpoint `artifacts/orchestration/epic-orchestrator-state.json` (epic #1249, integration branch `epic/drm-harness-rename-integration`) at 2026-12-06T15:02:07Z, relayed to this child orchestrator in its resume delegation prompt.
Issue: 1254
Branch: feature/drm-harness-release-and-deprecation-1254
Head at recording: 02b6a88b67ae2ec7ea4d83c764a4c6d179b904da

## Decision (verbatim)

"Defer modified-workflow-needs-green-run for publish-extension.yml, publish-mcp-npm.yml and verify-published-releases.yml to the integration pull request into main, whose diff touches extensions/drm-harness/** and the three workflow files, so their pull_request triggers run there; that PR may not merge without them green. The rule is pending integration CI and non-blocking for the child, consistent with child_ci integration_only. No further child CI dispatch."

## Application to this child

- Rule: `modified-workflow-needs-green-run` (finding R1 of `remediation-inputs.2026-12-06T14-47.md`).
- Workflows: `.github/workflows/publish-extension.yml`, `.github/workflows/publish-mcp-npm.yml`, `.github/workflows/verify-published-releases.yml`.
- Status for this child: UNVERIFIED, pending integration CI, unchecked, not blocking.
- Merge condition carried forward: the integration pull request into `main` may not merge until each of the three workflows has a green run on its head.
- CI dispatch: none further from this child. The single earlier dispatch (run 47661901917) is classified in `evidence/other/pending-integration.2026-12-06T14-59.md`.
- No release workflow run, publish, tag, or deprecation is performed by this child (decision D2).
