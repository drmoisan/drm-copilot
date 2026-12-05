# Lowercase Data Generation (R1 P1-T4)

Timestamp: 2026-12-05T06-00
Plan: remediation-plan.2026-12-05T04-34.md
Command: sh SCRATCH/issue-1272-r1-generate.sh 3 (in extensions/drm-copilot: npx esbuild src/tools/generate-privacy-lowercase-data.ts --bundle --platform=node --format=cjs --log-level=warning --outfile=out/tools/generate-privacy-lowercase-data.js; then node out/tools/generate-privacy-lowercase-data.js three times, with sha256sum of src/lib/push-down/push-down-privacy-lowercase.json after each run)
EXIT_CODE: 0
Output Summary:
- Route: RD4 generator route; the entry is bundled with esbuild to out/tools/ (ignored by git and excluded from the VSIX by out/tools/**) and run with node. No package script was added.
- Runtime reported: Node v26.13.0, process.versions.unicode 17.0 (equal to the pinned PRIVACY_LOWERCASE_UNICODE_VERSION, so the generator wrote the file).
- Bundle: exit 0.
- Run 1: exit 0; SHA-256 d51caa87cdcca02b9be90ebeed97deac789d75f02fff847ad024fc10f9a84b46.
- Run 2: exit 0; SHA-256 d51caa87cdcca02b9be90ebeed97deac789d75f02fff847ad024fc10f9a84b46 (identical to run 1).
- Run 3 (regeneration check over the written file): exit 0; SHA-256 d51caa87cdcca02b9be90ebeed97deac789d75f02fff847ad024fc10f9a84b46, equal to the run 1 hash. The file is untracked, so git status --porcelain cannot show a content change; the hash comparison is the regeneration proof.
- Data facts: schema_version 1; unicode_version 17.0; generator extensions/drm-copilot/src/tools/generate-privacy-lowercase-data.ts; mapping count 1461; 1C89 maps to 1C8A; 10D50 maps to 10D70; no 0130 key; 0 keys at or below 007F; 0 non-ASCII lines; 1469 lines.
- git status --porcelain after the runs: the only new path of this task is extensions/drm-copilot/src/lib/push-down/push-down-privacy-lowercase.json (plus this evidence file once written); out/tools/ is ignored. The other listed paths are the earlier tasks of this cycle.
