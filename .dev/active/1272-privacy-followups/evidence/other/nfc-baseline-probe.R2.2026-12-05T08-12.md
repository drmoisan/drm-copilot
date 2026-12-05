# NFC Baseline Probe (R2 P1-T1): establishing B

Timestamp: 2026-12-05T08-10
Plan: remediation-plan.2026-12-05T07-21.md
Command: sh SCRATCH/issue-1272-r2-probe.sh (node SCRATCH/issue-1272-r2-probe-build.mjs builds the inputs and the Node 26 expected values from the age source; SCRATCH/issue-1272-r2-probe-run.cjs runs under Node 26.13.0 and under the VS Code Electron runtime through ELECTRON_RUN_AS_NODE; pwsh -NoProfile -File SCRATCH/issue-1272-r2-probe-run.ps1 runs under PowerShell 7 on .NET 10 on Windows; node SCRATCH/issue-1272-r2-probe-compare.mjs derives each runtime's version and B with a cap of 14.0); sh SCRATCH/issue-1272-r2-bundle-guard.sh plus node SCRATCH/issue-1272-r2-witness.cjs for the B-witness vectors
EXIT_CODE: 0
Output Summary:
- B = 14.0. Lowest behavior-derived version over the probed runtimes is 15.1 (.NET 10 on Windows); B is capped at 14.0 because the `windows-latest` runtime of `poshqc / PowerShell QC`, Node 20, Node 18.0.0, and a Linux PowerShell were not probed (rows below).
- Probed runtimes: Node 26.13.0 V = 17.0 (0 mismatches); Electron 43.8.6 (Node 24.22.1) V = 17.0 (0 mismatches); PowerShell 7.6.10 on .NET 10.0.15 on Windows V = 15.1 (112 mismatches, all at Ages 16.0 and 17.0).

## Age Source

- URL: https://www.unicode.org/Public/17.0.0/ucd/DerivedAge.txt
- Location: SCRATCH/issue-1272-r2-dl-age/DerivedAge.txt (its own new directory; read as data only; never committed, never executed)
- SHA-256: f8ecdf768bdc210f201abd271d9bc587825618a86a7046a8146cc816393f1998
- First line: `# DerivedAge-17.0.0.txt` (LF line endings, 2119 lines)
- Age versions listed: 1.1, 2.0, 2.1, 3.0, 3.1, 3.2, 4.0, 4.1, 5.0, 5.1, 5.2, 6.0, 6.1, 6.2, 6.3, 7.0, 8.0, 9.0, 10.0, 11.0, 12.0, 12.1, 13.0, 14.0, 15.0, 15.1, 16.0, 17.0

## Probe Method

- Behavior-derived normalization version V of a runtime: the highest Age V such that, for every Age up to V, each code point of that Age with a canonical decomposition gives the Node 26 result for NFC of its Node 26 NFD, and each code point with a non-zero canonical combining class gives the Node 26 result for the two reorder probes (NFC of the code point followed by U+0334, and NFC of U+0345 followed by the code point).
- Inputs: 299448 listed code points; surrogates and Cn code points excluded; 13253 code points with a canonical decomposition and 1915 code points with a non-zero combining class under Node 26; 17083 probe inputs. Inputs SHA-256 (SCRATCH/issue-1272-r2-probe-out/inputs.json): 0a7a939b81f91d0134dffbc6e33ace9bc165800d5e0f71f6f92dae201f5c7912. Expected-value file SHA-256 (meta.json): 572d2a6695618feed700eeb5a248270e19f0966f260ac7fb22d71d7d61cba1ca.

## Runtime Rows

| Runtime | Why it is in scope | Reported versions | Probe result | Behavior-derived V |
|---|---|---|---|---|
| Node 26.13.0 | pinned toolchain; CI unit jobs | Unicode 17.0, ICU 78.3 | 0 of 17083 mismatches; output SHA-256 54ccdee0e3e956edecfadf2c1a73e502affdcc25a8b3991fdbaec494f3af375e | 17.0 (reference) |
| VS Code Electron 43.8.6 (Node 24.22.1) | installed VS Code runtime that loads the extension | Unicode 17.0, ICU 78.2 | 0 mismatches; output SHA-256 equal to Node 26 | 17.0 |
| PowerShell 7.6.10 on .NET 10.0.15, Windows (build 10.0.26300) | local Pester runs | .NET does not report a Unicode version | 112 mismatches, 0 errors; Age 16.0: 44 (first: U+0897 reorder, U+105C9 and U+105E4 composition, U+10D69 to U+10D6C reorder); Age 17.0: 68 (first: U+1ACF to U+1AD4 reorder); output SHA-256 36fef5aee26e906081c1b15846b7490b4395daf2d016834b05b5e7ff3962ff97 | 15.1 |
| Newest Node 20 (`node-version: "20"` of the publish workflows) | publish workflows run the extension Jest suite | not probed | not probed: the delegation constraint states that downloads are never executed, and no Node 20 is installed on the host | unknown; covered by the cap |
| Node 18.0.0 (`>=18.0.0` engine floor of `packages/mcp-server/package.json`) | compiles the extension `src` | not probed (ships ICU 71.1, Unicode 14.0) | not probed for the same reason; no Node 18 is installed on the host | unknown; covered by the cap of 14.0, the Unicode version of its ICU |
| PowerShell 7 on .NET on Linux | Linux hook-suite job (it does not run this module's suite) | not reachable | not probed: the WSL distribution has no PowerShell (preflight record), and a Linux PowerShell container image would be an executed download | unknown; covered by the cap |
| `windows-latest` shards of `poshqc / PowerShell QC` | CI Pester shards that run `PushDownPrivacyScan.Tests.ps1` | CI log of job `poshqc / PowerShell QC shard 1` of the newest green `CI` push run on `main`: Microsoft Windows Server 2025, 10.0.26100, image windows-2025-vs2026 version 20261123.321.1; the .NET version is not printed in the log, and no evidence record names it | not probe-able locally | unknown; B capped at 14.0; the Pester case `normalizes the B-witness vectors as the shared corpus expects` (P1-T2) is its CI-side proof |

## B and Its Derivation (RD1, RD2)

- Lowest behavior-derived version among probed runtimes: 15.1.
- Cap: at least one runtime that runs a guard or its tests could not be probed, and the Windows CI runtime cannot be probed locally, so B is no higher than 14.0.
- B = min(15.1, 14.0) = 14.0.
- RD2 reasoning: a lower B only enlarges the skip set S (part (b) of RD1 adds every code point newer than B that has a canonical decomposition, a non-zero combining class, or occurs in a decomposition), so it cannot break parity; it only widens the set of texts for which NFC is skipped.
- RD1 reasoning: by the Unicode normalization stability policies (decomposition mappings and combining classes of assigned characters never change, and a new composite whose components all predate it is a composition exclusion), a runtime whose normalization data is at B or later returns the same NFC as Node 26 for text holding no code point of S. Part (a) of S (every Cn code point of Unicode 17.0) extends this to runtimes later than 17.0. The three probed runtimes agree with Node 26 on every input of Age 14.0 or earlier, consistent with this.

## B-Witness Vectors (for P1-T2)

Computed through the shipped `normalizePrivacyComparableText` (esbuild bundle of the guard at the current head) under Node 26.13.0; the same three outputs were reproduced by `ConvertTo-PushDownPrivacyComparableText` under PowerShell 7.6.10 on .NET 10.0.15 on Windows.

| Vector | Input (code units) | Kind and Age | Node 26 result (code units) |
|---|---|---|---|
| `b-witness-composition-1` | D806 DD35 D806 DD30 (U+11935 U+11930) | composition to U+11938, Dives Akuru, Unicode 13.0 (no primary composite has Age 14.0; 13.0 is the highest Age at or below B with one) | D806 DD38 |
| `b-witness-reorder-1` | 0061 0898 0323 | U+0898, Unicode 14.0, non-zero combining class (230): reordered before U+0323, then `a` U+0323 composes | 1EA1 0898 |
| `b-witness-reorder-2` | 0061 1AC1 0323 | U+1AC1, Unicode 14.0, non-zero combining class (230) | 1EA1 1AC1 |

A runtime whose data is older than the witness Age leaves the input unchanged (no composition, or the mark is treated as a starter that blocks the U+0323 composition), so the vector fails on such a runtime.
