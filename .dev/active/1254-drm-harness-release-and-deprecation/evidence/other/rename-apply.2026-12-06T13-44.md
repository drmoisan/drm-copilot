# Rename Tool Apply (release surface)

Timestamp: 2026-12-06T13-44
Command: pwsh -NoProfile -File scripts/product-rename/Invoke-ProductRename.ps1 -Surface release -Apply -Repository drmoisan/drm-copilot -ReportPath .dev/active/1254-drm-harness-release-and-deprecation/evidence/other/rename-apply-report.2026-12-06T13-42.md (run through a sh file under SCRATCH, from a clean tree)
EXIT_CODE: 0
Output Summary:
- The applied report is rename-apply-report.2026-12-06T13-42.md in this folder.
- `git status --porcelain` after apply listed exactly the 16 paths of the dry-run report (14 modified, 2 renamed by git mv: Publish-DrmCopilotExtension.ps1 to Publish-DrmHarnessExtension.ps1 and its test file) plus the untracked applied report. No path outside the dry-run report changed.
- No swept file was hand-edited. One restoration, not an edit of swept content: the tool also rewrote old-name text on one line of the released [0.0.1] section of extensions/drm-harness/CHANGELOG.md (the `drmCopilotMcpProvider` bullet; the release surface has no apply-side exclusion for that file). That single line was restored to its pre-sweep text. Check: the md5 of the lines from `## [0.0.1]` to end of file is identical before (git HEAD) and after (301f899513093947d1924974ccd02159).
- No file named Publish-DrmCopilotExtension remains tracked under scripts/ or tests/. The shard-weight key in config/poshqc-shard-weights.json still names the old file; the plan assigns it to the residual child.
