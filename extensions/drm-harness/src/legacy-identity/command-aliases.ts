/**
 * Registrar of the deprecated command aliases (issue #1256).
 *
 * Each old `drmCopilotExtension.` command id is registered as an alias that
 * forwards its arguments to the matching `drmHarnessExtension.` command and
 * returns that command's result, starts a non-modal deprecation warning without
 * awaiting it, and writes an output line. The aliases are not contributed in
 * `package.json`, so they stay out of the Command Palette. When the previous
 * extension is installed, registration is skipped entirely to avoid duplicate
 * command registrations, and one output line states the reason.
 */

import {
  LEGACY_COMMAND_IDS,
  LEGACY_EXTENSION_ID,
  type LegacyIdentityPair,
} from "./legacy-identity-map";

/** Injected host interactions of the alias registrar. */
export interface CommandAliasDependencies<TDisposable> {
  /** Returns the installed extension with the id, or `undefined`. */
  readonly getExtension: (extensionId: string) => unknown;
  readonly registerCommand: (
    commandId: string,
    handler: (...args: unknown[]) => unknown,
  ) => TDisposable;
  readonly executeCommand: (
    commandId: string,
    ...args: unknown[]
  ) => PromiseLike<unknown>;
  readonly showWarningMessage: (message: string) => PromiseLike<unknown>;
  readonly appendLine: (line: string) => void;
  /** The command pairs; defaults to `LEGACY_COMMAND_IDS`. */
  readonly pairs?: readonly LegacyIdentityPair[];
}

const LOG_TAG = "[drmHarnessExtension.legacyCommandAliases]";

/**
 * Registers one alias per legacy command id unless the previous extension is
 * installed.
 *
 * @param dependencies The injected host interactions.
 * @returns The alias disposables; empty when registration is skipped.
 */
export function registerLegacyCommandAliases<TDisposable>(
  dependencies: CommandAliasDependencies<TDisposable>,
): TDisposable[] {
  if (dependencies.getExtension(LEGACY_EXTENSION_ID) !== undefined) {
    dependencies.appendLine(
      `${LOG_TAG} skipped: ${LEGACY_EXTENSION_ID} is installed and owns the deprecated command ids.`,
    );
    return [];
  }
  const pairs = dependencies.pairs ?? LEGACY_COMMAND_IDS;
  return pairs.map((pair) =>
    dependencies.registerCommand(pair.oldId, (...args: unknown[]) => {
      void dependencies.showWarningMessage(
        `The command ${pair.oldId} is deprecated and will be removed in the next release; use ${pair.newId}.`,
      );
      dependencies.appendLine(
        `${LOG_TAG} ${pair.oldId} forwarded to ${pair.newId}`,
      );
      return dependencies.executeCommand(pair.newId, ...args);
    }),
  );
}
