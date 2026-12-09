# Marker Commits [P3-T2]

Timestamp: 2026-12-06T21-20
Command: git add -- scripts/product-rename/enforced/residual.json; git commit; git add -- scripts/product-rename/enforced/full.json; git commit; git diff --name-status HEAD~1 HEAD after each commit; git status --porcelain
EXIT_CODE: 0
Output Summary: Two commits, each adding only its marker. Residual marker commit 4611189157be7bddabc6e95e961011b120351ff7 (`A scripts/product-rename/enforced/residual.json`, content `{ "schema_version": 1, "surface": "residual" }`). Full-enforcement marker commit 2b7ea5334beb1011f1f210e6e640fb49c537d7b7 (`A scripts/product-rename/enforced/full.json`, content `{ "schema_version": 1, "surface": "full" }`, no `exclude`). Neither commit lists a workflow or shared guard file. `git status --porcelain` empty after each commit. Both follow the P3-T1 zero-change run commit c535135cf.
