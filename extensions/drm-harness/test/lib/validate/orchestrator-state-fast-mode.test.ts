import { describe, expect, it } from "@jest/globals";
import * as fs from "node:fs";
import * as path from "node:path";

import {
  collectFastModeCompletionErrors,
  validateOrchestratorStateText,
} from "../../../src/lib/validate/orchestrator-state-core";
import {
  FAST_MODE_CHILD_CI_ERROR,
  isChildFastMode,
  validateFastModeChildCi,
} from "../../../src/lib/validate/orchestrator-state-fast-mode";

/**
 * Pin the epic fast-mode completion rules (issue #1246).
 *
 * Purpose:
 *     The committed corpus binds this port to the Python and PowerShell
 *     validators: each file records a checkpoint and the ordered `pr_gate`,
 *     agent-receipt, and fast-mode errors the completion checks must return.
 *
 * Filesystem access:
 *     Read-only loads of the committed corpus and
 *     `config/orchestration-routing.json`, resolved from `__dirname`. No file is
 *     written and no process is started.
 */

/** Repository root, five levels up from this directory. */
const REPO_ROOT = path.resolve(__dirname, "..", "..", "..", "..", "..");

/** Committed corpus directory. */
const CORPUS_DIR = path.join(
  REPO_ROOT,
  "tests",
  "fixtures",
  "orchestrator_state_fast_mode",
);

/** The committed corpus size, matching the Python and PowerShell readers. */
const COMMITTED_CORPUS_COUNT = 10;

/** The real routing matrix, read once. */
const ROUTING_MATRIX: unknown = JSON.parse(
  fs.readFileSync(
    path.join(REPO_ROOT, "config", "orchestration-routing.json"),
    "utf8",
  ),
);

interface FastModeCase {
  readonly name: string;
  readonly checkpoint: Record<string, unknown>;
  readonly expected_errors: string[];
}

/** Every committed corpus file, sorted by name. */
const CORPUS_FILES: string[] = fs
  .readdirSync(CORPUS_DIR)
  .filter((file) => file.endsWith(".json"))
  .sort();

/**
 * Read one committed corpus case.
 *
 * @param file The corpus file name.
 * @returns The parsed case.
 */
function readCase(file: string): FastModeCase {
  return JSON.parse(
    fs.readFileSync(path.join(CORPUS_DIR, file), "utf8"),
  ) as FastModeCase;
}

describe("epic fast-mode completion corpus (issue #1246)", () => {
  it("holds exactly the committed case count", () => {
    // Arrange, Act, Assert
    expect(CORPUS_FILES).toHaveLength(COMMITTED_CORPUS_COUNT);
  });

  it.each(CORPUS_FILES)(
    "returns the ordered expected errors for %s",
    (file) => {
      // Arrange
      const fixture = readCase(file);

      // Act
      const observed = collectFastModeCompletionErrors(
        fixture.checkpoint,
        ROUTING_MATRIX,
      );

      // Assert
      expect(fixture.name).toBe(path.basename(file, ".json"));
      expect(observed).toEqual(fixture.expected_errors);
    },
  );
});

describe("isChildFastMode and validateFastModeChildCi", () => {
  it("holds only for JSON true epic_mode and fast_mode with child_ci integration_only", () => {
    // Arrange
    const base = {
      epic_mode: true,
      fast_mode: true,
      child_ci: "integration_only",
    };

    // Act and Assert
    expect(isChildFastMode(base)).toBe(true);
    expect(isChildFastMode({ ...base, fast_mode: "true" })).toBe(false);
    expect(isChildFastMode({ ...base, epic_mode: 1 })).toBe(false);
    expect(isChildFastMode({ ...base, child_ci: "Integration_Only" })).toBe(
      false,
    );
  });

  it("reports the fast-mode error only for a fast-mode epic child without the opt-out", () => {
    // Arrange
    const base = { epic_mode: true, fast_mode: true };

    // Act and Assert
    expect(validateFastModeChildCi({ ...base, child_ci: "per_child" })).toEqual(
      [FAST_MODE_CHILD_CI_ERROR],
    );
    expect(
      validateFastModeChildCi({ ...base, child_ci: "integration_only" }),
    ).toEqual([]);
    expect(validateFastModeChildCi({ ...base, epic_mode: false })).toEqual([]);
    expect(validateFastModeChildCi({ epic_mode: true })).toEqual([]);
  });

  it("appends the fast-mode error in full completion validation", () => {
    // Arrange
    const state = {
      route_id: "large",
      epic_mode: true,
      fast_mode: true,
      child_ci: "per_child",
    };

    // Act
    const errors = validateOrchestratorStateText(JSON.stringify(state), {
      requireComplete: true,
      routingMatrix: ROUTING_MATRIX,
    });

    // Assert
    expect(errors).toContain(FAST_MODE_CHILD_CI_ERROR);
  });
});
