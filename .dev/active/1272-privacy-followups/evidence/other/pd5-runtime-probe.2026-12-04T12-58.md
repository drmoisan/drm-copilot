# PD5 Runtime Probe (P2-T1)

Timestamp: 2026-12-04T12-58
Command: sh SCRATCH/issue-1272-pd5-probe.sh (runs node SCRATCH/issue-1272-pd5-probe.mjs and pwsh -NoProfile -File SCRATCH/issue-1272-pd5-probe.ps1)
EXIT_CODE: 0
Output Summary:
- Runtimes: Node v26.13.0 (String.prototype.toLowerCase on a single code point, String.prototype.normalize, String.prototype.trim); PowerShell 7 on .NET ([System.Text.Rune]::ToLowerInvariant, String.Normalize(FormC), String.Trim()).
- Lowering rows are compared after the D3 rule (keep the runtime result only when it is exactly one code point; U+0130 maps to U+0069).

| Probe | Node | .NET | Result |
|---|---|---|---|
| lower U+0049 | U+0069 | U+0069 | agree |
| lower U+00C4 | U+00E4 | U+00E4 | agree |
| lower U+00C5 | U+00E5 | U+00E5 | agree |
| lower U+00C9 | U+00E9 | U+00E9 | agree |
| lower U+00DF | U+00DF | U+00DF | agree |
| lower U+0130 | U+0069 U+0307 (two code points, kept as U+0130 by the rule) | U+0130 | differ (raw); covered by the D3 U+0130 override, both give U+0069 |
| lower U+0131 | U+0131 | U+0131 | agree |
| lower U+03A3 | U+03C3 | U+03C3 | agree |
| lower U+1E9E | U+00DF | U+00DF | agree |
| NFC of U+0061 U+0308 | U+00E4 | U+00E4 | agree |
| trim membership U+0085 | not trimmed | trimmed | differ (by design; D3 uses the explicit set T) |
| trim membership U+00A0 | trimmed | trimmed | agree |
| trim membership U+2003 | trimmed | trimmed | agree |
| trim membership U+FEFF | trimmed | not trimmed | differ (by design; D3 uses the explicit set T) |
| NFC with an unpaired surrogate (U+D800 U+0061 U+0308) | no throw; U+D800 U+00E4 (composed) | throws MethodInvocationException | differ; covered by the D3 unpaired-surrogate skip |

- Lowering rows that differ for a code point other than U+0130: none.
- PD5-OVERRIDE: none (no override beyond U+0130 is required).
