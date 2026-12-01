# Task Check: P5-T4

Timestamp: 2026-11-29T15-35
Command: SCRATCH/issue-1244-psqc.ps1 tests/scripts/claude-runtime/fast-mode-skill-contract.Tests.ps1; sh SCRATCH/issue-1244-retry.sh <out> pester -TestPath tests/scripts/claude-runtime/fast-mode-skill-contract.Tests.ps1
EXIT_CODE: 0
Output Summary:
- Created `tests/scripts/claude-runtime/fast-mode-skill-contract.Tests.ps1` (177 lines). For each labeled unit in every copy it extracts the unit text from its section (a line or list item that begins with the label, up to the next blank line, list item, heading, or harness-section marker), joins the lines with single spaces, and asserts the ordinal tokens: epic-orchestrate manifest, checkpoint, procedure, conflict (DEC-7), and early-start (DEC-8) units in the `.claude` and `.agents` skills and both bundles; the epic-run and epic-plan (DEC-11) units in source, generated, and bundle copies; the orchestrate units (the eight P1-T9 tokens over `## Step S9 — CI Green Gate` and `## PR Creation Gate`, Codex `## CI Green Gate` and `## PR Creation Gate`); the brief units in four copies (the four P1-T12 tokens); the rule section `## Epic fast mode (issue #1246)` in source, generated, and bundle copies; the template line `# fast_mode: true` in both copies; and the Claude argument hints `"[epic-slug] [--fast]"` and `"[--fast] [epic objective or epic-manifest-path]"`. Each unit is asserted not to contain `Child CI opt-out`.
- Negative rows on in-memory text: a removed unit yields no unit text; a removed token is reported missing.
- Static: the first analyzer pass reported `PSUseBOMForUnicodeEncodedFile` for the literal em dash in the S9 heading; it is now built with `[char]0x2014`. Restart pass: Invoke-Formatter no change, PSScriptAnalyzer 0 findings.
- Result: 47 tests, 0 failures (launcher exit 0) on both passes.
