/**
 * Activation entry of the legacy-identity support (issue #1256).
 *
 * `activate` in `src/extension.ts` calls `activateLegacyIdentity` once, after
 * every new command id is registered. The entry always starts the settings
 * migration and registers the deprecated command aliases (unless the previous
 * extension is installed). It returns the alias disposables, which `activate`
 * adds to `context.subscriptions`, together with the migration promise, which
 * `activate` discards with `void` and tests await.
 *
 * The host is injected as a structural subset of the `vscode` namespace, so
 * tests pass in-memory doubles and this module imports nothing from `vscode`.
 */

import { registerLegacyCommandAliases } from "./command-aliases";
import {
  runSettingsMigration,
  type MigrationMemento,
} from "./settings-migration";
import type { SettingInspection } from "./settings-migration-plan";

/** The subset of a `WorkspaceConfiguration` the migration uses. */
export interface LegacyIdentityConfiguration {
  inspect(key: string): SettingInspection | undefined;
  update(key: string, value: unknown, target: number): PromiseLike<void>;
}

/** The subset of the `vscode` namespace the legacy-identity support uses. */
export interface LegacyIdentityHost<TDisposable> {
  readonly workspace: {
    getConfiguration(): LegacyIdentityConfiguration;
    readonly workspaceFile: unknown;
  };
  readonly extensions: {
    getExtension(extensionId: string): unknown;
  };
  readonly commands: {
    registerCommand(
      commandId: string,
      handler: (...args: unknown[]) => unknown,
    ): TDisposable;
    executeCommand(commandId: string, ...args: unknown[]): PromiseLike<unknown>;
  };
  readonly window: {
    showWarningMessage(message: string): PromiseLike<unknown>;
  };
  readonly ConfigurationTarget: {
    readonly Global: number;
    readonly Workspace: number;
  };
}

/** Injected dependencies of `activateLegacyIdentity`. */
export interface LegacyIdentityActivationDependencies<TDisposable> {
  readonly host: LegacyIdentityHost<TDisposable>;
  readonly globalState: MigrationMemento;
  readonly workspaceState: MigrationMemento;
  readonly output: { appendLine(line: string): void };
}

/** The result of `activateLegacyIdentity`. */
export interface LegacyIdentityActivation<TDisposable> {
  readonly disposables: TDisposable[];
  readonly migration: Promise<void>;
}

/**
 * Starts the settings migration and registers the deprecated command aliases.
 *
 * @param dependencies The injected host, mementos, and output channel.
 * @returns The alias disposables and the migration promise.
 */
export function activateLegacyIdentity<TDisposable>(
  dependencies: LegacyIdentityActivationDependencies<TDisposable>,
): LegacyIdentityActivation<TDisposable> {
  const { host, output } = dependencies;
  const appendLine = (line: string): void => {
    output.appendLine(line);
  };
  const configuration = host.workspace.getConfiguration();
  const migration = runSettingsMigration({
    inspect: (key) => configuration.inspect(key),
    update: (key, value, target: number) =>
      configuration.update(key, value, target),
    globalState: dependencies.globalState,
    workspaceState: dependencies.workspaceState,
    workspaceFile: host.workspace.workspaceFile,
    targets: {
      global: host.ConfigurationTarget.Global,
      workspace: host.ConfigurationTarget.Workspace,
    },
    appendLine,
  });
  const disposables = registerLegacyCommandAliases<TDisposable>({
    getExtension: (extensionId) => host.extensions.getExtension(extensionId),
    registerCommand: (commandId, handler) =>
      host.commands.registerCommand(commandId, handler),
    executeCommand: (commandId, ...args) =>
      host.commands.executeCommand(commandId, ...args),
    showWarningMessage: (message) => host.window.showWarningMessage(message),
    appendLine,
  });
  return { disposables, migration };
}
