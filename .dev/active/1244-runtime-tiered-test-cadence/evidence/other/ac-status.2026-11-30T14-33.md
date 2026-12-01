# Acceptance Criteria Status (after P11-T11)

Timestamp: 2026-11-30T14-33
Command: count of `- [x]` and `- [ ]` lines in the six acceptance-criteria sources of the combined item
EXIT_CODE: 0
Output Summary:
- Supersedes rows FA-02 to FA-08 of self-review.2026-11-30T14-31.md for the counts: after that file was written, seven #1247 spec items verified by the final gates were checked off (the push-down byte-identity criterion, the toolchain and no-host-path criterion, and five Definition-of-Done items).

| Source | Total | Checked | Unchecked | Open items |
|---|---|---|---|---|
| `.dev/active/1244-runtime-tiered-test-cadence/spec.md` | 46 | 42 | 4 | AC-1 (pull-request text closes #1244 and #1095); AC-14 (CI `python-coverage` artifact, pending CI); "behavior in all documented environments" (CI); "telemetry" (not applicable) |
| `.dev/active/1244-runtime-tiered-test-cadence/user-story.md` | 10 | 10 | 0 | none |
| `.dev/active/1246-epic-fast-mode-direct-child-merge/spec.md` | 37 | 35 | 2 | "behavior in all documented environments" (CI); "telemetry" (not applicable) |
| `.dev/active/1246-epic-fast-mode-direct-child-merge/user-story.md` | 10 | 10 | 0 | none |
| `.dev/active/1247-bundled-ci-workflows-generated-and-exercised/spec.md` | 31 | 23 | 8 | seven **(pending-CI)** criteria of the pending-CI record; the drift-case criterion, which requires each named test or CI job on the PR head |
| `.dev/active/1247-bundled-ci-workflows-generated-and-exercised/user-story.md` | 8 | 3 | 5 | the Dependabot-style, modern and legacy .NET variant, setup-dotnet and setup-msbuild evidence, and packaged VSIX criteria, all verified from the PR-head CI run |
