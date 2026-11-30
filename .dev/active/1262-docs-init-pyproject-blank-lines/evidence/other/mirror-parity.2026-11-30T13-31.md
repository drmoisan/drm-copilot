# Mirror parity (P1-T5 and P1-T6)

Timestamp: 2026-11-30T13-31
Command: sha256sum of both DocsProfileSourceRoot.psm1 copies; tr -cd '\r' | wc -c for CR bytes; od of the first three bytes for a BOM; git diff against the merge base of origin/main and HEAD for the source file; git status --porcelain
EXIT_CODE: 0
Output Summary: The two copies are byte-identical, use LF endings, and carry no BOM. The diff of the source file against the merge base is one changed line, the addition of [AllowEmptyString()] after [AllowEmptyCollection()] on the $Line parameter of Get-DocsProfileTomlKeyValue.

- Source copy (.claude/lib/docs/DocsProfileSourceRoot.psm1) SHA-256: 21133d75f792abfb94567d77dc45dbeec03884f36d24c231fa5fd2508c4a045a
- Bundle copy (extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsProfileSourceRoot.psm1) SHA-256: 21133d75f792abfb94567d77dc45dbeec03884f36d24c231fa5fd2508c4a045a
- CR bytes: 0 in each copy. First three bytes: 3c 23 0a (no EF BB BF).
- Porcelain lists both psm1 files as modified (M) plus the three test files.
