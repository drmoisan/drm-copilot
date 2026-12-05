# Preflight Fixes (Round Two)

Timestamp: 2026-12-04T12-03
Plan: .dev/active/1272-privacy-followups/plan.2026-12-04T06-32.md
Signal: PREFLIGHT: ALL CLEAR
Prior record: .dev/active/1272-privacy-followups/evidence/other/preflight-fixes.2026-12-04T11-51.md (unchanged)

Each entry is a trivial defect fixed in place in task text. No task was added, removed, or reordered.

1. [P3-T6] | stale expected-set citation | The merge-base diff of the branch already holds the promotion record `.dev/potential/promoted/2026-12-04-privacy-followups.md`, added by the promotion commit and outside `<FEATURE>`. The expected scope set now names that record, so the scope row does not report a planned lifecycle file as out of scope.
2. [P3-T6] | literal-formatting (porcelain collapses untracked directories) | `git status --porcelain` lists an untracked directory as one `?? <dir>/` entry, whose full text cannot be read. Input source (b) now uses `git status --porcelain --untracked-files=all`, which lists each untracked file.
3. [P3-T6] | listing inconsistent with the cited function | `Find-PushDownPrivacyFinding` reports PD4 only for a match that the noreply allow rule does not accept, but the match listing enumerated every `Regex.Matches` result, so a noreply address on a line that also holds a reported address would be counted as non-synthetic. The listing now skips a PD4 match that `Test-PushDownPrivacyNoreplyAddress` accepts, as the finding function does.
4. [P3-T6] | ambiguous criterion identifiers | spec.md numbers no criterion. AC-n is now defined as the n-th checkbox under `## Acceptance Criteria` of the spec, and the seven-checked count is scoped to that section (the spec holds other checked boxes under `Impact / Severity` and `## Test Strategy`).
5. [P3-T7] | tool-route citation | The self-review read templates from `.dev/templates/policy_audit/`; the contract requires resolving them only through `resolve_policy_audit_template_asset` with the selectors `template`, `code-review-template`, and `feature-audit-template`, recording the selector names and never a returned path. The task text now states that route.

Satisfiability check of the revised [P3-T6] scan (SCRATCH prototype, no repository file changed by it): importing `scripts/ci/PushDownPrivacyScan.psm1`, parsing `config/push-down-privacy-patterns.json` with `ConvertFrom-PushDownPrivacyPatternText`, selecting PD1 to PD4, and applying the derivation to the current branch (merge base of `origin/main` and `HEAD` against the working tree, evidence excluded) gave 4 files, 344 added lines, 0 untracked files, 0 matches, and 0 non-synthetic matches. `Find-PushDownPrivacyFinding` returns its array with a unary comma, so a caller that wraps it in `@()` receives a nested array; the prototype calls it unwrapped.

Observations recorded without a change: a PD1 match ends one character after the `Users` segment, so the `example` segment clause cannot classify a PD1 match as synthetic, and the `<` clause matches no PD1 to PD4 match because every pattern requires an alphanumeric first character there. Neither affects satisfiability, because no planned addition contains PD1 to PD4 text ([P2-T2] excludes it from the corpus) and any PD1 match in added lines is correctly reported.

Round-one fixes re-checked against the revised plan: entries 1 to 8 of the prior record remain present and consistent ([P0-T1], [P3-T1], [P1-T1], [P1-T2], [P1-T3], [P2-T1], [P2-T3], [P2-T4]).

Validation: `scripts/dev_tools/validate_orchestration_artifacts.py` `plan` subcommand (branch-current, module form) exit 0 before and after the fixes; 20 canonical tasks; 74 physical lines.
