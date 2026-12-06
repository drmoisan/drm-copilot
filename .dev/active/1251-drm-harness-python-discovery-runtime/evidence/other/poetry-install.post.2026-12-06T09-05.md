# Poetry Install (post-change, P1-T7)

Timestamp: 2026-12-06T09-04
Command: env -u VIRTUAL_ENV poetry install; env -u VIRTUAL_ENV poetry sync; env -u VIRTUAL_ENV poetry run python SCRATCH/issue-1251-metadata.py; env -u VIRTUAL_ENV poetry run dev.discovery.init --help
EXIT_CODE: 0
Output Summary: environment path confirmed inside this worktree (.venv) before each Poetry command. `poetry install` exit 0 ("Installing the current project: drm-harness (0.1.1)"), but it left the stale `drm-copilot` and `drm-copilot-discovery` distributions (both pointing at this worktree) installed beside the new ones, so the first metadata read still listed old console-script entries. `poetry sync --dry-run` showed exactly those 2 removals, and `poetry sync` (exit 0) removed them (recorded as executor decision ED-11). Final checks, all hold: installed metadata `drm-harness-discovery` 2.0.0 exists; console script `dev.discovery.init` targets `drm_harness_discovery.cli:main_init` (from `drm-harness` and `drm-harness-discovery`, no other entry); `importlib.util.find_spec("drm_copilot_discovery")` is None; old distribution metadata absent; `dev.discovery.init --help` exit 0 ("Usage: dev.discovery.init [options]"). git status --porcelain empty (no tracked change).
Written: 2026-12-06T09-05
