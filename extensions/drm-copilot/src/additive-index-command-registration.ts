/**
 * VS Code command `drmCopilotExtension.resolveAdditiveIndexConflicts` (issue
 * #1248, OD-1248-2, OD-1248-3).
 *
 * The Command Palette, the merge-changes group context menu, and the Source
 * Control title bar run this one handler. It resolves the directory from the
 * menu argument, runs the shared resolver through the repo-automation
 * service, writes the JSON result to the output channel, and shows it as a
 * message. A failure shows an error message and is not rethrown.
 */

import * as vscode from "vscode";

import {
  createGitCommandTargetSeam,
  getBuiltInGitApi,
  registerAdditiveIndexScmContext,
} from "./additive-index-scm-context";
import { getWorkspaceRoot } from "./command-runtime";
import {
  hasAdditiveIndexMenuArguments,
  resolveAdditiveIndexCommandRoot,
} from "./lib/additive-index/additive-index-command-target";
import { ADDITIVE_INDEX_UNAVAILABLE } from "./mcp-handlers/additive-index-handlers";
import type { RepoAutomationCommandRegistrationOptions } from "./repo-automation-command-registration-types";

/** Identifier of the resolver command. */
export const RESOLVE_ADDITIVE_INDEX_CONFLICTS_COMMAND_ID =
  "drmCopilotExtension.resolveAdditiveIndexConflicts";

/**
 * Resolve the directory the command runs in.
 *
 * @param args Command arguments.
 * @returns The directory.
 */
async function resolveCommandDirectory(
  args: ReadonlyArray<unknown>,
): Promise<string> {
  if (!hasAdditiveIndexMenuArguments(args)) {
    return getWorkspaceRoot();
  }
  const seam = createGitCommandTargetSeam(
    await getBuiltInGitApi(),
    getWorkspaceRoot,
  );
  return resolveAdditiveIndexCommandRoot(args, seam);
}

/**
 * Register the resolver command and the Source Control context key.
 *
 * @param options Shared command-registration dependencies.
 * @returns The command disposable and the context-key disposable.
 */
export function registerResolveAdditiveIndexConflictsCommand(
  options: RepoAutomationCommandRegistrationOptions,
): ReadonlyArray<vscode.Disposable> {
  const command = vscode.commands.registerCommand(
    RESOLVE_ADDITIVE_INDEX_CONFLICTS_COMMAND_ID,
    async (...args: unknown[]): Promise<void> => {
      try {
        const workspaceRoot = await resolveCommandDirectory(args);
        if (options.service.resolveAdditiveIndexConflicts === undefined) {
          throw new Error(
            `${ADDITIVE_INDEX_UNAVAILABLE}: this host does not provide the additive index resolver.`,
          );
        }
        const result = await options.service.resolveAdditiveIndexConflicts({
          workspaceRoot,
          invocationId: RESOLVE_ADDITIVE_INDEX_CONFLICTS_COMMAND_ID,
        });
        options.output.appendLine(JSON.stringify(result, null, 2));
        const message = JSON.stringify(result);
        if (result.refused.length > 0) {
          void vscode.window.showWarningMessage(message);
        } else {
          void vscode.window.showInformationMessage(message);
        }
      } catch (error: unknown) {
        const detail = error instanceof Error ? error.message : String(error);
        void vscode.window.showErrorMessage(
          `Resolve Additive Index Conflicts failed: ${detail}`,
        );
      }
    },
  );
  return [command, registerAdditiveIndexScmContext(options.output)];
}
