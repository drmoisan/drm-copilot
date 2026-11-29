# Preflight Fixes

Timestamp: 2026-11-29T14-02
Plan: .dev/active/1250-drm-harness-rename-tool-and-guard/plan.2026-11-28T21-22.md

Preflight round three (single preflight after owner-approved revision OD-1).

## Fixes

1. [P4-T5] | literal consistency between tasks | The scope acceptance required every changed path to be in the `## Implementation Strategy` set of `spec.md`, while [P1-T2], [P2-T1], and [P2-T2] permit splitting a test file into `<Name>.<Area>.Tests.ps1` siblings that the set does not list. Added the clause that a split sibling named by those split clauses counts as part of the test file it was split from. The assertion is unchanged: the same test-file roles, and no other path, are allowed.

## Round-two defect

- [P2-T1] reference-scope full-mapping test: resolved. The `Tests (apply, added)` bullet of [P2-T1] now asserts that, with `-Surface extension -ReferenceScope`, a fixture file of another non-tool/runbook surface holding both `extensions/drm-copilot/` and a token outside the extension `reference_rewrites` (for example `drm_copilot`) has only `extensions/drm-copilot/` rewritten, the other token's bytes are unchanged, and its `## Cross-Surface References` row names the owner surface.
