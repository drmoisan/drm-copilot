# Remediation Inputs: marketplace-trusted-publishing (#724), CI failure cycle 1

Remediation-Mode: proportionate

Review-Verdict: REMEDIATION_REQUIRED

Failing head: f22f067c0032e3678120b802e075887d60940448 (PR #1267, CI run 47177119103)

## Findings

### F-1: NPM Audit Gate fails in all three manifests (Blocking)

- Failing checks: `NPM Audit Gate / npm audit (.)`, `NPM Audit Gate / npm audit (extensions/drm-copilot)`, `NPM Audit Gate / npm audit (packages/mcp-server)`.
- Failing job URL (root manifest): https://github.com/drmoisan/drm-copilot/actions/runs/47177119103/job/144506141243
- Remediability: autonomous
- Finding-Scope: contained
- Cause: advisories published after the last green run on `main` (2026-12-01) now fail the audit gate in every manifest and are unrelated to this branch's workflow change: GHSA-ghv9-86vm-4v8m (cross-spawn 7.0.0 to 7.0.6, critical, all three manifests), GHSA-cf2h-pxjq-68xw, GHSA-c859-jr93-m5j4, and GHSA-hqmv-qgp3-jx75 (minimatch 7.4.0 to 11.0.7, high), and GHSA-qxr8-q827-836c (glob 13.0.5 to 14.0.5, moderate), in the root and extension manifests. A read-only `npm audit` in each manifest reports these and `npm audit fix` is offered as available (cross-spawn 7.1.2, minimatch 11.0.10, glob 14.0.7).
- Required change: update the lockfile resolution in each affected manifest (`package-lock.json` at the root, in `extensions/drm-copilot/`, and in `packages/mcp-server/`) to non-vulnerable versions of cross-spawn, minimatch, and glob through a non-breaking `npm audit fix` (no `--force`), changing no `package.json` dependency range unless the fix cannot be made otherwise. Do not edit `config/npm-audit-exceptions.json` to waive these advisories; they have patched releases. Confirm each manifest passes the repository's audit gate command locally and that the manifests' installs, compile, and unit tests still pass for the changed files.
- Why in this PR: `main` is blocked for every pull request by these advisories, the extension release is blocked until this PR merges, and a lockfile-only resolution update is contained.
