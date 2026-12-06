/**
 * Pure planner of the legacy settings migration (issue #1256).
 *
 * Given the `inspect` results of every old and new settings key, the workspace
 * kind, and the two run-once marker flags, the planner decides for each key and
 * each target whether the old value is copied to the new key or skipped, and
 * with which reason. It performs no I/O and imports nothing from `vscode`; the
 * adapter in `settings-migration.ts` applies the plan.
 */

import type { LegacyIdentityPair } from "./legacy-identity-map";

/** The value fields of a `WorkspaceConfiguration.inspect` result. */
export interface SettingInspection {
  readonly globalValue?: unknown;
  readonly workspaceValue?: unknown;
  readonly workspaceFolderValue?: unknown;
}

/** One settings pair with the `inspect` results of its two keys. */
export interface SettingsKeyInspection {
  readonly pair: LegacyIdentityPair;
  readonly oldInspection: SettingInspection | undefined;
  readonly newInspection: SettingInspection | undefined;
}

/** Inputs of the planner. */
export interface SettingsMigrationPlanInput {
  readonly keys: readonly SettingsKeyInspection[];
  /** True when `workspace.workspaceFile` is defined (a multi-root workspace). */
  readonly multiRootWorkspace: boolean;
  readonly globalMarkerPresent: boolean;
  readonly workspaceMarkerPresent: boolean;
}

/** The two targets the migration writes. */
export type MigrationScope = "global" | "workspace";

/** Why a key is not copied at a target. */
export type MigrationSkipReason =
  "new-key-set" | "old-key-unset" | "folder-window-scope" | "already-migrated";

/** Copy the old value to the new key at one target. */
export interface CopyOperation {
  readonly kind: "copy";
  readonly scope: MigrationScope;
  readonly oldKey: string;
  readonly newKey: string;
  readonly value: unknown;
}

/** Leave one key at one target (or folder level) unwritten. */
export interface SkipOperation {
  readonly kind: "skip";
  readonly scope: MigrationScope | "workspaceFolder";
  readonly oldKey: string;
  readonly newKey: string;
  readonly reason: MigrationSkipReason;
}

export type MigrationOperation = CopyOperation | SkipOperation;

/** The planner result: operations in key order and report lines. */
export interface SettingsMigrationPlan {
  readonly operations: readonly MigrationOperation[];
  readonly reportLines: readonly string[];
}

const SCOPES: readonly MigrationScope[] = ["global", "workspace"];

function valueAt(
  inspection: SettingInspection | undefined,
  scope: MigrationScope,
): unknown {
  return scope === "global"
    ? inspection?.globalValue
    : inspection?.workspaceValue;
}

function planScope(
  key: SettingsKeyInspection,
  scope: MigrationScope,
  markerPresent: boolean,
): MigrationOperation {
  const oldKey = key.pair.oldId;
  const newKey = key.pair.newId;
  if (markerPresent) {
    return { kind: "skip", scope, oldKey, newKey, reason: "already-migrated" };
  }
  const oldValue = valueAt(key.oldInspection, scope);
  if (oldValue === undefined) {
    return { kind: "skip", scope, oldKey, newKey, reason: "old-key-unset" };
  }
  if (valueAt(key.newInspection, scope) !== undefined) {
    return { kind: "skip", scope, oldKey, newKey, reason: "new-key-set" };
  }
  return { kind: "copy", scope, oldKey, newKey, value: oldValue };
}

/**
 * Plans the migration of every legacy settings key.
 *
 * Copy rule per key and target: copy only when the old value is defined and
 * the new value is undefined; a target whose run-once marker is present is
 * skipped. In a multi-root workspace an old folder-level value is reported and
 * never written, because the keys are window-scoped.
 *
 * @param input The inspections, the workspace kind, and the marker flags.
 * @returns The operations and the report lines.
 */
export function planSettingsMigration(
  input: SettingsMigrationPlanInput,
): SettingsMigrationPlan {
  const operations: MigrationOperation[] = [];
  const reportLines: string[] = [];
  for (const key of input.keys) {
    for (const scope of SCOPES) {
      const markerPresent =
        scope === "global"
          ? input.globalMarkerPresent
          : input.workspaceMarkerPresent;
      operations.push(planScope(key, scope, markerPresent));
    }
    // A folder-level value cannot be written for a window-scoped key, so it is
    // reported, and only while the workspace scope has not been migrated yet.
    if (
      input.multiRootWorkspace &&
      !input.workspaceMarkerPresent &&
      key.oldInspection?.workspaceFolderValue !== undefined
    ) {
      operations.push({
        kind: "skip",
        scope: "workspaceFolder",
        oldKey: key.pair.oldId,
        newKey: key.pair.newId,
        reason: "folder-window-scope",
      });
      reportLines.push(
        `Folder-level value of ${key.pair.oldId} was not migrated: ${key.pair.newId} is window-scoped; set it in user or workspace settings.`,
      );
    }
  }
  return { operations, reportLines };
}
