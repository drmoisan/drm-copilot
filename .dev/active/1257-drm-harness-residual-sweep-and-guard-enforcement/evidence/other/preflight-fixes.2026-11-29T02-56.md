# Preflight fixes

- Timestamp: 2026-11-29T02-56
- Plan: .dev/active/1257-drm-harness-residual-sweep-and-guard-enforcement/plan.2026-11-28T21-25.md

## Fixes

1. P0-T1 | missing recorded item | P3-T4 reads the guard and marker-related suites "recorded in P0-T1", but P0-T1 did not list them. Added "the guard and marker-related test suites (read by P3-T4)" to the P0-T1 Record list.
2. P2-T1 | incomplete scope list | The apply list named only part of the residual surface and omitted `docs/`, other workflows, and root files that spec.md and the epic surface table assign to residual; a zero-change run in P3-T1 would otherwise find them unswept. The task now states the whole residual surface, with the named folders as examples.
3. P2-T3 | missing path in exclusion check | spec.md acceptance criterion 6 includes the `2026-11-29-drm-harness-*` potentials if still present; the P2-T3 path list omitted them. Added.
