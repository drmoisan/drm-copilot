# privacy-followups (Issue #1272)

- Date captured: 2026-12-04
- Author: repository owner
- Status: Promoted -> .dev/active/1272-privacy-followups/ (Issue #1272)

> Automation note: Keep the section headings below unchanged; the promotion tooling maps each of them into the GitHub bug issue template.

- Issue: #1272
- Issue URL: https://github.com/drmoisan/drm-copilot/issues/1272
- Last Updated: 2026-12-04
- Work Mode: full-bug

## Summary

Three follow-ups left by #1270 (PR #1271): tracked debug and test-output files that hold home-directory paths, a test comment that misstates what the repository privacy gate scans, and a difference between the TypeScript and PowerShell privacy guards in how they compare the git user name.

## Environment

- OS/version: any.
- Python version: not applicable.
- Command/flags used: `scripts/ci/PushDownPrivacyScan.psm1`, `extensions/drm-copilot/src/lib/push-down/push-down-privacy-guard.ts`.
- Data source or fixture: the repository tree at main `19da8dc70`.

## Steps to Reproduce

1. `git ls-files testResults.xml virtual/` lists 17 tracked files: a root Pester NUnit output and 16 files under `virtual/` (`apply-artifacts-debug/`, `debug-artifacts/`, `debug-artifacts-2/`, `debug-artifacts-3/`).
2. Read the header comment of `tests/scripts/ci/PushDownPrivacy.RepoGate.Tests.ps1` and compare it with `Get-PushDownPrivacyFileList` in `scripts/ci/PushDownPrivacyScan.psm1`.
3. Compare the git-user-name match in the two guards.

## Expected Behavior

1. No tracked file holds an absolute home-directory path; generated debug and test-output files are not tracked and are ignored.
2. The test comment describes the file set the gate actually scans.
3. Both guards report the same PD5 (git user name) result for the same text and name, including non-ASCII names.

## Actual Behavior

1. `testResults.xml` and the `virtual/` debug outputs are tracked and contain home-directory paths. No production file, test, script, or config references them; only historical `.dev/` records mention them, and those records are append-only evidence that must not be edited.
2. The comment says the gate "reads tracked files only", while the gate enumerates every file on disk under the payload roots.
3. The TypeScript guard trims and lower-cases with `toLowerCase()` and uses `includes`; the PowerShell guard trims and uses `IndexOf(..., OrdinalIgnoreCase)`. Case folding and possibly trimming differ for some non-ASCII characters, so the guards can disagree.

## Logs / Screenshots

- [ ] Attached minimal logs or screenshot
- Snippet: not attached.

## Impact / Severity

- [ ] Blocker
- [ ] High
- [x] Medium
- [ ] Low

## Suspected Cause / Notes

- Item 1: remove the 17 files from the tree with `git rm` and add `.gitignore` entries so they are not re-added (`/testResults.xml`, `/virtual/`). Check first that no tool writes there by design; if one does, keep the ignore entry and leave the tool. Git history still contains the old blobs; rewriting history is out of scope.
- Item 2: correct the comment, or make the gate scan tracked files only if that is the intended contract; choose the option that matches the CI design recorded in `.dev/active/1270-push-down-privacy-leaks/`.
- Item 3: define one normalization (for example Unicode NFC plus invariant case folding, with the same trim set) in both guards, add the rule to `config/push-down-privacy-patterns.json` or the shared vector corpus, and add synthetic non-ASCII vectors that both test suites run.

## Proposed Fix / Validation Ideas

- [x] Unit coverage areas: shared vector corpus cases with non-ASCII synthetic names, run by both Jest and Pester.
- [x] Integration scenario to retest: the repository privacy gate passes on the tree after the files are removed.
- [ ] Manual verification notes

## Next Step

- [ ] Promote to GitHub issue (bug-report template)
- [ ] Move to active fix folder / branch
