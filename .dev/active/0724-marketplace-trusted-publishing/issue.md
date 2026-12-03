# marketplace-publish-uses-expiring-pat (Issue #724)

- Issue: #724
- Issue URL: https://github.com/drmoisan/drm-copilot/issues/724
- Work Mode: full-bug

## Summary

`.github/workflows/publish-extension.yml` publishes to the VS Code Marketplace with a long-lived Azure DevOps personal access token (`vsce publish --pat ${{ secrets.VSCE_PAT }}`). The token expired on 2026-09-27 (v1.1.12 release failure), and Azure DevOps retired global personal access tokens on 2026-12-01, so the publish step can no longer succeed. Extension releases are blocked.

## Proposed Fix

Use Marketplace Trusted Publishing: grant the `publish` job `id-token: write` and `contents: read`, and publish with `npx --yes @vscode/vsce publish --oidc`. The owner configured the Trusted Publishing policy (owner drmoisan, repository drm-copilot, workflow publish-extension.yml, empty environment). Acceptance criteria are tracked in `spec.md` (full-bug mode).

## Source

Promoted record: `.dev/potential/promoted/2026-09-27-marketplace-publish-uses-expiring-pat.md`.
