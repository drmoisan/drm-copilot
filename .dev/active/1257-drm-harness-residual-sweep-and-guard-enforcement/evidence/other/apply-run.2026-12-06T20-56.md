# Apply Run [P2-T1]

Timestamp: 2026-12-06T20-56
Command: sh SCRATCH/issue-1257-tool.sh -Surface residual -Apply (scripts/product-rename/Invoke-ProductRename.ps1, report to standard output, kept in SCRATCH/apply-report.md); then git add of the tool's 116 changed paths and git commit
EXIT_CODE: 0
Output Summary: Tool exit 0 (TOOL_EXIT=0). Apply report Summary equals the dry run: Files changed 116, Occurrences 871 (undercounted by 2, finding F-1257-1), Path renames 4, .dev/active folders included 3 and excluded 122, Skipped files 2. Pre-apply commit 747e5d12ea50b322b275077dd913ebf64d628241; apply commit 2b5f0cf4fe8dec1e9dad3087e3ac6b8759fb799c (first parent 747e5d12ea50b322b275077dd913ebf64d628241). `git status --porcelain` empty after the commit. `git diff --name-status -M HEAD~1 HEAD` lists 116 rows: 112 `M`, each listed in the dry-run `## Files`, and 4 `R`, each equal to a planned row of the dry-run `## Path Renames`; no unlisted path, no unplanned rename, no other status (sh SCRATCH/issue-1257-apply-verify.sh against rename-dry-run.2026-12-06T20-44.md: DIFF_ROWS=116 M=112 R=4 PLANNED_RENAMES=4 MISSING_RENAMES=0 BAD=0).

## Path renames (git mv by the tool)

| Old | New | Status in apply commit |
| --- | --- | --- |
| .github/workflows/_drm-copilot-extension-tests.yml | .github/workflows/_drm-harness-extension-tests.yml | R |
| scripts/dev-tools/DrmCopilotPromptSupport.ps1 | scripts/dev-tools/DrmHarnessPromptSupport.ps1 | R |
| scripts/dev-tools/Enter-DrmCopilotShell.ps1 | scripts/dev-tools/Enter-DrmHarnessShell.ps1 | R |
| tests/scripts/dev-tools/Enter-DrmCopilotShell.Tests.ps1 | tests/scripts/dev-tools/Enter-DrmHarnessShell.Tests.ps1 | R |

## Notes

- No file was edited by hand; the commit holds only the tool output (679 insertions, 679 deletions across 116 files).
- Open-issue folders rewritten: `.dev/active/1069-refresh-host-tooling/` (3 files) and `.dev/active/1082-devcontainer-current-baseline/` (3 files); `.dev/active/0977-current-codex-model-routing/` is included but holds no old-name token.
- The staging command was `git add -A -- .github scripts tests README.md config examples schemas extensions .devcontainer .dev` (pathspec-limited); `git status --porcelain` before it listed only the 116 tool-changed paths and no untracked file, so the staged set equals the tool output. Recorded as deviation D-EX-8 because the executor rule names `git add -- <paths>` without `-A`.
