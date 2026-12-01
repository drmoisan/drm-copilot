# bundled-ci-workflows-generated-and-exercised (Issue #1247)

- Date captured: 2026-11-28
- Author: Dan Moisan
- Status: Promoted -> .dev/active/1247-bundled-ci-workflows-generated-and-exercised/ (Issue #1247)

- Issue: #1247
- Issue URL: https://github.com/drmoisan/drm-copilot/issues/1247
- Last Updated: 2026-11-28
- Work Mode: full-feature

## Problem / Why

Owner decision 2026-11-28: add a durable fix for the failure seen on Dependabot PR #1226.

The four destination workflows of #1050 (`harness-dotnet.yml`, `harness-powershell.yml`, `harness-python.yml`, `harness-typescript.yml`) exist twice: in `.github/workflows/` and as committed bundle copies under `extensions/drm-copilot/resources/ci-workflows/workflows/`. `extensions/drm-copilot/test/lib/push-down/push-down-ci-contract.test.ts` requires the two to be byte-identical. Dependabot updates only `.github/workflows/`, so every action version bump in these four files fails CI until the bundle copy is synced by hand. #1226 needed a manual sync commit.

Separately, `harness-dotnet.yml` is `on: workflow_call` only and no workflow in this repository calls it. The action majors merged in #1226 (`actions/setup-dotnet` v4 to v6, `microsoft/setup-msbuild` v2 to v3) are therefore not exercised here; the first run happens in a destination repository after a release and push-down. The other three harness workflows need the same check: is each one called by this repository's CI?

## Proposed Behavior

1. One source per harness workflow. The bundle copy is derived from `.github/workflows/` and never edited by hand. Candidate approaches, to be chosen in research:
   - copy the four files into the bundle at extension build and packaging time, and remove the committed copies (the contract test then checks the packaged output);
   - extend `scripts/harness-generation/Invoke-HarnessGeneration.ps1` to emit the bundle copies, with `-Check` reporting drift, plus a Dependabot-PR job that regenerates and commits (requires a write-capable token on Dependabot PRs; assess the security of `pull_request_target` before choosing it);
   - point Dependabot at the bundle directory as well, if Dependabot supports workflow files outside `.github/workflows/` (verify against GitHub documentation).
   The selected approach must leave a Dependabot action bump green without a manual commit.
2. Self-exercise. Each harness workflow is called by this repository's CI against a minimal fixture project, so an action bump runs the bumped action before release. For `harness-dotnet.yml`: a minimal SDK-style C# library plus an MSTest project for the `modern` variant. Research decides whether the `legacy` variant (windows-latest, msbuild, vstest) is exercised on pull requests or on a schedule, given runner cost.

## Acceptance Criteria (early draft)

- [ ] A Dependabot-style change that edits only `.github/workflows/harness-*.yml` passes CI with no manual change to the bundle.
- [ ] No committed bundle workflow copy can drift from its source undetected.
- [ ] `harness-dotnet.yml` (modern variant) runs in this repository's CI on every PR that changes it, against a fixture project, and produces `artifacts/csharp/coverage.xml`.
- [ ] The legacy variant has a stated exercise cadence (PR or scheduled) and runs at that cadence.
- [ ] The other three harness workflows are confirmed called by this repository's CI, or gain the same fixture call.
- [ ] Push-down still writes byte-identical workflow files to destinations; the existing push-down CI tests pass.
- [ ] The setup-dotnet v6 and setup-msbuild v3 runs are recorded as evidence of the #1226 bump.

## Constraints & Risks

- No new Python. PowerShell or bash for scripts; TypeScript only for extension build code.
- Fixture projects live under a test fixture tree and are excluded from this repository's own coverage measurement only as test infrastructure, per the coverage exclusion policy.
- C# fixture tests use MSTest (owner ruling 2026-11-07).
- A workflow that writes to Dependabot branches widens token scope; prefer an approach with no write token.
- Modified workflows need a green run on the branch head (`modified-workflow-needs-green-run`).

## Test Conditions to Consider

- [ ] Simulated action bump in a source workflow only.
- [ ] Hand edit to a bundle copy (if copies stay committed) is detected.
- [ ] Packaged VSIX contains the four workflows byte-identical to the sources.
- [ ] Fixture run for the modern variant; legacy variant at its cadence.

## Next Step

- [ ] Promote to GitHub issue (feature request template)
- [ ] Create `.dev/active/bundled-ci-workflows-generated-and-exercised/` folder from the template
