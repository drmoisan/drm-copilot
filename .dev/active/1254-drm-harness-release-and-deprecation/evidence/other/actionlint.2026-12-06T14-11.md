# actionlint: verify-published-releases.yml (P2-T5)

Timestamp: 2026-12-06T14-11
Command: scripts/dev-tools/run-actionlint.ps1 .github/workflows/verify-published-releases.yml (run in the P2 phase gate script under SCRATCH, after the floor step and the added pull_request path were written)
EXIT_CODE: 0
Output Summary: actionlint exit 0, 0 findings for verify-published-releases.yml; the same run reported exit 0 for publish-extension.yml and publish-mcp-npm.yml. The floor step keeps the `$LASTEXITCODE = 0` resets after the nested git ls-remote and npm view commands.
