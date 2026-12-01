# Preflight Fixes (Structural Revision Preflight, Reversion Note)

Timestamp: 2026-11-29T00-24
Plan: .dev/active/1247-bundled-ci-workflows-generated-and-exercised/plan.2026-11-28T17-43.md
Prior record: `evidence/other/preflight-fixes.2026-11-29T00-22.md` is superseded by this note and is not edited.

The fix recorded in `preflight-fixes.2026-11-29T00-22.md` (the batch-budget preamble bullet) was reverted from the plan. The executor SubagentStop hook resolves the item worktree from the delegation prompt to a different worktree, which holds the revision-1 plan, and this isolated agent cannot write a fix record there. Because the same pass returns `PREFLIGHT: REVISIONS REQUIRED`, the batch-budget fact is passed to the planner revision instead of being fixed in place. The plan now carries no preflight edit from this pass.
