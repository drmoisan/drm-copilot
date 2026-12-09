# Remediation Static Baseline - Shell [P0-T4]

Timestamp: 2026-12-06T22-21
Command: sh SCRATCH/issue-1257-cycle1-static-other.sh (shfmt -d .devcontainer/post-create.sh; shellcheck .devcontainer/post-create.sh)
EXIT_CODE: 1
Output Summary: Both tools are present on the host (shfmt v3.14.1, ShellCheck 0.11.0), so no tool absence is recorded. shfmt -d exit 0 with 0 diff lines. shellcheck exit 1 with 1 finding: SC1091 (info) on the `source "$WORKSPACE_DIR/.devcontainer/lib/workspace.sh"` line ("Not following: .devcontainer/lib/workspace.sh was not specified as input"). The finding is pre-existing on the unchanged tree. `.devcontainer/` is outside the discovery roots of `scripts/bash/shell-qc.sh`, so CI's shell-qc check does not lint this file.

| Tool | Exit code | Diff or finding count |
| --- | --- | --- |
| shfmt -d | 0 | 0 diff lines |
| shellcheck | 1 | 1 (SC1091, info) |
