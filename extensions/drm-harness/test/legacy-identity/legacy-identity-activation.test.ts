/**
 * Tests of the legacy-identity activation entry (issue #1256): the settings
 * migration runs whether or not the legacy extension is installed, and one
 * alias disposable is returned per legacy command id when it is absent.
 */

import { afterEach, describe, expect, it, jest } from "@jest/globals";

import {
  activateLegacyIdentity,
  type LegacyIdentityHost,
} from "../../src/legacy-identity/legacy-identity-activation";
import {
  LEGACY_COMMAND_IDS,
  LEGACY_EXTENSION_ID,
  LEGACY_SETTINGS_KEYS,
  SETTINGS_MIGRATION_MARKER_KEY,
} from "../../src/legacy-identity/legacy-identity-map";
import {
  TEST_CONFIGURATION_TARGET,
  createContextMementos,
  createGetExtension,
  createInspectableConfiguration,
  type InspectableConfiguration,
} from "./activation-test-doubles";

interface FakeDisposable {
  readonly commandId: string;
}

interface Fixture {
  readonly host: LegacyIdentityHost<FakeDisposable>;
  readonly configuration: InspectableConfiguration;
  readonly lines: string[];
}

function firstSettingsPair(): { oldId: string; newId: string } {
  const pair = LEGACY_SETTINGS_KEYS[0];
  if (pair === undefined) {
    throw new Error("LEGACY_SETTINGS_KEYS is empty.");
  }
  return pair;
}

function createFixture(legacyInstalled: boolean): Fixture {
  const pair = firstSettingsPair();
  const configuration = createInspectableConfiguration({
    [pair.oldId]: { globalValue: "C:/scripts/pre.ps1" },
  });
  const lines: string[] = [];
  const host: LegacyIdentityHost<FakeDisposable> = {
    workspace: {
      getConfiguration: () => configuration,
      workspaceFile: undefined,
    },
    extensions: {
      getExtension: createGetExtension(
        legacyInstalled ? [LEGACY_EXTENSION_ID] : [],
      ),
    },
    commands: {
      registerCommand: (commandId) => ({ commandId }),
      executeCommand: () => Promise.resolve(undefined),
    },
    window: {
      showWarningMessage: () => Promise.resolve(undefined),
    },
    ConfigurationTarget: TEST_CONFIGURATION_TARGET,
  };
  return { host, configuration, lines };
}

function activate(fixture: Fixture) {
  const mementos = createContextMementos();
  const result = activateLegacyIdentity({
    host: fixture.host,
    globalState: mementos.globalState,
    workspaceState: mementos.workspaceState,
    output: {
      appendLine: (line) => {
        fixture.lines.push(line);
      },
    },
  });
  return { result, mementos };
}

describe("activateLegacyIdentity", () => {
  afterEach(() => {
    jest.resetAllMocks();
  });

  it("runs the settings migration when the legacy extension is installed", async () => {
    // Arrange
    const fixture = createFixture(true);
    const pair = firstSettingsPair();

    // Act
    const { result, mementos } = activate(fixture);
    await result.migration;

    // Assert
    expect(fixture.configuration.updates).toEqual([
      {
        key: pair.newId,
        value: "C:/scripts/pre.ps1",
        target: TEST_CONFIGURATION_TARGET.Global,
      },
    ]);
    expect(mementos.globalState.get(SETTINGS_MIGRATION_MARKER_KEY)).toBe(true);
    expect(result.disposables).toEqual([]);
  });

  it("runs the settings migration when the legacy extension is absent", async () => {
    // Arrange
    const fixture = createFixture(false);
    const pair = firstSettingsPair();

    // Act
    const { result, mementos } = activate(fixture);
    await result.migration;

    // Assert
    expect(fixture.configuration.updates).toEqual([
      {
        key: pair.newId,
        value: "C:/scripts/pre.ps1",
        target: TEST_CONFIGURATION_TARGET.Global,
      },
    ]);
    expect(mementos.workspaceState.get(SETTINGS_MIGRATION_MARKER_KEY)).toBe(
      true,
    );
  });

  it("returns one alias disposable per legacy command id when the legacy extension is absent", async () => {
    // Arrange
    const fixture = createFixture(false);

    // Act
    const { result } = activate(fixture);
    await result.migration;

    // Assert
    expect(LEGACY_COMMAND_IDS.length).toBeGreaterThan(0);
    expect(result.disposables).toEqual(
      LEGACY_COMMAND_IDS.map((pair) => ({ commandId: pair.oldId })),
    );
  });
});
