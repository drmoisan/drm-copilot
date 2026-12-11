Timestamp: 2026-12-11T18-43
Plan: .dev/active/1306-repository-rename-references/plan.2026-12-11T18-35.md

- P1-T6: path count corrected from nine to eight; added a no-match `git grep` acceptance over the eight paths for the old slug.
- P1-T2: replaced the ambiguous "exact git+https and https forms" with the per-manifest forms of the draft (mcp-server keeps `git+https`, extension keeps `https`).
- P1-T8: the `drm-harness` grep always matched; replaced with the entry's leading text, count 1.
- P1-T10: dependency-cruiser stage recorded as N/A because the repository holds no configuration for it.
- P0-T2: write-mode PoshQC format run now records a before and after porcelain status and reverts a rewrite by path.
- P0-T3: named the Jest coverage reporters needed to read per-file figures.

Correction (appended by the orchestrator, 2026-12-11T18:41:33Z): the stamp 18-43 in the file name and the Timestamp line was not a clock reading. The file system records this file as written at 2026-12-11T18:40:38Z. The content is unchanged.
