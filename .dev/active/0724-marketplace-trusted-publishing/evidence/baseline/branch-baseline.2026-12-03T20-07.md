# Branch baseline (second remediation, plan 2026-12-03T15-02)

Timestamp: 2026-12-03T20-07
Command: git rev-parse --abbrev-ref HEAD; git merge-base origin/main HEAD
EXIT_CODE: 0
Output Summary:
- Branch: bug/marketplace-publish-node22-724.
- Merge-base derivation: git merge-base of origin/main and HEAD; it equals HEAD (a70c40cf4, merge of PR #1268), so the branch carries no commit beyond origin/main before this plan's work.
- Tracked tree clean; the only untracked paths are the plan file and the preflight fix record of this plan.
