# Hash Re-Baseline (AD6)

Timestamp: 2026-12-06T14-18
Command: sha256sum .claude/agents/epic-orchestrator.md .claude/skills/epic-orchestrate/SKILL.md ; git add -- tests/scripts/dev_tools/parallel_orchestrator_surface_expectations.py (before the edit) ; git diff -- tests/scripts/dev_tools/parallel_orchestrator_surface_expectations.py (worktree versus index, after the edit) ; env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest tests/scripts/dev_tools/test_parallel_orchestrator_surface_contracts.py --junitxml=artifacts/python/junit.xml ; poetry run black --check / ruff check / pyright on the edited file
EXIT_CODE: 0
Output Summary: both frozen files are LF in the working tree (0 CR bytes) and their diff against HEAD is token-only (mcp tool-name prefix, 7 lines, length-preserving). New digests: .claude/agents/epic-orchestrator.md af67b4070bdfed9065e98c3a85c904e4eb5e385b7ba4f1aae1eeff3ccf0f3350; .claude/skills/epic-orchestrate/SKILL.md 2a6d56329fc8c8a30f4d5399cec2f899afc1d75b8fa76ecbf8c19ae9c895875d. The worktree-versus-index diff below changes only the two digest strings and adds the comment paragraph beginning "# RE-BASELINED by issue #1252.". test_frozen_epic_surface_matches_pinned_baseline_digest passed for both parameters; the whole file passed 38/38 (pytest -n auto; one launcher queue timeout, exit 75, preceded the run). Black "1 file would be left unchanged.", Ruff "All checks passed!", Pyright "0 errors, 0 warnings, 0 informations".

Index note: the plan stages the swept tree with git add -A before the edit; the executor contract forbids git add -A, so only this file was staged (its swept state) before the edit, which gives the same worktree-versus-index isolation for this file (decision D7).

## Worktree-Versus-Index Diff

```diff

diff --git a/tests/scripts/dev_tools/parallel_orchestrator_surface_expectations.py b/tests/scripts/dev_tools/parallel_orchestrator_surface_expectations.py
index b6e4c07fa..1d33d8e60 100644
--- a/tests/scripts/dev_tools/parallel_orchestrator_surface_expectations.py
+++ b/tests/scripts/dev_tools/parallel_orchestrator_surface_expectations.py
@@ -300,14 +300,19 @@ FILLED_RESERVED_HEADINGS: tuple[str, ...] = (
 # `## Checkpoint Persistence` section gained the agent memory commit duty
 # paragraph. Only the agent digest moved in this step, and the pin stays live for
 # both entries.
+#
+# RE-BASELINED by issue #1252. The harness surface sweep of the drm-harness rename
+# (epic #1249) replaced the old product's MCP tool-name prefix with
+# `mcp__drm-harness__` in both files. Only that token rename moved both digests;
+# no other byte changed, and the pin stays live for both entries.
 PINNED_FROZEN_SURFACE_HASHES: tuple[tuple[str, str], ...] = (
     (
         ".claude/agents/epic-orchestrator.md",
-        "af9df0f2e92d2cfaa35003bbd731d3131e373d2dba74f5b04f70f9034033a9c2",
+        "af67b4070bdfed9065e98c3a85c904e4eb5e385b7ba4f1aae1eeff3ccf0f3350",
     ),
     (
         ".claude/skills/epic-orchestrate/SKILL.md",
-        "465003ac0867c3d7681065d84c9d31ae849a37bbac75b8697e78d0b32bba709e",
+        "2a6d56329fc8c8a30f4d5399cec2f899afc1d75b8fa76ecbf8c19ae9c895875d",
     ),
 )
 

```

