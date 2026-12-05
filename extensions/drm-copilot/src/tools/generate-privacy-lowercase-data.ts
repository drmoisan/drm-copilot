/**
 * Build-time entry point that writes the PD5 lowercase data file (issue #1272).
 *
 * Purpose:
 *     Build the lowercase mapping with `buildPrivacyLowercaseData` from the
 *     case data of the running Node.js runtime and write it to
 *     `src/lib/push-down/push-down-privacy-lowercase.json` of the extension.
 *
 * Invariants / Constraints:
 *     - The script is bundled with esbuild to
 *       `out/tools/generate-privacy-lowercase-data.js` and run with `node`; it
 *       runs `main` only when that bundled file is the process entry.
 *     - It refuses to write, and returns a non-zero exit code, when the
 *       runtime Unicode version differs from
 *       `PRIVACY_LOWERCASE_UNICODE_VERSION`, so the output depends only on the
 *       pinned case data.
 *     - A failure reports the error message and returns a non-zero exit code.
 */

import { writeFileSync } from "node:fs";
import { basename, join, resolve } from "node:path";

import {
  buildPrivacyLowercaseData,
  PRIVACY_LOWERCASE_UNICODE_VERSION,
  serializePrivacyLowercaseData,
} from "../lib/push-down/push-down-privacy-lowercase";

/** File name of the bundled script. */
export const GENERATOR_SCRIPT_FILE_NAME = "generate-privacy-lowercase-data.js";

/**
 * Derive the data file path from the bundled output folder.
 *
 * @param scriptDirectory Directory of the bundled script, `<extension>/out/tools`.
 * @returns The path of `push-down-privacy-lowercase.json` in the extension source tree.
 */
export function resolveDataPath(scriptDirectory: string): string {
  const extensionRoot = resolve(scriptDirectory, "..", "..");
  return join(
    extensionRoot,
    "src",
    "lib",
    "push-down",
    "push-down-privacy-lowercase.json",
  );
}

/**
 * Return whether the process entry is the bundled generator script.
 *
 * @param entryPath `process.argv[1]`, or `undefined`.
 * @returns `true` when the entry file name is {@link GENERATOR_SCRIPT_FILE_NAME}.
 */
export function isGeneratorScriptEntry(entryPath: string | undefined): boolean {
  return (
    entryPath !== undefined &&
    basename(entryPath) === GENERATOR_SCRIPT_FILE_NAME
  );
}

/**
 * Read the Unicode version of the running Node.js runtime.
 *
 * @returns `process.versions.unicode`, or `undefined` when absent.
 */
export function readRuntimeUnicodeVersion(): string | undefined {
  return process.versions["unicode"];
}

/**
 * Write the lowercase data file when the runtime Unicode version is pinned.
 *
 * @param scriptDirectory Directory of the bundled script.
 * @param readUnicodeVersion Returns the Unicode version of the running runtime.
 * @param writeText Writes the text to a path; defaults to `node:fs`.
 * @param reportError Receives the error message on failure.
 * @returns `0` on success and `1` on failure.
 */
export function main(
  scriptDirectory: string,
  readUnicodeVersion: () => string | undefined = readRuntimeUnicodeVersion,
  writeText: (path: string, text: string) => void = (path, text) => {
    writeFileSync(path, text, "utf8");
  },
  reportError: (message: string) => void = (message) => {
    console.error(message);
  },
): number {
  const runtimeUnicodeVersion = readUnicodeVersion();
  if (runtimeUnicodeVersion !== PRIVACY_LOWERCASE_UNICODE_VERSION) {
    reportError(
      `push-down privacy lowercase data: the runtime Unicode version ${String(runtimeUnicodeVersion)} is not the pinned version ${PRIVACY_LOWERCASE_UNICODE_VERSION}; no file was written.`,
    );
    return 1;
  }
  try {
    writeText(
      resolveDataPath(scriptDirectory),
      serializePrivacyLowercaseData(buildPrivacyLowercaseData()),
    );
    return 0;
  } catch (error: unknown) {
    reportError(error instanceof Error ? error.message : String(error));
    return 1;
  }
}

if (isGeneratorScriptEntry(process.argv[1])) {
  process.exitCode = main(__dirname);
}
