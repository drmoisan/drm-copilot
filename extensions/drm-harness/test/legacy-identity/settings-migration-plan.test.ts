/**
 * Table-driven tests of the pure settings-migration planner (issue #1256,
 * AC-18 to AC-23). Every case runs over every pair of LEGACY_SETTINGS_KEYS.
 */

import { describe, expect, it } from "@jest/globals";

import { LEGACY_SETTINGS_KEYS } from "../../src/legacy-identity/legacy-identity-map";
import {
  planSettingsMigration,
  type MigrationOperation,
  type SettingInspection,
  type SettingsMigrationPlanInput,
} from "../../src/legacy-identity/settings-migration-plan";

interface PlanCase {
  readonly name: string;
  readonly oldInspection: SettingInspection | undefined;
  readonly newInspection: SettingInspection | undefined;
  readonly multiRootWorkspace: boolean;
  readonly globalMarkerPresent: boolean;
  readonly workspaceMarkerPresent: boolean;
  /** Expected operation shape per pair, without the key names. */
  readonly expected: ReadonlyArray<Record<string, unknown>>;
  readonly expectReportLine: boolean;
}

function buildInput(planCase: PlanCase): SettingsMigrationPlanInput {
  return {
    keys: LEGACY_SETTINGS_KEYS.map((pair) => ({
      pair,
      oldInspection: planCase.oldInspection,
      newInspection: planCase.newInspection,
    })),
    multiRootWorkspace: planCase.multiRootWorkspace,
    globalMarkerPresent: planCase.globalMarkerPresent,
    workspaceMarkerPresent: planCase.workspaceMarkerPresent,
  };
}

const NO_MARKERS = {
  multiRootWorkspace: false,
  globalMarkerPresent: false,
  workspaceMarkerPresent: false,
};

const CASES: readonly PlanCase[] = [
  {
    name: "AC-18: an old Global value with no new value produces a Global copy",
    oldInspection: { globalValue: "g-old" },
    newInspection: undefined,
    ...NO_MARKERS,
    expected: [
      { kind: "copy", scope: "global", value: "g-old" },
      { kind: "skip", scope: "workspace", reason: "old-key-unset" },
    ],
    expectReportLine: false,
  },
  {
    name: "AC-19: an old Workspace value with no new value produces a Workspace copy (single-folder workspace)",
    oldInspection: { workspaceValue: "w-old", workspaceFolderValue: "w-old" },
    newInspection: {},
    ...NO_MARKERS,
    expected: [
      { kind: "skip", scope: "global", reason: "old-key-unset" },
      { kind: "copy", scope: "workspace", value: "w-old" },
    ],
    expectReportLine: false,
  },
  {
    name: "AC-20: a new value with no old value produces no copy",
    oldInspection: {},
    newInspection: { globalValue: "g-new", workspaceValue: "w-new" },
    ...NO_MARKERS,
    expected: [
      { kind: "skip", scope: "global", reason: "old-key-unset" },
      { kind: "skip", scope: "workspace", reason: "old-key-unset" },
    ],
    expectReportLine: false,
  },
  {
    name: "AC-21: both values set produces skip with reason new-key-set",
    oldInspection: { globalValue: "g-old", workspaceValue: "w-old" },
    newInspection: { globalValue: "g-new", workspaceValue: "w-new" },
    ...NO_MARKERS,
    expected: [
      { kind: "skip", scope: "global", reason: "new-key-set" },
      { kind: "skip", scope: "workspace", reason: "new-key-set" },
    ],
    expectReportLine: false,
  },
  {
    name: "AC-22: a multi-root folder value produces skip folder-window-scope and a report line",
    oldInspection: { workspaceFolderValue: "f-old" },
    newInspection: undefined,
    ...NO_MARKERS,
    multiRootWorkspace: true,
    expected: [
      { kind: "skip", scope: "global", reason: "old-key-unset" },
      { kind: "skip", scope: "workspace", reason: "old-key-unset" },
      {
        kind: "skip",
        scope: "workspaceFolder",
        reason: "folder-window-scope",
      },
    ],
    expectReportLine: true,
  },
  {
    name: "AC-23: present markers produce only skip already-migrated",
    oldInspection: {
      globalValue: "g-old",
      workspaceValue: "w-old",
      workspaceFolderValue: "f-old",
    },
    newInspection: undefined,
    multiRootWorkspace: true,
    globalMarkerPresent: true,
    workspaceMarkerPresent: true,
    expected: [
      { kind: "skip", scope: "global", reason: "already-migrated" },
      { kind: "skip", scope: "workspace", reason: "already-migrated" },
    ],
    expectReportLine: false,
  },
  {
    name: "a present Global marker skips only the Global scope",
    oldInspection: { globalValue: "g-old", workspaceValue: "w-old" },
    newInspection: undefined,
    ...NO_MARKERS,
    globalMarkerPresent: true,
    expected: [
      { kind: "skip", scope: "global", reason: "already-migrated" },
      { kind: "copy", scope: "workspace", value: "w-old" },
    ],
    expectReportLine: false,
  },
];

function withoutKeys(operation: MigrationOperation): Record<string, unknown> {
  return Object.fromEntries(
    Object.entries(operation).filter(
      ([field]) => field !== "oldKey" && field !== "newKey",
    ),
  );
}

describe("planSettingsMigration", () => {
  it("covers exactly three settings pairs", () => {
    expect(LEGACY_SETTINGS_KEYS).toHaveLength(3);
  });

  it.each(CASES.map((planCase) => [planCase.name, planCase] as const))(
    "%s",
    (_name, planCase) => {
      // Act
      const plan = planSettingsMigration(buildInput(planCase));

      // Assert: the operations of every pair, in pair order.
      const perPair = planCase.expected.length;
      expect(plan.operations).toHaveLength(
        perPair * LEGACY_SETTINGS_KEYS.length,
      );
      LEGACY_SETTINGS_KEYS.forEach((pair, index) => {
        const slice = plan.operations.slice(
          index * perPair,
          (index + 1) * perPair,
        );
        for (const operation of slice) {
          expect(operation.oldKey).toBe(pair.oldId);
          expect(operation.newKey).toBe(pair.newId);
        }
        expect(slice.map(withoutKeys)).toEqual(planCase.expected);
      });

      // Assert: one report line per pair naming the key, or none.
      if (planCase.expectReportLine) {
        expect(plan.reportLines).toHaveLength(LEGACY_SETTINGS_KEYS.length);
        LEGACY_SETTINGS_KEYS.forEach((pair, index) => {
          expect(plan.reportLines[index]).toContain(pair.oldId);
        });
      } else {
        expect(plan.reportLines).toEqual([]);
      }
    },
  );

  it("a single-folder workspace never produces a folder-window-scope skip", () => {
    // Arrange: a folder value in a single-folder workspace.
    const plan = planSettingsMigration(
      buildInput({
        name: "single-folder",
        oldInspection: { workspaceValue: "w", workspaceFolderValue: "w" },
        newInspection: undefined,
        ...NO_MARKERS,
        expected: [],
        expectReportLine: false,
      }),
    );

    // Assert
    expect(plan.operations.length).toBeGreaterThan(0);
    expect(
      plan.operations.some(
        (operation) =>
          operation.kind === "skip" &&
          operation.reason === "folder-window-scope",
      ),
    ).toBe(false);
    expect(plan.reportLines).toEqual([]);
  });
});
