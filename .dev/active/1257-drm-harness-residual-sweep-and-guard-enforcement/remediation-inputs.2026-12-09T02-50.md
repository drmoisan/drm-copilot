# Remediation Inputs: drm-harness residual sweep and guard enforcement (#1257), re-audit after cycle 1

Review-Verdict: PASS

Reviewed head: 5f9e6b6ed370954ffbb2e2ebe3678f921972232e
Base: epic/drm-harness-rename-integration (merge base 06332e613e1d90897fd2a067253747cfbc2a1348)

This file supersedes remediation-inputs.2026-12-06T22-00.md. CR-1 to CR-5 are closed and no remediation is requested.

Artifacts: policy-audit.2026-12-09T02-50.md, code-review.2026-12-09T02-50.md, feature-audit.2026-12-09T02-50.md (same folder).

## Deferred to the integration pull request

CR-6 (green run of ci.yml with _drm-harness-extension-tests.yml) and CR-7 (shell-coverage, Bats + kcov) are UNVERIFIED. They have not passed. The epic coordinator, not the owner, deferred them in evidence/other/coordinator-decision-cr6-cr7.2026-12-07T16-39.md. The integration pull request may not merge into main without them green. S16 and U9 stay unchecked until then.

## Recorded without remediation

- CR-8 (Minor): S15 is PARTIAL because the markers were committed before the first true no-change run.
- CR-9 (Minor, pre-existing): the shell-coverage job does not measure .devcontainer/post-create.sh.
- Info: the integration main sync has a modify/delete conflict on extensions/drm-copilot/package.json.
