# NFC Skip Data Generation (R2 P1-T5)

Timestamp: 2026-12-05T08-38
Plan: remediation-plan.2026-12-05T07-21.md
Command: sh SCRATCH/issue-1272-r2-generate.sh 2 (in extensions/drm-copilot: npx esbuild src/tools/generate-privacy-lowercase-data.ts --bundle --platform=node --format=cjs --outfile=out/tools/generate-privacy-lowercase-data.js; then node out/tools/generate-privacy-lowercase-data.js SCRATCH/issue-1272-r2-dl-age/DerivedAge.txt, twice; node SCRATCH/issue-1272-r2-nfc-facts.cjs over the output); then sh SCRATCH/issue-1272-r2-generate.sh 1 as the regeneration check; sh SCRATCH/issue-1272-r2-root-format-check.sh over both data files
EXIT_CODE: 0
Output Summary:
- Route: RD4 generator route; runtime Node v26.13.0, Unicode 17.0, ICU 78.3. Age source SHA-256 f8ecdf768bdc210f201abd271d9bc587825618a86a7046a8146cc816393f1998, equal to the value recorded by P1-T1 (nfc-baseline-probe.R2.2026-12-05T08-12.md). B = 14.0.
- Run 1: bundle exit 0, run exit 0; lowercase SHA-256 d51caa87cdcca02b9be90ebeed97deac789d75f02fff847ad024fc10f9a84b46; NFC skip SHA-256 4224d0813ec1dcd00674f2b023e92e6349a32b04f19b22480baefaffc6684677.
- Run 2: run exit 0; the same two hashes.
- Regeneration check run (new bundle, exit 0; run exit 0): the same two hashes.
- push-down-privacy-lowercase.json: SHA-256 equal to the cycle 1 hash; absent from `git status --porcelain` (unmodified).
- push-down-privacy-nfc-skip.json (new, 759 lines, 0 non-ASCII lines): keys schema_version, description, unicode_version, baseline_unicode_version, generator, age_source, age_source_sha256, ranges; schema_version 1, unicode_version 17.0, baseline_unicode_version 14.0, age_source DerivedAge-17.0.0.txt, age_source_sha256 equal to the P1-T1 hash; 748 ranges covering 814822 code points; 0 ranges touching U+D800 to U+DFFF.
- Inclusions present: U+105C9, U+105D2, U+16D67, U+16D68, U+0897, U+0378, U+FFFE. Exclusions absent: U+0041, U+0061, U+00E4, U+0308, U+0323. The B-witness code points U+11935, U+11930, U+11938, U+0898, U+1AC1, and U+1EA1 are outside the ranges, so NFC applies to the witness vectors.
- Root Prettier check of both data files: exit 0.
- New paths of the task in `git status --porcelain`: extensions/drm-copilot/src/lib/push-down/push-down-privacy-nfc-skip.json and this evidence file (the module and test files listed beside them were added by P1-T3).
