# Task Check [P1-T1]

Timestamp: 2026-12-06T06-00
Command: see the command list below
EXIT_CODE: 0
Output Summary: format 0 differing files, analyzer 0 findings on the changed PowerShell files; Pester selection 133 passed, 0 failed; pytest selection 16 passed; quality-tiers check OK (41 entries); committed-mapping check 38 rows PASS.

Changed files:
- scripts/product-rename/ProductRename.Mapping.psm1 (new)
- scripts/product-rename/rename-mapping.json (new)
- tests/scripts/product-rename/ProductRename.Mapping.Tests.ps1 (new)
- tests/scripts/product-rename/ProductRename.SpecTables.ps1 (new)
- quality-tiers.yml (T4 entry `scripts/product-rename`)

Selection and rule:
- Pester: the mirrored test file of the new module, `tests/scripts/product-rename/ProductRename.Mapping.Tests.ps1` (it dot-sources the support file and reads `rename-mapping.json`).
- pytest: `tests/scripts/dev_tools/test_quality_tiers_contract_classification.py`, the contract test that reads `quality-tiers.yml`.

Commands:
1. sh SCRATCH/issue-1250-static.sh (in-memory `Invoke-Formatter` comparison and `Invoke-ScriptAnalyzer` with `scripts/powershell/PoshQC/settings/pssa.settings.psd1`) over the three PowerShell files: EXIT_CODE 0; 0 differing files; 0 findings. The first combined pass reported 7 findings (3 PSUseShouldProcessForStateChangingFunctions on pure New-* builders, 2 PSUseOutputTypeCorrectly, 2 PSUseDeclaredVarsMoreThanAssignments on discovery variables); they were fixed (suppression with justification on the pure builders, OutputType declared, discovery variables script-scoped) and the per-file re-run is clean. One combined re-run ended with a transient analyzer NullReferenceException and was stopped; each file was then analyzed separately with 0 findings.
2. sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/product-rename/ProductRename.Mapping.Tests.ps1: EXIT_CODE 0; 133 passed, 0 failed (the first run failed 25 cases on a strict-mode `Count` access of a single regex match; fixed in the module and re-run).
3. env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest tests/scripts/dev_tools/test_quality_tiers_contract_classification.py: EXIT_CODE 0; 16 passed.
4. env -u VIRTUAL_ENV poetry run python -m scripts.dev_tools.check_quality_tiers (new files staged): EXIT_CODE 0; `quality-tiers: OK (41 entries, 41 discovered projects)`.
5. sh SCRATCH/issue-1250-committed-check.sh mapping (TG-D18): EXIT_CODE 0; evidence/other/committed-mapping-check.2026-12-06T06-00.md, 38 rows, all PASS.
