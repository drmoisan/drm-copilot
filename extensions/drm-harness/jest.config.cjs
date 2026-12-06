// Issue #980: the discovery host modules keep their per-file thresholds in a
// sibling JSON map (gated at 90% lines / 75% branches) so that this file stays
// below the 700-line advisory tier of the tiered file-size policy; the map is
// merged below and carries no `global` key.
const discoveryCoverageThresholds = require("./jest.discovery-coverage.json");
// Issue #1036: the seven docs MCP modules keep their thresholds in jest.docs-coverage.json.
const docsCoverageThresholds = require("./jest.docs-coverage.json");
const developmentDocsMigrationCoverageThresholds = require("./jest.development-docs-migration-coverage.json"); // Issue #1016
// Issue #1029: the push-down pipeline modules keep their thresholds in jest.push-down-coverage.json.
const pushDownCoverageThresholds = require("./jest.push-down-coverage.json");
const legacyIdentityCoverageThresholds = require("./jest.legacy-identity-coverage.json"); // Issue #1256
// Issue #1248: the additive index resolver modules keep their thresholds in jest.additive-index-coverage.json.
const additiveIndexCoverageThresholds = require("./jest.additive-index-coverage.json");

/** @type {import('jest').Config} */
module.exports = {
  testEnvironment: "node",
  testMatch: ["**/test/**/*.test.ts"],
  testPathIgnorePatterns: ["/node_modules/", "/out/"],
  moduleFileExtensions: ["ts", "tsx", "js", "jsx", "json", "node"],
  transform: {
    "^.+\\.tsx?$": ["ts-jest", { tsconfig: "<rootDir>/tsconfig.jest.json" }],
  },
  coverageProvider: "v8",
  // Coverage is enabled via the `--coverage` CLI flag in the `test:coverage`
  // script; the default `test`/`test:unit` runs remain coverage-free.
  collectCoverage: false,
  // Measure every production source file. Per `.claude/rules/general-unit-test.md`
  // no production `src/**` runtime path may be excluded from coverage; only
  // TypeScript declaration files (no executable behavior) are omitted.
  collectCoverageFrom: ["src/**/*.ts", "!src/**/*.d.ts"],
  coverageReporters: ["lcov", "text-summary"],
  coverageDirectory: "<rootDir>/coverage",
  // Per-changed-file thresholds only (no `global` key). Per issue #305 the 85%
  // line / 75% branch gate applies to THIS feature's changed files, not to the
  // whole pre-existing extension; a global threshold would fail the run on
  // unrelated legacy coverage. Zero-branch definition modules report 100% branch
  // by convention and therefore satisfy the branch gate.
  coverageThreshold: {
    ...discoveryCoverageThresholds,
    ...docsCoverageThresholds,
    ...developmentDocsMigrationCoverageThresholds,
    ...pushDownCoverageThresholds,
    ...legacyIdentityCoverageThresholds,
    ...additiveIndexCoverageThresholds,
    // Issue #1162: the three epic validator modules extended with the key-gated
    // cross-epic dependency invariants.
    "./src/lib/validate/epic-orchestrator-state-resolution.ts": {
      lines: 85,
      branches: 75,
    },
    "./src/lib/validate/epic-orchestrator-state-core.ts": {
      lines: 85,
      branches: 75,
    },
    "./src/lib/validate/epic-planner-state-core.ts": {
      lines: 85,
      branches: 75,
    },
    // Issue #574: the three pr-context modules changed by the collect-pr-context
    // path-identity and freshness fix. The map carried no entry for any
    // src/lib/pr-context/ file before this change.
    "./src/lib/pr-context/pr-context-service-call.ts": {
      lines: 85,
      branches: 75,
    },
    "./src/lib/pr-context/collector-core.ts": {
      lines: 85,
      branches: 75,
    },
    "./src/lib/pr-context/collector-output.ts": {
      lines: 85,
      branches: 75,
    },
    "./src/lib/pr-context/summary-helpers.ts": {
      lines: 85,
      branches: 75,
    },
    // Issue #622: pr-context modules changed by the autoclose derivation fix.
    // Per-file entries only; the map has no `global` key.
    "./src/lib/pr-context/autoclose.ts": {
      lines: 85,
      branches: 75,
    },
    "./src/lib/pr-context/models.ts": {
      lines: 85,
      branches: 75,
    },
    "./src/lib/pr-context/feature-docs-parsers.ts": {
      lines: 85,
      branches: 75,
    },
    "./src/lib/pr-context/render-feature-excerpts.ts": {
      lines: 85,
      branches: 75,
    },
    "./src/lib/pr-context/render-pr-helpers.ts": {
      lines: 85,
      branches: 75,
    },
    // Issue #740: render.ts, gh-client-details.ts, and verification-evidence.ts
    // changed (helper consolidation) without an existing per-file entry.
    // Per-file entries only; the map has no `global` key.
    "./src/lib/pr-context/render.ts": {
      lines: 85,
      branches: 75,
    },
    "./src/lib/pr-context/gh-client-details.ts": {
      lines: 85,
      branches: 75,
    },
    "./src/lib/pr-context/verification-evidence.ts": {
      lines: 85,
      branches: 75,
    },
    // Issue #588: the new PATH executable resolver. Per-file entry only; the
    // map has no `global` key.
    "./src/lib/executable-resolver.ts": {
      lines: 85,
      branches: 75,
    },
    // Issue #796: the shared dependency-free string comparator module.
    // Per-file entry only; the map has no `global` key.
    "./src/lib/string-ordering.ts": {
      lines: 85,
      branches: 75,
    },
    "./src/lib/validate/orchestrator-state-core.ts": {
      lines: 85,
      branches: 75,
    },
    // Issue #1097: the completion rule under review_mode concurrent.
    "./src/lib/validate/orchestrator-state-concurrent-review.ts": {
      lines: 85,
      branches: 75,
    },
    // Issue #980: the fixed discovery-routing helper beside the topology resolver.
    "./src/lib/validate/codex-discovery-routing.ts": {
      lines: 90,
      branches: 75,
    },
    "./src/lib/validate/orchestrator-state-blocked-reason.ts": {
      lines: 85,
      branches: 75,
    },
    // Issue #509: the issue-adoption resolver and the routing validator that
    // consumes it. Per-file entries only; the map has no `global` key.
    "./src/lib/validate/orchestrator-state-issue-adoption.ts": {
      lines: 85,
      branches: 75,
    },
    "./src/lib/validate/orchestrator-state-feature-folder-record.ts": {
      lines: 85,
      branches: 75,
    },
    "./src/lib/validate/orchestrator-state-routing.ts": {
      lines: 85,
      branches: 75,
    },
    // Issue #1233: the completion gate selection under child_ci integration_only.
    "./src/lib/validate/orchestrator-state-child-ci.ts": {
      lines: 85,
      branches: 75,
    },
    // Issue #405: the pure promotion-type tool resolver used by the routing
    // validator. This map carries no `global` key, so a new production file
    // without its own entry here would be completely ungated.
    "./src/lib/validate/orchestrator-state-promotion-tools.ts": {
      lines: 85,
      branches: 75,
    },
    // Issue #1246: the epic fast-mode predicates of the completion validators.
    "./src/lib/validate/orchestrator-state-fast-mode.ts": {
      lines: 85,
      branches: 75,
    },
    "./src/lib/validate/orchestration-artifacts.ts": {
      lines: 85,
      branches: 75,
    },
    // Issue #1097: the epic wave-barrier check moved out of the epic core, with
    // the early-start exemption. Per-file entry only; the map has no `global` key.
    "./src/lib/validate/epic-orchestrator-state-wave-barrier.ts": {
      lines: 85,
      branches: 75,
    },
    // Issue #484: gate the remediation-loop validator (R5-R11 accounting).
    "./src/lib/validate/orchestrator-state-remediation.ts": {
      lines: 85,
      branches: 75,
    },
    // Issue #484: gate the review-outcome module split from the validator above.
    "./src/lib/validate/orchestrator-state-remediation-accounting.ts": {
      lines: 85,
      branches: 75,
    },
    "./src/lib/validate/orchestrator-state-light-cycle.ts": {
      lines: 85,
      branches: 75,
    },
    "./src/lib/validate/validate-orchestration-service-call.ts": {
      lines: 85,
      branches: 75,
    },
    "./src/lib/validate/build-validate-orchestration-service-call-input.ts": {
      lines: 85,
      branches: 75,
    },
    "./src/repo-automation-service.ts": {
      lines: 85,
      branches: 75,
    },
    "./src/repo-automation-service-subagent-tree.ts": {
      lines: 85,
      branches: 75,
    },
    "./src/repo-automation-execute-script.ts": {
      lines: 85,
      branches: 75,
    },
    "./src/mcp-tool-inputs-subagent-tree.ts": {
      lines: 85,
      branches: 75,
    },
    "./src/mcp-handlers/render-subagent-tree-handler.ts": {
      lines: 85,
      branches: 75,
    },
    "./src/mcp-repo-automation-tool-definitions.ts": {
      lines: 85,
      branches: 75,
    },
    "./src/mcp-tool-definitions.ts": {
      lines: 85,
      branches: 75,
    },
    "./src/mcp-tool-inputs.ts": {
      lines: 85,
      branches: 75,
    },
    // No entry for "./src/lib/subagent-tree/types.ts": the file consists
    // solely of `interface` declarations with no executable behavior. Per
    // `.claude/rules/general-unit-test.md` ("Interface/type-only files with
    // no executable behavior... may be omitted from coverage measurement"),
    // this file legitimately reports 0% line/branch coverage under the v8
    // coverage provider (confirmed via `coverage/lcov.info`) and cannot be
    // brought above threshold by any test, since there is no runtime code to
    // exercise. It remains included in `collectCoverageFrom` (not excluded
    // from measurement) and is omitted only from the per-file threshold gate.
    "./src/lib/subagent-tree/transcript-parser.ts": {
      lines: 85,
      branches: 75,
    },
    "./src/lib/subagent-tree/transcript-scanner.ts": {
      lines: 85,
      branches: 75,
    },
    "./src/lib/subagent-tree/tree-assembler.ts": {
      lines: 85,
      branches: 75,
    },
    "./src/lib/subagent-tree/tree-formatter.ts": {
      lines: 85,
      branches: 75,
    },
    "./src/lib/subagent-tree/index.ts": {
      lines: 85,
      branches: 75,
    },
    "./src/lib/subagent-tree/quick-pick-labels.ts": {
      lines: 85,
      branches: 75,
    },
    "./src/lib/subagent-tree/session-transcript-resolver.ts": {
      lines: 85,
      branches: 75,
    },
    "./src/subagent-tree-command.ts": {
      lines: 85,
      branches: 75,
    },
    "./src/lib/subagent-tree/workspace-encoding.ts": {
      lines: 85,
      branches: 75,
    },
    "./src/command-runtime.ts": {
      lines: 85,
      branches: 75,
    },
    "./src/terminal-writer.ts": {
      lines: 85,
      branches: 75,
    },
    "./src/runtime-detection.ts": {
      lines: 85,
      branches: 75,
    },
    // The discovery host-module entries (execute adapters, MCP inputs/handlers/
    // definitions, command registration, result and runtime transport) live in
    // jest.discovery-coverage.json and are merged at the top of this map.
    "./src/mcp-tools.ts": {
      lines: 85,
      branches: 75,
    },
    // No entry for "./src/repo-automation-service-contract.ts": the file
    // consists solely of `interface` and re-exported `type` declarations with
    // no executable behavior. Per `.claude/rules/general-unit-test.md`
    // ("Interface/type-only files with no executable behavior... may be omitted
    // from coverage measurement"), it legitimately reports 0% executable
    // coverage under the v8 provider and is omitted only from the per-file
    // threshold gate; it remains included in `collectCoverageFrom`.
    "./src/lib/validate/parallel-state-shared.ts": {
      lines: 85,
      branches: 75,
    },
    "./src/lib/validate/parallel-state-structures.ts": {
      lines: 85,
      branches: 75,
    },
    // `parallel-state-records.ts` carries the record-level validators split out
    // of `parallel-state-structures.ts` to keep both modules under the 500-line
    // cap. It is production runtime code, so the coverage-exclusion policy in
    // `.claude/rules/general-unit-test.md` requires it to sit behind the same
    // per-file gate as the module it was split from.
    "./src/lib/validate/parallel-state-records.ts": {
      lines: 85,
      branches: 75,
    },
    "./src/lib/validate/parallel-orchestrator-state-cohort-barrier.ts": {
      lines: 85,
      branches: 75,
    },
    "./src/lib/validate/parallel-orchestrator-state-core.ts": {
      lines: 85,
      branches: 75,
    },
    "./src/lib/validate/parallel-planner-state-core.ts": {
      lines: 85,
      branches: 75,
    },
    // Issue #532: the planner ready-gate invariant P10 structural subset, split
    // out of `parallel-planner-state-core.ts`, sits behind the same gate.
    "./src/lib/validate/parallel-planner-state-routing.ts": {
      lines: 85,
      branches: 75,
    },
    "./src/lib/push-down/claude-blast-radius-derive-core.ts": {
      lines: 85,
      branches: 75,
    },
    // Issue #643: the manifest vocabulary and classification split out of the
    // derivation core. This map carries no `global` key, so a new production
    // file without its own entry here would be completely ungated.
    "./src/lib/push-down/claude-blast-radius-derive-manifests.ts": {
      lines: 85,
      branches: 75,
    },
    // Issue #596: the pure destination-gitignore merge. This map carries no
    // `global` key, so a new production file without its own entry would be
    // completely ungated.
    "./src/lib/push-down/claude-gitignore-merge.ts": {
      lines: 85,
      branches: 75,
    },
    // Issue #621: the destination exclusion manifest, its filter, and the
    // entry point, service call, engine, and command files it changes.
    "./src/lib/push-down/claude-exclusion-manifest.ts": {
      lines: 85,
      branches: 75,
    },
    "./src/lib/push-down/claude-exclusion-filter.ts": {
      lines: 85,
      branches: 75,
    },
    "./src/lib/push-down/claude-customizations.ts": {
      lines: 85,
      branches: 75,
    },
    // Issue #790: the runtime-directory filter added to the Claude filesystem
    // adapter. This map carries no `global` key, so the file is gated only by
    // its own entry here.
    "./src/lib/push-down/claude-filesystem-adapter.ts": {
      lines: 85,
      branches: 75,
    },
    "./src/lib/push-down/push-down-service-call.ts": {
      lines: 85,
      branches: 75,
    },
    "./src/lib/push-down/copilot-customizations-engine.ts": {
      lines: 85,
      branches: 75,
    },
    "./src/repo-automation-command-registration-admin.ts": {
      lines: 85,
      branches: 75,
    },
    // Issue #508: the blast-radius overlay; the map has no `global` key.
    "./src/lib/push-down/claude-blast-radius-overlay.ts": {
      lines: 85,
      branches: 75,
    },
    // Issue #1006: the shared-surface demotion directive of the overlay.
    "./src/lib/push-down/claude-blast-radius-overlay-demote.ts": {
      lines: 85,
      branches: 75,
    },
    // Issue #697: the Codex/agents publisher gained the virtual resource-pair
    // map. This map carries no `global` key, so the file is gated only by its
    // own entry here.
    "./src/lib/push-down/codex-agents-customizations.ts": {
      lines: 85,
      branches: 75,
    },
    "./src/lib/validate/plan-gate-commands.ts": {
      lines: 85,
      branches: 75,
    },
    // `plan-gate-rules.ts` carries the shared predicates and the G1-G4 coverage
    // cascade split out of `plan-gate-discrimination.ts` to keep both modules
    // under the 500-line cap. It is production runtime code, so the
    // coverage-exclusion policy in `.claude/rules/general-unit-test.md` requires
    // it to sit behind the same per-file gate as the module it was split from.
    "./src/lib/validate/plan-gate-rules.ts": {
      lines: 85,
      branches: 75,
    },
    "./src/lib/validate/plan-gate-discrimination.ts": {
      lines: 85,
      branches: 75,
    },
    // `plan-gate-observability.ts` carries the G7, G8, G8b, and G9 rule group
    // added by issue #519. It is a new production file under `src/`, and the
    // coverage-exclusion policy in `.claude/rules/general-unit-test.md` forbids
    // leaving such a file behind no gate, so it sits behind the same per-file
    // threshold as the plan-gate modules it was added alongside.
    "./src/lib/validate/plan-gate-observability.ts": {
      lines: 85,
      branches: 75,
    },
    // Issue #932: the document-level G10 rule module. This map carries no
    // global key, so the new production file is gated by its own entry.
    "./src/lib/validate/plan-gate-scratch.ts": {
      lines: 85,
      branches: 75,
    },
    "./src/lib/validate/plan-gate-document.ts": {
      lines: 85,
      branches: 75,
    },
    // Issue #525 changed files. `gh-client.ts` gained the optional `repo`
    // selector, `repo-slug.ts` is the new target-repository resolver, and
    // `potential-to-issue-service-call.ts` resolves the slug and threads it
    // into the client. All three are production runtime code, so the
    // coverage-exclusion policy in `.claude/rules/general-unit-test.md` puts
    // them behind the same per-file gate as the rest of this map.
    "./src/lib/potential-to-issue/gh-client.ts": {
      lines: 85,
      branches: 75,
    },
    "./src/lib/potential-to-issue/repo-slug.ts": {
      lines: 85,
      branches: 75,
    },
    "./src/lib/potential-to-issue/potential-to-issue-service-call.ts": {
      lines: 85,
      branches: 75,
    },
    // Issue #623: promotion.ts gained the post-move destination check, so it sits behind the same per-file gate as the rest of this cluster.
    "./src/lib/potential-to-issue/promotion.ts": {
      lines: 85,
      branches: 75,
    },
    // Still no entry for "./src/repo-automation-service-contract.ts" after
    // issue #525 added the optional `targetRepository` property to it: the file
    // remains interface-only with no executable behavior, so it stays omitted
    // from the threshold gate for exactly the reason recorded against it above,
    // while remaining included in `collectCoverageFrom`.
    // Issue #675: the pure diff-emptiness classifier backing the empty-diff
    // guard. This map carries no `global` key, so a new production file
    // without its own entry here would be completely ungated.
    "./src/lib/pr-context/diff-emptiness.ts": {
      lines: 85,
      branches: 75,
    },
    // No entry for "./src/lib/pr-context/index.ts": it is a re-export barrel
    // measured on 2026-09-13 at `LF:115` / `LH:0` in `coverage/lcov.info`,
    // because no module under `src` or `test` imports the barrel path. It is
    // omitted only from the per-file threshold gate for that reason and
    // stays inside `collectCoverageFrom`, i.e. measured but not gated.
    // Issue #645: the portable prepared-orchestration handoff production modules added by #614.
    "./src/lib/validate/orchestration-handoff-authority-service.ts": {
      lines: 85,
      branches: 75,
    },
    "./src/lib/validate/orchestration-handoff-checkout-context.ts": {
      lines: 85,
      branches: 75,
    },
    "./src/lib/validate/orchestration-handoff-contract-support.ts": {
      lines: 85,
      branches: 75,
    },
    "./src/lib/validate/orchestration-handoff-contract.ts": {
      lines: 85,
      branches: 75,
    },
    "./src/lib/validate/orchestration-handoff-materializer-production.ts": {
      lines: 85,
      branches: 75,
    },
    "./src/lib/validate/orchestration-handoff-materializer-request.ts": {
      lines: 85,
      branches: 75,
    },
    "./src/lib/validate/orchestration-handoff-materializer-support.ts": {
      lines: 85,
      branches: 75,
    },
    "./src/lib/validate/orchestration-handoff-materializer.ts": {
      lines: 85,
      branches: 75,
    },
    "./src/lib/validate/orchestration-handoff-path-boundary.ts": {
      lines: 85,
      branches: 75,
    },
    "./src/lib/validate/orchestration-handoff-provider-adapters.ts": {
      lines: 85,
      branches: 75,
    },
    "./src/lib/validate/orchestration-handoff-validation.ts": {
      lines: 85,
      branches: 75,
    },
    "./src/lib/validate/semantic-mcp-identity.ts": {
      lines: 85,
      branches: 75,
    },
    "./src/mcp-handlers/orchestration-handoff-handlers.ts": {
      lines: 85,
      branches: 75,
    },
    "./src/mcp-repo-automation-tool-definitions-handoff.ts": {
      lines: 85,
      branches: 75,
    },
    // Issue #980, remediation cycle 1 (P15-T20): the ten production files that
    // were measured but carried no per-file entry. Per-file entries only; the
    // map has no `global` key.
    "./src/lib/codex-native-converter/classifier-claude.ts": {
      lines: 85,
      branches: 75,
    },
    "./src/lib/codex-native-converter/classifier.ts": {
      lines: 85,
      branches: 75,
    },
    "./src/lib/codex-native-converter/inventory.ts": {
      lines: 85,
      branches: 75,
    },
    "./src/lib/codex-native-converter/mapping.ts": {
      lines: 85,
      branches: 75,
    },
    "./src/lib/codex-native-converter/pipeline-render.ts": {
      lines: 85,
      branches: 75,
    },
    "./src/lib/codex-native-converter/rewrites-rules.ts": {
      lines: 85,
      branches: 75,
    },
    "./src/lib/codex-native-converter/rewrites.ts": {
      lines: 85,
      branches: 75,
    },
    "./src/lib/validate/codex-topology-resolver.ts": {
      lines: 85,
      branches: 75,
    },
    "./src/lib/validate/orchestrator-state-codex-model-routing.ts": {
      lines: 85,
      branches: 75,
    },
    // Issue #1161: the planner_worktrees validator module.
    "./src/lib/validate/epic-planner-state-planner-worktrees.ts": {
      lines: 85,
      branches: 75,
    },
    "./src/repo-automation-tool-names.ts": {
      lines: 85,
      branches: 75,
    },
    // Issue #1003: the worktree-session launch module, both session command
    // builders, and the extension entry point (baseline above both floors).
    // Per-file entries only; the map has no `global` key.
    "./src/worktree-session-launch.ts": {
      lines: 85,
      branches: 75,
    },
    "./src/claude-worktree-session.ts": {
      lines: 85,
      branches: 75,
    },
    "./src/codex-worktree-session.ts": {
      lines: 85,
      branches: 75,
    },
    "./src/extension.ts": {
      lines: 85,
      branches: 75,
    },
    // Issue #1035: the host-neutral development-docs modules (root resolver,
    // feature-folder name parser, write-scope contract). Per-file entries only.
    "./src/lib/development-docs/root.ts": {
      lines: 85,
      branches: 75,
    },
    "./src/lib/development-docs/feature-folder-name.ts": {
      lines: 85,
      branches: 75,
    },
    "./src/lib/development-docs/write-scopes.ts": {
      lines: 85,
      branches: 75,
    },
    // Issue #1028: converter files changed by the AGENTS.md redirection (H3)
    // that had no per-file entry. Per-file entries only.
    "./src/lib/codex-native-converter/engine-pipeline.ts": {
      lines: 85,
      branches: 75,
    },
    "./src/lib/codex-native-converter/pipeline.ts": {
      lines: 85,
      branches: 75,
    },
    "./src/lib/codex-native-converter/validation.ts": {
      lines: 85,
      branches: 75,
    },
    // Issue #1050: destination CI workflow rendering (pure module).
    "./src/lib/push-down/push-down-ci-workflows.ts": {
      lines: 85,
      branches: 75,
    },
    // Issue #1050: CI contribution to the shared push-down layer.
    "./src/lib/push-down/push-down-ci-layer.ts": {
      lines: 85,
      branches: 75,
    },
    // Issue #1051: push-down integration modules (per-file entries; no `global` key).
    "./src/lib/push-down-integration/workflow-yaml-reader.ts": {
      lines: 85,
      branches: 75,
    },
    "./src/lib/push-down-integration/integration-items.ts": {
      lines: 85,
      branches: 75,
    },
    "./src/lib/push-down-integration/integration-ecosystems.ts": {
      lines: 85,
      branches: 75,
    },
    "./src/lib/push-down-integration/integration-detect.ts": {
      lines: 85,
      branches: 75,
    },
    "./src/lib/push-down-integration/integration-validate.ts": {
      lines: 85,
      branches: 75,
    },
    "./src/lib/push-down-integration/integration-validate-artifacts.ts": {
      lines: 85,
      branches: 75,
    },
    "./src/lib/push-down/push-down-integration-needed.ts": {
      lines: 85,
      branches: 75,
    },
    "./src/mcp-push-down-integration-tool-definitions.ts": {
      lines: 85,
      branches: 75,
    },
    "./src/mcp-tool-inputs-push-down-integration.ts": {
      lines: 85,
      branches: 75,
    },
    "./src/mcp-handlers/push-down-integration-handlers.ts": {
      lines: 85,
      branches: 75,
    },
    "./src/repo-automation-service-push-down-integration.ts": {
      lines: 85,
      branches: 75,
    },
  },
};
