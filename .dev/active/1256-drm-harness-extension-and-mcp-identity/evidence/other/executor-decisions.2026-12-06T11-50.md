# Executor Decisions (#1256, resumed run 2, continued)

Timestamp: 2026-12-06T11-50
Plan: .dev/active/1256-drm-harness-extension-and-mcp-identity/plan.2026-11-28T21-25.md
Continues: executor-decisions.2026-12-06T10-57.md (ED-15 and ED-16); ED-1 to ED-16 remain in force.

- ED-17 ([P3-T1] task check): the D-18 readers of `src/extension.ts` include the nine callers with their own inline `vscode` factories; they fail at activation until [P3-T2] updates them, which the plan states as the mechanism that catches a missed caller. Recommended option taken: they run in the [P3-T2] task check and in the [P3-T5] union, not in the [P3-T1] check; the [P3-T1] check runs the new tests, `extension.test.ts`, and every importer of the updated harness.
- ED-18 ([P3-T3]): the README already holds the repository slug `drmoisan/drm-copilot`, a committed X-1 protected span that no run rewrites, so the plan's test `readme holds no old-name token other than the legacy prefix` could never pass as worded. Recommended option taken: the test also removes the values of the committed unqualified protected spans of `scripts/product-rename/rename-mapping.json` (no `paths`, no `line_contains`; the list is asserted non-empty) before searching for the four old-name tokens. Any other occurrence still fails the test; the README is not edited outside the new section.
- ED-19 ([P3-T4]): the plan's split-aware form list would not see the regular-expression character-class form found at [P1-T5]. The post-apply search was run with the plan's list (0 files) and with the class form added (2 release-owned files, pending nodes 1 and 2). Both results are recorded in rename-guard.2026-12-06T11-41.md; no extension-owned file holds an old folder path form.
