# Repository Gate File-Set Decision (P1-T2)

Timestamp: 2026-12-04T12-46
Command: Edit of the .DESCRIPTION comment of tests/scripts/ci/PushDownPrivacy.RepoGate.Tests.ps1; checks below
EXIT_CODE: 0
Output Summary:
- Decision: correct the comment; do not change the gate code.
- Source: .dev/active/1270-push-down-privacy-leaks/spec.md, `#### Data flow and validation changes`, repository-gate bullet: the gate "enumerates every file under the five payload roots".
- Unchanged code: Get-PushDownPrivacyFileList in scripts/ci/PushDownPrivacyScan.psm1 (Get-ChildItem -Force over each payload root; dot-entries included).
- New comment text states that the gate reads every file on disk under the payload roots, untracked and ignored files included, and that in a CI checkout that file set equals the tracked set.
- Not edited (history): the matching phrases in the 1270 spec `## Risks & Mitigations` and the 1270 plan `## Pre-Mortem`.

Command: git -C <worktree> grep -c -F 'tracked files only' -- tests/scripts/ci/PushDownPrivacy.RepoGate.Tests.ps1
EXIT_CODE: 1
Output Summary:
- No match.

Command: git -C <worktree> grep -c -F 'every file on disk' -- tests/scripts/ci/PushDownPrivacy.RepoGate.Tests.ps1
EXIT_CODE: 0
Output Summary:
- 1 match (the literal sits on one line).

Command: git -C <worktree> diff --ignore-all-space MB -- tests/scripts/ci/PushDownPrivacy.RepoGate.Tests.ps1 (MB = git merge-base origin/main HEAD; compared with the working tree)
EXIT_CODE: 0
Output Summary:
- One hunk inside the comment-based help block (between `<#` and `#>`): 2 lines removed, 4 lines added, all comment text. No executable line changed.
