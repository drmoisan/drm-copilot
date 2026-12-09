/**
 * Tests of the settings-migration adapter (issue #1256): copies at the Global
 * and Workspace targets, folder-level reporting, run-once markers, rejection
 * handling, and the rule that old keys are never written.
 */

import { afterEach, describe, expect, it, jest } from "@jest/globals";

import {
  LEGACY_COMMAND_PREFIX,
  LEGACY_SETTINGS_KEYS,
  SETTINGS_MIGRATION_MARKER_KEY,
} from "../../src/legacy-identity/legacy-identity-map";
import {
  runSettingsMigration,
  type MigrationMemento,
  type SettingsMigrationDependencies,
} from "../../src/legacy-identity/settings-migration";
import type { SettingInspection } from "../../src/legacy-identity/settings-migration-plan";

/** Mirrors the numeric values of `vscode.ConfigurationTarget`. */
const ConfigurationTarget = {
  Global: 1,
  Workspace: 2,
  WorkspaceFolder: 3,
} as const;

interface UpdateCall {
  readonly key: string;
  readonly value: unknown;
  readonly target: number;
}

interface HarnessOptions {
  readonly values?: Readonly<Record<string, SettingInspection>>;
  readonly workspaceFile?: unknown;
  readonly globalStore?: Map<string, unknown>;
  readonly workspaceStore?: Map<string, unknown>;
  readonly update?: (
    key: string,
    value: unknown,
    target: number,
  ) => PromiseLike<void>;
}

interface Harness {
  readonly dependencies: SettingsMigrationDependencies<number>;
  readonly updates: UpdateCall[];
  readonly lines: string[];
  readonly events: string[];
  readonly globalStore: Map<string, unknown>;
  readonly workspaceStore: Map<string, unknown>;
}

function createMemento(
  name: string,
  store: Map<string, unknown>,
  events: string[],
): MigrationMemento {
  return {
    get: (key) => store.get(key),
    update: (key, value) => {
      events.push(`marker:${name}`);
      store.set(key, value);
      return Promise.resolve();
    },
  };
}

function createHarness(options: HarnessOptions = {}): Harness {
  const updates: UpdateCall[] = [];
  const lines: string[] = [];
  const events: string[] = [];
  const globalStore = options.globalStore ?? new Map<string, unknown>();
  const workspaceStore = options.workspaceStore ?? new Map<string, unknown>();
  const values = options.values ?? {};
  const write = options.update ?? (() => Promise.resolve());
  const dependencies: SettingsMigrationDependencies<number> = {
    inspect: (key) => values[key],
    update: (key, value, target) => {
      updates.push({ key, value, target });
      events.push(`update:${key}@${String(target)}`);
      return write(key, value, target);
    },
    globalState: createMemento("global", globalStore, events),
    workspaceState: createMemento("workspace", workspaceStore, events),
    workspaceFile: options.workspaceFile,
    targets: {
      global: ConfigurationTarget.Global,
      workspace: ConfigurationTarget.Workspace,
    },
    appendLine: (line) => {
      lines.push(line);
    },
  };
  return { dependencies, updates, lines, events, globalStore, workspaceStore };
}

const FIRST = LEGACY_SETTINGS_KEYS[0];

function firstPair(): { oldId: string; newId: string } {
  if (FIRST === undefined) {
    throw new Error("LEGACY_SETTINGS_KEYS is empty.");
  }
  return FIRST;
}

function oldValuesAtBothTargets(): Record<string, SettingInspection> {
  return Object.fromEntries(
    LEGACY_SETTINGS_KEYS.map((pair) => [
      pair.oldId,
      { globalValue: `g:${pair.oldId}`, workspaceValue: `w:${pair.oldId}` },
    ]),
  );
}

describe("runSettingsMigration", () => {
  afterEach(() => {
    jest.resetAllMocks();
  });

  it("US-AC-1: copies an old Global value to the new key at ConfigurationTarget.Global", async () => {
    // Arrange
    const pair = firstPair();
    const harness = createHarness({
      values: { [pair.oldId]: { globalValue: "g-old" } },
    });

    // Act
    await runSettingsMigration(harness.dependencies);

    // Assert
    expect(harness.updates).toEqual([
      { key: pair.newId, value: "g-old", target: ConfigurationTarget.Global },
    ]);
  });

  it("US-AC-2: copies an old Workspace value to the new key at ConfigurationTarget.Workspace", async () => {
    // Arrange
    const pair = firstPair();
    const harness = createHarness({
      values: { [pair.oldId]: { workspaceValue: "w-old" } },
    });

    // Act
    await runSettingsMigration(harness.dependencies);

    // Assert
    expect(harness.updates).toEqual([
      {
        key: pair.newId,
        value: "w-old",
        target: ConfigurationTarget.Workspace,
      },
    ]);
  });

  it("US-AC-3: leaves the new value unchanged when both values are set", async () => {
    // Arrange
    const pair = firstPair();
    const harness = createHarness({
      values: {
        [pair.oldId]: { globalValue: "g-old", workspaceValue: "w-old" },
        [pair.newId]: { globalValue: "g-new", workspaceValue: "w-new" },
      },
    });

    // Act
    await runSettingsMigration(harness.dependencies);

    // Assert
    expect(harness.updates).toEqual([]);
  });

  it("US-AC-4: reports a multi-root folder value and writes no folder-level value", async () => {
    // Arrange
    const pair = firstPair();
    const harness = createHarness({
      values: { [pair.oldId]: { workspaceFolderValue: "f-old" } },
      workspaceFile: { fsPath: "C:/repo/project.code-workspace" },
    });

    // Act
    await runSettingsMigration(harness.dependencies);

    // Assert
    const reported = harness.lines.filter(
      (line) => line.includes(pair.oldId) && line.includes("not migrated"),
    );
    expect(reported).toHaveLength(1);
    expect(
      harness.updates.some(
        (call) => call.target === ConfigurationTarget.WorkspaceFolder,
      ),
    ).toBe(false);
    expect(harness.updates).toEqual([]);
  });

  it("AC-24 and US-AC-7: never writes an old drmCopilotExtension. key", async () => {
    // Arrange
    const harness = createHarness({ values: oldValuesAtBothTargets() });

    // Act
    await runSettingsMigration(harness.dependencies);

    // Assert
    expect(harness.updates.length).toBeGreaterThan(0);
    for (const call of harness.updates) {
      expect(call.key.startsWith(LEGACY_COMMAND_PREFIX)).toBe(false);
    }
  });

  it("AC-25: writes each marker under its exact key to its own memento only after every update of that scope succeeds", async () => {
    // Arrange: the Global updates stay pending until released.
    let release: () => void = () => undefined;
    const pending = new Promise<void>((resolve) => {
      release = resolve;
    });
    const harness = createHarness({
      values: oldValuesAtBothTargets(),
      update: (_key, _value, target) =>
        target === ConfigurationTarget.Global ? pending : Promise.resolve(),
    });

    // Act: start the migration and observe the stores while updates pend.
    const migration = runSettingsMigration(harness.dependencies);
    await Promise.resolve();
    const globalMarkerWhilePending = harness.globalStore.get(
      SETTINGS_MIGRATION_MARKER_KEY,
    );
    release();
    await migration;

    // Assert
    expect(globalMarkerWhilePending).toBeUndefined();
    expect(SETTINGS_MIGRATION_MARKER_KEY).toBe(
      "drmHarnessExtension.settingsMigration.v1",
    );
    expect(harness.globalStore.get(SETTINGS_MIGRATION_MARKER_KEY)).toBe(true);
    expect(harness.workspaceStore.get(SETTINGS_MIGRATION_MARKER_KEY)).toBe(
      true,
    );
    const lastGlobalUpdate = harness.events.lastIndexOf(
      `update:${LEGACY_SETTINGS_KEYS[LEGACY_SETTINGS_KEYS.length - 1]?.newId ?? ""}@1`,
    );
    const lastWorkspaceUpdate = harness.events.lastIndexOf(
      `update:${LEGACY_SETTINGS_KEYS[LEGACY_SETTINGS_KEYS.length - 1]?.newId ?? ""}@2`,
    );
    expect(lastGlobalUpdate).toBeGreaterThanOrEqual(0);
    expect(harness.events.indexOf("marker:global")).toBeGreaterThan(
      lastGlobalUpdate,
    );
    expect(harness.events.indexOf("marker:workspace")).toBeGreaterThan(
      lastWorkspaceUpdate,
    );
  });

  it("AC-26 and US-AC-6: logs a rejected update with key and target, leaves that marker unset, and retries on the next run", async () => {
    // Arrange: the first Global write is rejected once.
    const pair = firstPair();
    let rejectGlobal = true;
    const globalStore = new Map<string, unknown>();
    const workspaceStore = new Map<string, unknown>();
    const update = (
      key: string,
      _value: unknown,
      target: number,
    ): PromiseLike<void> =>
      rejectGlobal &&
      key === pair.newId &&
      target === ConfigurationTarget.Global
        ? Promise.reject(new Error("write denied"))
        : Promise.resolve();
    const values = { [pair.oldId]: { globalValue: "g-old" } };
    const first = createHarness({
      values,
      globalStore,
      workspaceStore,
      update,
    });

    // Act: first run fails the Global write.
    await runSettingsMigration(first.dependencies);

    // Assert
    const failure = first.lines.filter(
      (line) =>
        line.includes(pair.newId) &&
        line.includes("Global") &&
        line.includes("write denied"),
    );
    expect(failure).toHaveLength(1);
    expect(globalStore.has(SETTINGS_MIGRATION_MARKER_KEY)).toBe(false);
    expect(workspaceStore.get(SETTINGS_MIGRATION_MARKER_KEY)).toBe(true);

    // Act: the next run retries the Global scope.
    rejectGlobal = false;
    const second = createHarness({
      values,
      globalStore,
      workspaceStore,
      update,
    });
    await runSettingsMigration(second.dependencies);

    // Assert
    expect(second.updates).toEqual([
      { key: pair.newId, value: "g-old", target: ConfigurationTarget.Global },
    ]);
    expect(globalStore.get(SETTINGS_MIGRATION_MARKER_KEY)).toBe(true);
  });

  it("US-AC-5: a second run after a successful migration performs no update", async () => {
    // Arrange
    const globalStore = new Map<string, unknown>();
    const workspaceStore = new Map<string, unknown>();
    const values = oldValuesAtBothTargets();
    await runSettingsMigration(
      createHarness({ values, globalStore, workspaceStore }).dependencies,
    );
    const second = createHarness({ values, globalStore, workspaceStore });

    // Act
    await runSettingsMigration(second.dependencies);

    // Assert
    expect(second.updates).toEqual([]);
  });

  it("rejects when inspect throws", async () => {
    // Arrange
    const harness = createHarness();
    const dependencies: SettingsMigrationDependencies<number> = {
      ...harness.dependencies,
      inspect: () => {
        throw new Error("inspect unavailable");
      },
    };

    // Act and Assert
    await expect(runSettingsMigration(dependencies)).rejects.toThrow(
      "inspect unavailable",
    );
    expect(harness.globalStore.size).toBe(0);
  });
});
