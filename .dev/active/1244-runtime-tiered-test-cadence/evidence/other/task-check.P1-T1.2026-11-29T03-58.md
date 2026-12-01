# Task Check: P1-T1

Timestamp: 2026-11-29T03-58
Command: npx prettier --check config/test-cadence.json; node JSON.parse of config/test-cadence.json
EXIT_CODE: 0
Output Summary:
- Changed files: config/test-cadence.json (created).
- Format: the first prettier --check reported a style difference in the new file; npx prettier --write config/test-cadence.json was applied, and the re-check printed "All matched files use Prettier code style!" (exit 0). The root format:check globs do not cover config/.
- Lint and type check: not applicable (JSON data file).
- Test selection: none. Rule: a changed configuration path selects the contract tests that read it; TCT-CONFIG-COMMITTED (created in P2-T1) is the only reader, so no existing test reads the file (search of tests/ for config enumeration patterns found none).
- Content: schema_version 1; boundaries t0MaxSeconds 120, diagnosticMinSeconds 180, t4MinSeconds 240, t6MinSeconds 360; maxRuntimeSeconds 86400; staleAfterSeconds 604800; outlier medianMultiplier 10, floorSeconds 60; scopedRestart maxChangedFiles 10, fullPassTriggers (SR-4 typed pattern lists for SHARED_TEST_SUPPORT, MANIFEST, LOCKFILE, TOOL_CONFIG, WORKFLOW) and languageExtensions (MULTI_LANGUAGE sets); suites pester, pytest, jest, jest-extension, each with one jobNamePrefixes value (the four TRJ values), junitArtifacts, and perFileCoverageArtifact (pester poshqc-test-results; pytest python-coverage; jest and jest-extension null). No mstest or bats entry.
