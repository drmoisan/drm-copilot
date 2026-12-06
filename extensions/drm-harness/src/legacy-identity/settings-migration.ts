/**
 * Adapter that applies the legacy settings migration (issue #1256).
 *
 * Every host interaction is injected: `inspect` and `update` of the
 * configuration, the two run-once mementos, the workspace file, the two
 * configuration targets, and an output line writer. The adapter plans with
 * `planSettingsMigration`, copies each planned value to its new key, and writes
 * the run-once marker of a scope only after every update of that scope
 * succeeded. Old keys are never written or cleared.
 */

import {
  LEGACY_SETTINGS_KEYS,
  SETTINGS_MIGRATION_MARKER_KEY,
  type LegacyIdentityPair,
} from "./legacy-identity-map";
import {
  planSettingsMigration,
  type CopyOperation,
  type MigrationScope,
  type SettingInspection,
} from "./settings-migration-plan";

/** The subset of a VS Code `Memento` the migration uses. */
export interface MigrationMemento {
  get(key: string): unknown;
  update(key: string, value: unknown): PromiseLike<void>;
}

/** Injected host interactions of the settings migration. */
export interface SettingsMigrationDependencies<TTarget> {
  /** Returns the `inspect` result of a full settings key. */
  readonly inspect: (key: string) => SettingInspection | undefined;
  /** Writes a full settings key at a configuration target. */
  readonly update: (
    key: string,
    value: unknown,
    target: TTarget,
  ) => PromiseLike<void>;
  readonly globalState: MigrationMemento;
  readonly workspaceState: MigrationMemento;
  /** `workspace.workspaceFile`; defined only in a multi-root workspace. */
  readonly workspaceFile: unknown;
  /** The configuration targets of the Global and Workspace scopes. */
  readonly targets: { readonly global: TTarget; readonly workspace: TTarget };
  readonly appendLine: (line: string) => void;
  /** The settings pairs; defaults to `LEGACY_SETTINGS_KEYS`. */
  readonly pairs?: readonly LegacyIdentityPair[];
}

const LOG_TAG = "[drmHarnessExtension.settingsMigration]";

const SCOPE_LABEL: Readonly<Record<MigrationScope, string>> = {
  global: "Global",
  workspace: "Workspace",
};

function describeError(error: unknown): string {
  return error instanceof Error ? error.message : String(error);
}

async function applyCopy<TTarget>(
  dependencies: SettingsMigrationDependencies<TTarget>,
  operation: CopyOperation,
  target: TTarget,
): Promise<boolean> {
  const label = SCOPE_LABEL[operation.scope];
  try {
    await dependencies.update(operation.newKey, operation.value, target);
  } catch (error: unknown) {
    // Only the configuration write is guarded: a rejected update is logged
    // with its key and target, and the scope marker stays unset for a retry.
    dependencies.appendLine(
      `${LOG_TAG} failed to copy ${operation.oldKey} to ${operation.newKey} at ${label}: ${describeError(error)}`,
    );
    return false;
  }
  dependencies.appendLine(
    `${LOG_TAG} copied ${operation.oldKey} to ${operation.newKey} at ${label}`,
  );
  return true;
}

async function migrateScope<TTarget>(
  dependencies: SettingsMigrationDependencies<TTarget>,
  scope: MigrationScope,
  copies: readonly CopyOperation[],
  markerPresent: boolean,
): Promise<void> {
  if (markerPresent) {
    return;
  }
  const target =
    scope === "global"
      ? dependencies.targets.global
      : dependencies.targets.workspace;
  let allSucceeded = true;
  for (const operation of copies) {
    const succeeded = await applyCopy(dependencies, operation, target);
    allSucceeded = allSucceeded && succeeded;
  }
  if (!allSucceeded) {
    return;
  }
  const memento =
    scope === "global" ? dependencies.globalState : dependencies.workspaceState;
  await memento.update(SETTINGS_MIGRATION_MARKER_KEY, true);
}

/**
 * Runs the legacy settings migration once per scope.
 *
 * @param dependencies The injected host interactions.
 * @returns A promise that settles when both scopes are processed. It rejects
 *          only when a non-`update` interaction (for example `inspect`) fails.
 */
export async function runSettingsMigration<TTarget>(
  dependencies: SettingsMigrationDependencies<TTarget>,
): Promise<void> {
  const pairs = dependencies.pairs ?? LEGACY_SETTINGS_KEYS;
  const globalMarkerPresent =
    dependencies.globalState.get(SETTINGS_MIGRATION_MARKER_KEY) !== undefined;
  const workspaceMarkerPresent =
    dependencies.workspaceState.get(SETTINGS_MIGRATION_MARKER_KEY) !==
    undefined;
  const plan = planSettingsMigration({
    keys: pairs.map((pair) => ({
      pair,
      oldInspection: dependencies.inspect(pair.oldId),
      newInspection: dependencies.inspect(pair.newId),
    })),
    multiRootWorkspace: dependencies.workspaceFile !== undefined,
    globalMarkerPresent,
    workspaceMarkerPresent,
  });
  for (const line of plan.reportLines) {
    dependencies.appendLine(`${LOG_TAG} ${line}`);
  }
  const copiesFor = (scope: MigrationScope): CopyOperation[] =>
    plan.operations.filter(
      (operation): operation is CopyOperation =>
        operation.kind === "copy" && operation.scope === scope,
    );
  await migrateScope(
    dependencies,
    "global",
    copiesFor("global"),
    globalMarkerPresent,
  );
  await migrateScope(
    dependencies,
    "workspace",
    copiesFor("workspace"),
    workspaceMarkerPresent,
  );
}
