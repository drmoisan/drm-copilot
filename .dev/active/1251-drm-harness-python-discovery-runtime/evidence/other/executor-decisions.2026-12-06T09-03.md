# Executor Decisions (addendum)

Timestamp: 2026-12-06T09-03
Plan: .dev/active/1251-drm-harness-python-discovery-runtime/plan.2026-11-28T21-23.md
Output Summary: additional decisions recorded after the first executor-decisions file (append-only; the earlier file is unchanged).

## Decisions

- ED-9 (poetry.lock serialization): `poetry lock` with the pinned Poetry 2.5.1 (the version CI installs) rewrote the generated-by header (from 2.3.2), reordered two marker lists, and respelled two equivalent constraints, in addition to the name, `python-versions`, and `content-hash` lines. No package version changed. Recommended option chosen: keep the lock as Poetry 2.5.1 writes it, because running an older Poetry would diverge from the repository toolchain and CI, and a hand edit of the lock is prohibited. The P1-T6 line-prefix acceptance is not met literally; spec criterion S5 stays unchecked and is reported as outstanding. This is not a halt condition of the plan (P1-T3 (c) was the fail-closed lock rule, and it passed).
- ED-10 (root project name): the python surface owns the root `pyproject.toml`, so the full mapping renamed the root project `name` from `drm-copilot` to `drm-harness` and the related pyright `exclude` entry. This is tool output within the surface, listed in the apply report, not a hand edit.
- ED-11 (stale distributions after the rename): `poetry install` does not remove installed distributions that the lock no longer names, so the renamed root project (`drm-copilot`) and package (`drm-copilot-discovery`) stayed installed in this worktree's `.venv` with old console-script entries. `env -u VIRTUAL_ENV poetry sync` removed exactly those two (dry run first); only the worktree's own environment was touched. P1-T7 checks were read after the sync.
