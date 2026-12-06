/**
 * Shared in-memory doubles for tests that activate the extension or the
 * legacy-identity support (issue #1256): mementos, an `inspect`-capable
 * configuration, the `ConfigurationTarget` values, `getExtension`, and the
 * workspace file. No double touches the filesystem.
 */

import { jest } from "@jest/globals";

import type { SettingInspection } from "../../src/legacy-identity/settings-migration-plan";

/** Mirrors the numeric values of `vscode.ConfigurationTarget`. */
export const TEST_CONFIGURATION_TARGET = {
  Global: 1,
  Workspace: 2,
  WorkspaceFolder: 3,
} as const;

/** An in-memory `Memento` with an inspectable store. */
export interface InMemoryMemento {
  readonly store: Map<string, unknown>;
  get(key: string): unknown;
  update(key: string, value: unknown): Promise<void>;
  keys(): readonly string[];
}

/** Creates an in-memory `Memento`. */
export function createInMemoryMemento(): InMemoryMemento {
  const store = new Map<string, unknown>();
  return {
    store,
    get: (key) => store.get(key),
    update: (key, value) => {
      store.set(key, value);
      return Promise.resolve();
    },
    keys: () => [...store.keys()],
  };
}

/** One recorded configuration update. */
export interface RecordedUpdate {
  readonly key: string;
  readonly value: unknown;
  readonly target: unknown;
}

/** An `inspect`-capable configuration double with recorded updates. */
export interface InspectableConfiguration {
  readonly values: Map<string, SettingInspection>;
  readonly updates: RecordedUpdate[];
  get<T>(key: string): T | undefined;
  inspect(key: string): SettingInspection | undefined;
  update(key: string, value: unknown, target?: unknown): Promise<void>;
}

/**
 * Creates a configuration double whose `inspect` reads the supplied values.
 *
 * @param values Initial `inspect` results by full settings key.
 */
export function createInspectableConfiguration(
  values: Readonly<Record<string, SettingInspection>> = {},
): InspectableConfiguration {
  const store = new Map<string, SettingInspection>(Object.entries(values));
  const updates: RecordedUpdate[] = [];
  return {
    values: store,
    updates,
    get: () => undefined,
    inspect: (key) => store.get(key),
    update: (key, value, target) => {
      updates.push({ key, value, target });
      return Promise.resolve();
    },
  };
}

/** The two mementos an `ExtensionContext` double needs. */
export interface ContextMementos {
  readonly globalState: InMemoryMemento;
  readonly workspaceState: InMemoryMemento;
}

/** Creates the `globalState` and `workspaceState` of a context double. */
export function createContextMementos(): ContextMementos {
  return {
    globalState: createInMemoryMemento(),
    workspaceState: createInMemoryMemento(),
  };
}

/**
 * Creates a `getExtension` double that reports the listed extension ids as
 * installed.
 *
 * @param installedIds The extension ids to report as installed.
 */
export function createGetExtension(
  installedIds: readonly string[] = [],
): jest.Mock<(extensionId: string) => unknown> {
  return jest.fn((extensionId: string): unknown =>
    installedIds.includes(extensionId) ? { id: extensionId } : undefined,
  );
}
