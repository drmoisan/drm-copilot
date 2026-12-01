# Remediation Inputs (Issue #1248), feature review 2026-11-29T06-30

Review-Verdict: REMEDIATION_REQUIRED
Remediation-Path: light
Remediation-Mode: light

**Entry timestamp:** 2026-11-29T06-30
**Feature folder:** `.dev/active/1248-additive-memory-index-conflict-resolver`
**Base branch:** `main` (merge base `839a6b2066485d419a3c3be507712f0914bbede3`)
**Head reviewed:** `bfd11869bcce7ab5e32e3f74ccda88bd46f1b627` on `feature/additive-memory-index-conflict-resolver-1248` (pull request #1258)
**Work mode:** `full-feature`; AC sources are `spec.md` and `user-story.md` (100 of 100 met as written)
**Finding count:** 1 (autonomous: 1)
**Audit artifacts:**
- `.dev/active/1248-additive-memory-index-conflict-resolver/policy-audit.2026-11-29T06-30.md`
- `.dev/active/1248-additive-memory-index-conflict-resolver/code-review.2026-11-29T06-30.md`
- `.dev/active/1248-additive-memory-index-conflict-resolver/feature-audit.2026-11-29T06-30.md`

## Findings

### F1 - Cleanup additive index pass does not handle an empty cherry-pick

Severity: Blocking
Remediability: autonomous
Remediability-Evidence: The fix is one added sentence in a hand-edited skill on this branch, its byte-identical bundle copy, and one wiring-test pin; no external system, CI result, or owner decision is needed.
Finding-Scope: contained

Files: `.claude/skills/cleanup-merged-worktrees/SKILL.md` (`## End-to-End Workflow`, step 3, paragraph "Additive index pass (issue #1248)"), the bundle copy `extensions/drm-copilot/resources/claude-customizations/.claude/skills/cleanup-merged-worktrees/SKILL.md`, and the test `extensions/drm-copilot/test/packaging/additive-index-wiring.test.ts`.

Current state: after a resolver result with empty `refused` and `untouched` and no unmerged path, the paragraph runs `git -c core.editor=true -C <consolidation root> cherry-pick --continue` and then cherry-picks the branch's `SKIPPED-BRANCH` commits. When every theirs-added line was dropped as a duplicate, the staged index equals `HEAD`, `cherry-pick --continue` exits 1 ("The previous cherry-pick is now empty"), and the cherry-pick stays in progress, so the next cherry-pick fails. The reviewer reproduced this with the bundled branch resolver: a cherry-pick add/add of `MEMORY.md` returned `resolved` with `added_from_theirs: 0` and `duplicates_dropped: 1`, and `cherry-pick --continue` exited 1. In the same state `git diff --cached --quiet HEAD` exited 0 and `git cherry-pick --skip` exited 0 and ended the cherry-pick.

Fix:
1. In the paragraph, after the `cherry-pick --continue` sentence, state: when `cherry-pick --continue` exits non-zero and `git -C <consolidation root> diff --cached --quiet HEAD` exits 0 (the union added nothing), the session runs `git -C <consolidation root> cherry-pick --skip`, treats the commit as equivalent, and continues with the `SKIPPED-BRANCH` commits; any other non-zero exit runs `git -C <consolidation root> cherry-pick --abort` and keeps the `CONFLICT` record.
2. Copy the edited skill to the bundle path byte-identically.
3. Add one assertion to the AC-49 case of `additive-index-wiring.test.ts` that the paragraph names `cherry-pick --skip` and `diff --cached --quiet HEAD`.

Verification: `additive-index-wiring.test.ts`, `tests/scripts/claude-hooks/cleanup-merged-worktrees.SkillText.Tests.ps1`, and `tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py` pass through the launcher; Prettier, ESLint, and `tsc -p tsconfig.jest.json --noEmit` report 0 findings for the edited test; `Invoke-HarnessGeneration.ps1 -Check` reports no drift; the two skill copies have one git blob id.

## Light Fix Tasks

- [x] [P0-T1] F1: in `.claude/skills/cleanup-merged-worktrees/SKILL.md` step 3 "Additive index pass (issue #1248)", add the empty cherry-pick handling (`diff --cached --quiet HEAD` exit 0 leads to `cherry-pick --skip` and continuation; any other non-zero `--continue` exit leads to `cherry-pick --abort` and the kept `CONFLICT` record), copy it byte-identically to `extensions/drm-copilot/resources/claude-customizations/.claude/skills/cleanup-merged-worktrees/SKILL.md`, and pin the new sentence in `extensions/drm-copilot/test/packaging/additive-index-wiring.test.ts`.

## Non-blocking notes

- The cleanup skill `allowed-tools` does not pre-approve the `git -C <root> cherry-pick` and `git -C <root> diff` forms the pass uses; each prompts for permission. Optional in the same commit.
- `additive-index-handlers.ts` parses its input with `resolvePushDownIntegrationToolInput`; a shared `workspace_root`-only parser would remove the cross-feature coupling. Optional.

## Do not do

- Do not change any acceptance criterion text, the resolver library, the MCP or command surfaces, or the other wiring skills.
- Do not lower any coverage threshold or add a coverage exclusion.
- Do not edit the frozen epic surfaces (`.claude/skills/epic-orchestrate/SKILL.md`, `.claude/agents/epic-orchestrator.md`) or the committed `config/blast-radius.json` copies.
- Do not add Python or PowerShell files; do not hand-edit a generated file.
- Do not use serial, single-process, shuffled, or reversed test runs.
- Write evidence only under `.dev/active/1248-additive-memory-index-conflict-resolver/evidence/<kind>/`, append-only, with clock-read timestamps and no absolute paths.
