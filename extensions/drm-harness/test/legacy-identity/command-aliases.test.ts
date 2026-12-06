/**
 * Tests of the deprecated command-alias registrar (issue #1256, AC-28 to
 * AC-30, AC-32, US-AC-8, US-AC-9). Every case iterates every pair of
 * LEGACY_COMMAND_IDS.
 */

import { afterEach, describe, expect, it, jest } from "@jest/globals";

import {
  LEGACY_COMMAND_IDS,
  LEGACY_EXTENSION_ID,
} from "../../src/legacy-identity/legacy-identity-map";
import {
  registerLegacyCommandAliases,
  type CommandAliasDependencies,
} from "../../src/legacy-identity/command-aliases";

type Handler = (...args: unknown[]) => unknown;

interface FakeDisposable {
  readonly id: string;
}

interface Harness {
  readonly dependencies: CommandAliasDependencies<FakeDisposable>;
  readonly handlers: Map<string, Handler>;
  readonly lines: string[];
  readonly executeCommand: jest.Mock<
    (commandId: string, ...args: unknown[]) => PromiseLike<unknown>
  >;
  readonly showWarningMessage: jest.Mock<
    (...args: unknown[]) => PromiseLike<unknown>
  >;
  readonly getExtension: jest.Mock<(extensionId: string) => unknown>;
}

function createHarness(legacyInstalled: boolean): Harness {
  const handlers = new Map<string, Handler>();
  const lines: string[] = [];
  const executeCommand = jest.fn(
    (commandId: string, ...args: unknown[]): PromiseLike<unknown> =>
      Promise.resolve({ commandId, args }),
  );
  // The warning never settles, so an awaited warning would block the alias.
  const showWarningMessage = jest.fn<
    (...args: unknown[]) => PromiseLike<unknown>
  >(() => new Promise<unknown>(() => undefined));
  const getExtension = jest.fn((extensionId: string): unknown =>
    legacyInstalled && extensionId === LEGACY_EXTENSION_ID
      ? { id: extensionId }
      : undefined,
  );
  const dependencies: CommandAliasDependencies<FakeDisposable> = {
    getExtension,
    registerCommand: (commandId, handler) => {
      handlers.set(commandId, handler);
      return { id: commandId };
    },
    executeCommand,
    showWarningMessage: (message) => showWarningMessage(message),
    appendLine: (line) => {
      lines.push(line);
    },
  };
  return {
    dependencies,
    handlers,
    lines,
    executeCommand,
    showWarningMessage,
    getExtension,
  };
}

function handlerFor(harness: Harness, commandId: string): Handler {
  const handler = harness.handlers.get(commandId);
  if (handler === undefined) {
    throw new Error(`No alias registered for ${commandId}`);
  }
  return handler;
}

describe("registerLegacyCommandAliases", () => {
  afterEach(() => {
    jest.resetAllMocks();
  });

  it("registers one alias per legacy command id when the legacy extension is absent", () => {
    // Arrange
    const harness = createHarness(false);

    // Act
    const disposables = registerLegacyCommandAliases(harness.dependencies);

    // Assert
    expect(LEGACY_COMMAND_IDS.length).toBeGreaterThan(0);
    expect(harness.getExtension).toHaveBeenCalledWith(LEGACY_EXTENSION_ID);
    expect(disposables).toEqual(
      LEGACY_COMMAND_IDS.map((pair) => ({ id: pair.oldId })),
    );
  });

  it("AC-28 and US-AC-8: every alias forwards its arguments to the new id and returns the new command's result", async () => {
    // Arrange
    const harness = createHarness(false);
    registerLegacyCommandAliases(harness.dependencies);

    // Assert
    expect(LEGACY_COMMAND_IDS.length).toBeGreaterThan(0);
    for (const pair of LEGACY_COMMAND_IDS) {
      const result = await handlerFor(harness, pair.oldId)(1, "two", {
        three: 3,
      });
      expect(harness.executeCommand).toHaveBeenLastCalledWith(
        pair.newId,
        1,
        "two",
        { three: 3 },
      );
      expect(result).toEqual({
        commandId: pair.newId,
        args: [1, "two", { three: 3 }],
      });
    }
  });

  it("AC-29 and US-AC-9: every alias shows a non-modal warning naming the old and new id without awaiting it", async () => {
    // Arrange
    const harness = createHarness(false);
    registerLegacyCommandAliases(harness.dependencies);

    // Assert: each alias resolves although its warning never settles.
    expect(LEGACY_COMMAND_IDS.length).toBeGreaterThan(0);
    for (const pair of LEGACY_COMMAND_IDS) {
      await handlerFor(harness, pair.oldId)();
      const call = harness.showWarningMessage.mock.lastCall;
      expect(call).toHaveLength(1);
      const message = String(call?.[0]);
      expect(message).toContain(pair.oldId);
      expect(message).toContain(pair.newId);
      expect(call).not.toContainEqual(expect.objectContaining({ modal: true }));
    }
    expect(harness.showWarningMessage).toHaveBeenCalledTimes(
      LEGACY_COMMAND_IDS.length,
    );
  });

  it("AC-30: every alias writes an output-channel line", async () => {
    // Arrange
    const harness = createHarness(false);
    registerLegacyCommandAliases(harness.dependencies);

    // Assert
    expect(LEGACY_COMMAND_IDS.length).toBeGreaterThan(0);
    for (const pair of LEGACY_COMMAND_IDS) {
      const before = harness.lines.length;
      await handlerFor(harness, pair.oldId)();
      expect(harness.lines).toHaveLength(before + 1);
      expect(harness.lines[before]).toContain(pair.oldId);
    }
  });

  it("AC-32: registers no alias and writes exactly one reason line when the legacy extension is installed", () => {
    // Arrange
    const harness = createHarness(true);

    // Act
    const disposables = registerLegacyCommandAliases(harness.dependencies);

    // Assert
    expect(disposables).toEqual([]);
    expect(harness.handlers.size).toBe(0);
    expect(harness.lines).toHaveLength(1);
    expect(harness.lines[0]).toContain(LEGACY_EXTENSION_ID);
  });
});
