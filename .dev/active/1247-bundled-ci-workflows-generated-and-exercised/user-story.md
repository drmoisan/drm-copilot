# bundled-ci-workflows-generated-and-exercised — User Story

- Issue: #1247
- Owner: drmoisan
- Status: Approved for planning
- Last Updated: 2026-11-28
- Spec: `.dev/active/1247-bundled-ci-workflows-generated-and-exercised/spec.md`

## Story Statement

- As the maintainer of this repository who receives Dependabot action bumps, I want a bump of `.github/workflows/harness-dotnet.yml`, `.github/workflows/harness-powershell.yml`, `.github/workflows/harness-python.yml`, or `.github/workflows/harness-typescript.yml` to pass CI with no manual bundle sync and to execute the bumped action against a fixture, so that I can merge the bump without a hand commit and without first learning of a broken action in a destination repository.
- As a destination repository that receives the pushed-down harness workflows, I want the files written by push-down to stay byte-identical to the released sources and to keep their current behavior by default, so that my CI keeps working unchanged after a push-down refresh.

## Problem / Why

The four harness workflows exist as sources in `.github/workflows/` and as committed bundle copies under `extensions/drm-copilot/resources/ci-workflows/workflows/`. Dependabot edits only the sources, so every action bump fails the byte-identity contract until the copies are synced by hand (#1226). No workflow in this repository calls the harness workflows, so bumped actions such as `actions/setup-dotnet` v6 and `microsoft/setup-msbuild` v3 first run in a destination after release.

## Personas & Scenarios

- Persona: repository maintainer. Reviews and merges grouped Dependabot `github-actions` pull requests, often in autonomous mode; wants a green CI result to mean the bumped actions work.
  - Scenario: Dependabot opens a pull request that bumps `actions/checkout` in all four harness workflows. CI derives nothing from a committed copy, the self-test selects every affected stem, each harness workflow runs against its fixture, and `CI Required Gate` reports success. The maintainer merges with no extra commit.
- Persona: destination repository. Receives the harness workflows through push-down in copy mode or references them in reference mode; makes no use of the new inputs.
  - Scenario: after the next release, the destination runs push-down. The written `.github/workflows/drm-copilot-<stem>.yml` files equal the released sources byte-for-byte, the rendered callers pass no new inputs, and the defaults (`working_directory: .`, the existing artifact names) keep the destination's runs unchanged.

## Acceptance Criteria

### Maintainer receiving Dependabot bumps

- [ ] A Dependabot-style change that edits only the harness sources passes CI with no bundle change (spec: the pending-CI Dependabot-style criterion under `### Single source`).
- [ ] No committed bundle workflow copy can drift from its source undetected (spec: the drift-case criterion under `### Single source` and `## Drift Cases (Adversarial)`).
- [ ] The modern .NET variant runs against its fixture and produces `artifacts/csharp/coverage.xml` with `LINE` and `BRANCH` counters, and the other harness workflows run against their fixtures (spec: the pending-CI `harness-self-test` criteria under `### Self-test`).
- [ ] The legacy .NET variant has a stated cadence and has run in the PR-head `CI` run with every stem selected (spec: the legacy cadence criterion and the PR-head all-stems criterion under `### Self-test`, decision D8).
- [ ] The `setup-dotnet` v6 and `setup-msbuild` v3 runs are recorded as evidence under `.dev/active/1247-bundled-ci-workflows-generated-and-exercised/evidence/qa-gates/` (spec: the evidence criterion under `### Self-test`).

### Destination repository receiving pushed-down workflows

- [ ] Push-down still writes byte-identical workflow files, and the existing push-down suites pass (spec: the push-down criterion under `### Harness contract`).
- [ ] The new harness inputs have defaults that keep destination behavior unchanged (spec: the input criterion under `### Harness contract`).
- [ ] The packaged VSIX and the npm MCP package carry harness workflows byte-identical to the sources (spec: the VSIX-check and prepack list-parity criteria under `### Single source`).

## Non-Goals

- Deriving `Set-CiRequiredChecks.ps1`; changes to caller templates or required-check data; Dependabot entries for fixture dependencies; ruleset changes; write tokens or `pull_request_target` on Dependabot branches; releases and destination push-down runs. See `## Out of Scope` in the spec.
