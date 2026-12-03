# Coverage and baseline comparison

Timestamp: 2026-12-03T18-33
Command: comparison of the final-qc-pester artifact with the pester-baseline artifact
EXIT_CODE: 0
Output Summary:
- Baseline (P0-T3): pass 32478, fail 0, line coverage 96.95 percent (49741 covered, 1563 missed).
- Final (P3-T2): pass 32485, fail 0, line coverage 96.95 percent (49741 covered, 1563 missed).
- No new failing test (pass count up by 7, the new suite). Repo-wide line coverage is not lower than baseline and is at or above 85 percent.
- No production source file changed (one workflow, two Markdown files, one new Pester test), so no per-file coverage applies.
