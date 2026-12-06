/**
 * Build-time entry point that derives the CI bundle workflows (issue #1247).
 *
 * Purpose:
 *     Bind the seams of `syncCiDerivedBundleFiles` to `node:fs` and copy each
 *     `.github/workflows/harness-<stem>.yml` source to
 *     `resources/ci-workflows/workflows/` of the extension.
 *
 * Invariants / Constraints:
 *     - The script is bundled by `npm run sync:ci-workflows` to
 *       `out/tools/sync-ci-workflow-bundle.js` and run with `node`; it runs
 *       `main` only when that bundled file is the process entry.
 *     - A failure prints the error message and sets a non-zero exit code.
 */

import { existsSync, mkdirSync, readFileSync, writeFileSync } from "node:fs";
import { basename, join, resolve } from "node:path";

import { syncCiDerivedBundleFiles } from "../lib/push-down/push-down-ci-bundle-sync";

/** File name of the bundled script. */
export const SYNC_SCRIPT_FILE_NAME = "sync-ci-workflow-bundle.js";

/** Roots that the sync reads from and writes to. */
export interface SyncRoots {
  readonly repositoryRoot: string;
  readonly resourcesRoot: string;
}

/**
 * Derive the repository and resources roots from the bundled output folder.
 *
 * @param scriptDirectory Directory of the bundled script, `<extension>/out/tools`.
 * @returns The repository root and the extension `resources` root.
 */
export function resolveSyncRoots(scriptDirectory: string): SyncRoots {
  const extensionRoot = resolve(scriptDirectory, "..", "..");
  return {
    repositoryRoot: resolve(extensionRoot, "..", ".."),
    resourcesRoot: join(extensionRoot, "resources"),
  };
}

/**
 * Return whether the process entry is the bundled sync script.
 *
 * @param entryPath `process.argv[1]`, or `undefined`.
 * @returns `true` when the entry file name is {@link SYNC_SCRIPT_FILE_NAME}.
 */
export function isSyncScriptEntry(entryPath: string | undefined): boolean {
  return (
    entryPath !== undefined && basename(entryPath) === SYNC_SCRIPT_FILE_NAME
  );
}

/**
 * Copy every derived bundle file through `node:fs`.
 *
 * @param scriptDirectory Directory of the bundled script.
 * @param reportError Receives the error message on failure.
 * @returns `0` on success and `1` on failure.
 */
export function main(
  scriptDirectory: string,
  reportError: (message: string) => void = (message) => {
    console.error(message);
  },
): number {
  const roots = resolveSyncRoots(scriptDirectory);
  const toPath = (root: string, relativePath: string): string =>
    join(root, ...relativePath.split("/"));
  try {
    syncCiDerivedBundleFiles({
      readSource: (sourcePath) => {
        const path = toPath(roots.repositoryRoot, sourcePath);
        return existsSync(path)
          ? new Uint8Array(readFileSync(path))
          : undefined;
      },
      writeBundle: (bundlePath, bytes) => {
        writeFileSync(toPath(roots.resourcesRoot, bundlePath), bytes);
      },
      ensureBundleDirectory: (bundleDirectory) => {
        mkdirSync(toPath(roots.resourcesRoot, bundleDirectory), {
          recursive: true,
        });
      },
    });
    return 0;
  } catch (error: unknown) {
    reportError(error instanceof Error ? error.message : String(error));
    return 1;
  }
}

if (isSyncScriptEntry(process.argv[1])) {
  process.exitCode = main(__dirname);
}
