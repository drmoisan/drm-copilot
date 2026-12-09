# Code Review: drm-harness rename runbook (#1255)

**Review Date:** 2026-12-06
**Reviewer:** feature-review agent
**Feature Folder:** `.dev/active/1255-drm-harness-rename-runbook`
**Feature Folder Selection Rule:** supplied by the caller and matching the issue number
**Base Branch:** `origin/epic/drm-harness-rename-integration` (merge base `a32688eb8b176b651635ff7989016ea2827de470`)
**Head Branch:** `feature/drm-harness-rename-runbook-1255` (head `7c8b22d7fbd1d029d4e97626201a17c4cd123c02`)
**Review Type:** Initial review

---

## Executive Summary

The branch adds one Markdown runbook, `docs/drm-harness-rename-runbook.md` (261 lines), plus feature-folder evidence and acceptance-criteria and plan checkbox updates. The runbook has the structure the spec prescribes: purpose and placeholder legend, ordering table, Stages 0 to 5 each with Steps, Verify, and Rollback, a fact table, verified facts, six labeled unverified items, troubleshooting, and references. No code is changed.

**What changed:**
A new owner-run procedure for the post-merge rename, with a per-stage verify and rollback, a fact table that labels each statement as verified locally, documented, or unknown, and an unverified-items section naming the safe action beside each item (9.2, 9.3, 9.4, 9.5, 9.7, 9.8).

**Top 3 risks:**
1. Two criteria are pending integration (the exclusion-list entry, checked at fan-in; docs-validation CI on the integration PR). They are recorded as pending, not failed.
2. Stage 5 step 2 reuses the `<repo-root>` placeholder to describe the stale old-path table, which can read ambiguously (see Findings Table).
3. The runbook names the old repository, extension, package, and tool prefix by design; without the exclusion entry the rename tool or guard would rewrite or flag it. The entry is owned by another child and checked at fan-in.

**PR readiness recommendation:** **Go** for merge into the integration branch. There are no blocking findings.

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Info | `docs/drm-harness-rename-runbook.md` | Stage 5 Steps, step 2 | The stale-table description reuses `<repo-root>` for the old path: "tables for the old paths, which have the form `[projects.'<repo-root>']` with the old path as the key". The placeholder legend defines `<repo-root>` as the main clone folder, so the sentence mixes old and new meaning. Remediability: autonomous. Finding-Scope: contained. | Optional wording edit at the owner's discretion: name the old clone path directly. | Step 1 of the same stage already shows the new-path table form; the sentence stays understandable but is imprecise. Non-blocking. | Runbook line 168 |
| Info | `docs/drm-harness-rename-runbook.md` | Placeholder Legend | The legend adds `<new-url>` and `<name>` to the six placeholders listed in the spec's "Common to all stages" paragraph. Remediability: autonomous. Finding-Scope: contained. | Accept. | Both are defined in the legend, neither is a host path or user name, and the host-path check allows eight tokens (`evidence/other/preflight-fixes.2026-11-29T02-58.md`). Spec AC 2 concerns absence of host paths and user names. | Runbook lines 21-32; `evidence/other/pattern-controls.2026-12-06T05-24.md` |
| Info | `docs/drm-harness-rename-runbook.md` | Placeholder Legend | `<user>` is defined but not used in the body of the runbook. Remediability: autonomous. Finding-Scope: contained. | Accept; the spec lists `<user>` as an allowed placeholder. | An unused legend entry causes no defect. | Runbook line 28 (single occurrence) |
| Info | `docs/drm-harness-rename-runbook.md` | Stage 1 and Stage 2 text | The extension identifier forms `DanMoisan.drm-copilot` and `DanMoisan.drm-harness` and the scope `@danmoisan/` contain the publisher and scope names. Remediability: autonomous. Finding-Scope: contained. | Accept. | These are public Marketplace and npm identifiers that the spec requires the runbook to name; no filesystem path or account directory appears. | `spec.md` Deliverable section; independent search of the runbook |
| Info | `.dev/active/1255-drm-harness-rename-runbook/evidence/other/deviation-stamp.2026-12-06T05-24.md` | whole file | One evidence filename stamp (05-28 on a file written before the 05-24 clock read) was composed instead of read from the clock. Remediability: autonomous. Finding-Scope: contained. | None; evidence is append-only and the file is disclosed, not renamed. | Content is accurate and the deviation is recorded. | Deviation record; `evidence/regression-testing/check-scripts-fail-before.2026-12-06T05-28.md` |
| Info | `.dev/active/1255-drm-harness-rename-runbook/spec.md` | `## Definition of Done` | The seven Definition of Done checkboxes remain unchecked. Remediability: autonomous. Finding-Scope: contained. | None for this review; the Definition of Done is not the acceptance-criteria source and the review does not rewrite author-owned items. | `## Acceptance Criteria` carries the authoritative checkboxes: five checked, two pending integration. | `spec.md` lines 110-118 |

No Warning rows: the only file in the diff with a long length is Markdown, which is exempt, and it holds 261 lines. No file with a covered extension is in the diff.

No findings of Blocker or Major severity.

---

## Implementation Audit

### Documentation implementation audit

#### What changed well

- Stages follow the spec order and each stage carries `Steps`, `Verify`, and `Rollback` headings (`Stage 0 Steps` through `Stage 5 Rollback`).
- Stage 0 makes publication of the npm package and the Marketplace extension a gate and states the rationale (the renamed `.mcp.json` runs `npx -y @danmoisan/drm-harness-mcp`).
- Stage 1 installs and verifies the new extension before uninstalling the old one, and states that running both extensions is the failure case.
- Stage 2 states the redirect behavior including the two non-redirected cases, warns against creating a repository under the old name, runs `git remote set-url origin <new-url>` once per clone, and includes the search for other repositories that reference the old name.
- Stage 3 uses `git worktree repair` with explicit paths, a dry-run prune before any prune, reinstall of dependencies, and names the `TARGET_WORKTREE_NOT_DERIVABLE` symptom.
- Stage 4 derives directory names by the documented rule instead of hard-coding, lists the projects directory, moves with `Move-Item -LiteralPath`, and states merge-by-hand with no deletion when `<encoded-new>` exists.
- Stage 5 adds trust entries and states that nothing path-keyed needs moving for Codex memories and sessions.
- Each stage's rollback is concrete and matches the ordering table's "Reversible by" column.
- The fact table has 18 rows, each with one status; the six verified-locally rows state host listing or file reads on 2026-11-29 with Claude Code 2.1.332, and documented rows name the documentation page. The four unknown rows state the runbook behavior.

#### API and safety notes

- The runbook instructs backups (project directory and `config.toml`) before any move, and keeps them until Stage 5 Verify passes.
- Transcripts are not edited; the Unknown rows state the assumption and the safe behavior.
- The `code` command-line install and uninstall route is labeled unverified, as the spec requires.

#### Error handling and logging

- Troubleshooting covers duplicate extension, unpublished package, stale worktree registration, pre-existing `<encoded-new>`, MCP server failed, and trust prompt, each with symptom and action in neutral language.

---

## Test Quality Audit

No test is added. The verification artifacts are four text-check scripts and a fail-before record.

### Reviewed test and QA artifacts

- `evidence/regression-testing/check-scripts-fail-before.2026-12-06T05-28.md` — the four scripts exited 1 against the absent runbook, so they discriminate.
- `evidence/other/pattern-controls.2026-12-06T05-24.md` — each pattern paired with a positive control; the drive-letter pattern returns 0 for an `https` URL line.
- `evidence/qa-gates/final-qc-static.2026-12-06T05-28.md` — four scripts, exit 0 and 0 findings each, on the final runbook.
- `evidence/other/tone-review.2026-12-06T05-26.md` — read-through of the runbook, spec, and user story against the tonality rule.

### Quality assessment prompts

- **Determinism:** the checks are text searches over a fixed file.
- **Diagnostics:** the fail-before record shows the scripts fail on a missing runbook.

---

## Security / Correctness Checks

| Check | Status | Evidence |
|---|---|---|
| No secrets in the runbook | ✅ PASS | Read in full; no credential, token, or key. |
| No unsafe command construction | ✅ PASS | Quoted commands are owner-run; `Move-Item` uses `-LiteralPath`; the prune runs as a dry run first. |
| Input validation at boundaries | ✅ PASS | Stage 4 derives names by rule and lists the directory before moving. |
| Error handling remains explicit | ✅ PASS | Each stage has a Rollback; Troubleshooting has symptom and action pairs. |
| Configuration / path handling is safe | ✅ PASS | Independent search of the runbook for drive-letter patterns, `/Users/`, and `/home/` found no host path; only placeholders appear. Evidence files hold relative paths only. All evidence files are additions; none is modified or removed, so append-only holds. |

---

## Research Log

No external research was required. Evidence came from the branch diff against the merge base, the runbook, `spec.md`, `user-story.md`, and the evidence files under the feature folder. The research record `research/2026-11-29T02-40-drm-harness-rename-runbook-research.md` was not re-derived; the spec cites it as the source of the unverified items.

---

## Verdict

The runbook is complete against the spec's stage list, carries a verify and a rollback for every stage, labels every fact and every unverified item, and contains no host path. Only Info findings are present. Two integration-dependent criteria remain pending by design.

This conclusion matches the Findings Table: only Info rows are present.
