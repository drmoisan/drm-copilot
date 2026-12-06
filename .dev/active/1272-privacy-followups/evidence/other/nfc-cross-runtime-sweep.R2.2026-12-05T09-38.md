# NFC Cross-Runtime Sweep (R2 P1-T9)

Timestamp: 2026-12-05T09-38
Plan: remediation-plan.2026-12-05T07-21.md
Command:
- Attempts 1 and 2: `sh SCRATCH/issue-1272-r2-sweep.sh`. This bundles the shipped guard with `SCRATCH/issue-1272-r2-bundle-guard.sh`, builds the inputs under Node 26 with `node SCRATCH/issue-1272-r2-sweep-build.mjs`, runs `node SCRATCH/issue-1272-r2-sweep-run.cjs` under Node 26.13.0 and under the VS Code Electron runtime, runs `pwsh -File SCRATCH/issue-1272-r2-sweep-run.ps1` over the shipped module, and compares the outputs with `node SCRATCH/issue-1272-r2-sweep-compare.mjs`.
- Attempt 3: `sh SCRATCH/issue-1272-r2-sweep-pwsh.sh`, which runs the PowerShell side and the comparison over the attempt 2 inputs and Node outputs.
EXIT_CODE: 0
Output Summary:
- Functions called (shipped code only):
  - TypeScript: `normalizePrivacyComparableText` and `findPrivacyFindings` from an esbuild bundle of `extensions/drm-copilot/src/lib/push-down/push-down-privacy-guard.ts`; bundle SHA-256 efa612d16fa859880178e0758e495263d000caf5e50899182d7771150bf8e0b1.
  - PowerShell: `ConvertTo-PushDownPrivacyComparableText` and `Find-PushDownPrivacyFinding` from `scripts/ci/PushDownPrivacyScan.psm1`; module SHA-256 65152b7b06953b8831923d5d6a07577a3d6dd0b61f487570707529a38c7f0250.
  - F7 uses an empty user name.
- Attempts:
  - Attempt 1 (09-14) exited during the build with a RangeError.
    - Cause: the scratch builder's mark test also counted code points that decompose, so F5 exceeded the array limit.
    - Fix: marks are now code points that do not decompose and that reorder against U+0334 (class 1) or U+0345 (class 240).
  - Attempt 2 (09-15 to 09-19):
    - The build and the Node 26 and Electron runs exited 0.
    - The PowerShell runner failed when writing its first output, because the one-argument `JsonSerializer.Serialize` overload is not resolvable from PowerShell. The fix passes the type explicitly.
  - Attempt 3 (09-20 to 09-35): PowerShell exit 0, comparison exit 0. Both failures were in scratch scripts only; no tracked file changed.
- Runtimes:
  - node26: Node v26.13.0, Unicode 17.0, ICU 78.3.
  - electron: the installed VS Code Electron runtime (Node v24.22.1, Unicode 17.0, ICU 78.2).
  - pwshwin: PowerShell 7.6.10 on .NET 10.0.15, Windows.
- Not run (reasons from nfc-baseline-probe.R2.2026-12-05T08-12.md):
  - Node 20 and Node 18.0.0: the delegation constraint states that downloads are never executed, and neither is installed on the host.
  - Linux PowerShell: not reachable from the host.
  - The `windows-latest` .NET runtime: cannot be probed locally.
  - The zero-mismatch comparison covers the three runtimes above, consistent with the cap of B at 14.0. For the CI shards, the Pester case `normalizes the B-witness vectors as the shared corpus expects` is the CI-side proof.
- Input derivation (Node 26):
  - 13253 code points with a canonical decomposition.
  - 1250 distinct first code points of their NFD.
  - 964 non-decomposing marks with a non-zero combining class.
  - Code points with a non-zero class that themselves decompose (for example U+0344) are covered through their NFD in F3.
  - "Inside" means the text holds an unpaired surrogate, U+FFFE, or a code point of push-down-privacy-nfc-skip.json.

| Family | Inputs | Inside skip rule | Outside skip rule | Input SHA-256 | Output SHA-256 (node26 = electron = pwshwin) | Mismatches (inside / outside) |
|---|---|---|---|---|---|---|
| F1 every scalar value between `A` and `B` | 1112064 | 814822 | 297242 | 338598f2a5e48fabe2cb2d7aed09ad1d1c8130a80c2db194bc53eac77140946a | 34c544447bc76428083407aa3ed47a8649eddad21c81058544ebdabfc070eadb | 0 (0 / 0) |
| F2 every lone surrogate before `a` U+0308 | 2048 | 2048 | 0 | 59ad765c85a43440c33f750bf7bb0cda5f033d5c795e6da6b77ae3eaa93bbc91 | 59ad765c85a43440c33f750bf7bb0cda5f033d5c795e6da6b77ae3eaa93bbc91 | 0 (0 / 0) |
| F3 each decomposable code point and its NFD between sentinels | 26506 | 40 | 26466 | f896ed9ce88a50d88a91570c823055db624475d4c6e60dd58f3c4b1f4e8a4953 | fbd15f601042ef4044bb7689c96caf01918d1e5f509fb6d0909bcfa77011197e | 0 (0 / 0) |
| F4 each NFD first code point followed by each mark | 1205000 | 79988 | 1125012 | efa246ff089216193048663f27fb972fac12f4035d22db684d80f5ed890a5729 | 735683ce56d7162bf6703b25ebe98668045f483968b196df8f6ac1d218f0e5c7 | 0 (0 / 0) |
| F5 `a` followed by each ordered pair of marks | 929296 | 104832 | 824464 | 089aa26a506fcfbda991fd87c18468d9215fc61854c930753bca152b548daaeb | 1eed7fae6ea48626f21b338aa11219c9548a7b5330a0e007be018cdc4abe3722 | 0 (0 / 0) |
| F6 every BMP code unit on both sides of `x` | 65536 | 3446 | 62090 | c309f82766b44b1f36ab0d17302f107abab372381fb6222fec8dc27b0197e03c | 732ce6c1094f9f2d672a28e9f6917e7580c08c02cf5428081210331b062d7956 | 0 (0 / 0) |
| F7 every scalar value in the PD1 (both separators), PD2, PD3, and PD4 (local part, domain, noreply) positions, through the finding functions | 1112064 | 814822 | 297242 | 31c1139f787358edb49b249f64eb6c0132d67178c0282fed47e8c7dc7e8cf53c | 764f093cfc86698115cb922f4c21e98a5657ba9c84fc5cab543cc291118fd419 | 0 (0 / 0) |

- Errors: 0 caught exceptions in every runtime and family. The F2 output equals its input because NFC is skipped and lowering keeps `a` and U+0308.
- Result: TOTAL_MISMATCH 0, so there are zero mismatches between any two runtimes in every family, inside and outside the skip rule. PASS.
- The inputs, outputs, and scripts stay in SCRATCH (`SCRATCH/issue-1272-r2-sweep-out/`) and are not committed.
