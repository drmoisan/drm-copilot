# Pattern Controls (P0-T2)

Timestamp: 2026-12-06T05-24
Command: sh SCRATCH/issue-1255-run-controls.sh (runs each check pattern with grep against SCRATCH/issue-1255-controls.txt)
EXIT_CODE: 0
Output Summary: Every pattern matches its control line (count above zero). The drive-letter pattern returns 0 for the https URL line. The inverse filter removes the DanMoisan.drm-harness line (0 remaining) and keeps the bare-name line (1 remaining).

The controls file uses the invented user segment `exampleuser`.

| Pattern | Count |
|---|---|
| drive letter, all lines | 2 |
| drive letter, forward-slash control | 1 |
| drive letter, backslash control | 1 |
| drive letter, https URL line (must be 0) | 0 |
| user segment | 2 |
| home path | 1 |
| bare name before filter | 2 |
| bare name after inverse filter (must be 1) | 1 |
| extension-id line after inverse filter (must be 0) | 0 |
| unlisted angle token | 1 |
| tone words (eight words, one line each) | 8 |
| exclamation mark | 1 |
| non-ASCII (LC_ALL=C) | 1 |
