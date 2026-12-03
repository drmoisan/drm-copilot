# Audit gate before fix: mcp-server

Timestamp: 2026-12-03T18-52
Command: sh SCRATCH/issue-724-audit-gate.sh <mcp-server manifest> (pwsh -NoProfile -File scripts/ci/Invoke-NpmAuditGate.ps1 -AuditLevel moderate -ExceptionsPath <repository root>/config/npm-audit-exceptions.json, manifest as working directory)
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary: NPM Audit Gate: FAIL NPM_AUDIT_PROD_FINDING: npm audit --omit=dev exited 1; production dependencies carry findings at or above 'moderate'. Advisory named by the production audit: cross-spawn 7.0.0 - 7.0.6, GHSA-ghv9-86vm-4v8m (critical, 1 vulnerability). The gate stops at the production audit, so the dev-scope minimatch and glob advisories of the inputs file (F-1) are not printed by this run. git status --porcelain showed only the untracked feature-folder files before the run.
