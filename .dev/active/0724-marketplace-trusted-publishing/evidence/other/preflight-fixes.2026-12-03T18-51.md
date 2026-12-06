# Preflight Fixes (remediation cycle R1)

Timestamp: 2026-12-03T18-51
Plan: remediation-plan.2026-12-03T18-46.md

- Fix 1 (Conventions, audit gate command bullet): the exceptions path was written relative (`config/npm-audit-exceptions.json`), which resolves only when the manifest is the repository root. The workflow passes the workspace-rooted path because the working directory is the manifest. Task text now reads `<repository root>/config/npm-audit-exceptions.json`. Class: trivial (command-form correction, assertion meaning unchanged).

No substantive defect found. Plan validator: ok.
