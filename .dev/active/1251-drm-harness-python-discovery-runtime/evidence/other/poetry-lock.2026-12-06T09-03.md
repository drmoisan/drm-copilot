# Poetry Lock (P1-T6)

Timestamp: 2026-12-06T09-02
Command: env -u VIRTUAL_ENV poetry lock (no --regenerate); env -u VIRTUAL_ENV poetry check --lock; git diff -U0 <merge base of origin/epic/drm-harness-rename-integration and HEAD> -- poetry.lock (from SCRATCH/issue-1251-lockdiff.sh)
EXIT_CODE: 0
Output Summary: environment path confirmed inside this worktree before the run; Poetry 2.5.1 (the version CI pins in `.github/workflows/_quality-checks.yml`). `poetry lock` exit 0 ("Writing lock file"); `poetry check --lock` exit 0 (only deprecation warnings about [tool.poetry.*] keys). The name line reads `name = "drm-harness-discovery"`.
Written: 2026-12-06T09-03

## Lock diff classification

Changed lines in the allowed classes:
- `name = "drm-copilot-discovery"` -> `name = "drm-harness-discovery"`
- `python-versions = ">=3.10,<4.0"` -> `python-versions = ">=3.11,<4.0"` (the package entry; anticipated by the spec)
- `content-hash` (new hash)

Changed lines outside the allowed classes (12 added or removed lines), all produced by Poetry itself, none a dependency version change:
- the generated-by header line: Poetry 2.3.2 -> Poetry 2.5.1 (the existing lock was last written by an older Poetry);
- marker-list order of the `numpy` (2 entries) and `typing-extensions` (1 entry) constraint lists, same entries;
- equivalent constraint spelling: `protobuf = ">=3.19.6,<4.24.0 || >4.24.0"` -> `">=3.19.6,!=4.24.0"`, and the `gast` constraint `|| >` chain -> `!=` list.

No `version =` line of any locked package changed. Result for the P1-T6 acceptance line-prefix rule: not met literally (12 serialization lines from the Poetry version change); recorded as deviation ED-9 in the executor decisions, and spec criterion S5 is left unchecked for this reason. User-story criterion U5 (lock changed only by Poetry, `poetry check --lock` passes) holds.
