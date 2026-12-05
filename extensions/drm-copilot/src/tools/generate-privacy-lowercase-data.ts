/**
 * Build-time entry point that writes the PD5 data files (issue #1272).
 *
 * Purpose:
 *     Build the lowercase mapping with `buildPrivacyLowercaseData` from the
 *     case data of the running Node.js runtime, and the NFC skip set with
 *     `buildPrivacyNfcSkipData` from the category and normalization data of
 *     the running runtime and the age source `DerivedAge.txt` of Unicode
 *     17.0.0, and write them to `push-down-privacy-lowercase.json` and
 *     `push-down-privacy-nfc-skip.json` in `src/lib/push-down/` of the
 *     extension.
 *
 * Invariants / Constraints:
 *     - The script is bundled with esbuild to
 *       `out/tools/generate-privacy-lowercase-data.js` and run with `node`,
 *       with the path of the age source as the first argument; it runs `main`
 *       only when that bundled file is the process entry. The age source is
 *       read as data only and is never committed.
 *     - It refuses to write, and returns a non-zero exit code, when the
 *       runtime Unicode version differs from
 *       `PRIVACY_LOWERCASE_UNICODE_VERSION` (checked first), when the age
 *       source is missing or does not start with `# DerivedAge-17.0.0.txt`,
 *       or when the code points the age source lists differ from the
 *       runtime's assigned code points, noncharacters aside. Both files are
 *       written only after every check passes.
 *     - `age_source_sha256` is the SHA-256 of the UTF-8 bytes of the age
 *       source text.
 *     - A failure reports the error message and returns a non-zero exit code.
 */

import { createHash } from "node:crypto";
import { readFileSync, writeFileSync } from "node:fs";
import { basename, join, resolve } from "node:path";

import {
  buildPrivacyLowercaseData,
  PRIVACY_LOWERCASE_UNICODE_VERSION,
  serializePrivacyLowercaseData,
} from "../lib/push-down/push-down-privacy-lowercase";
import {
  buildPrivacyNfcSkipData,
  findAgeSourceRuntimeMismatch,
  parseDerivedAge,
  type PrivacyNfcSkipSeams,
  serializePrivacyNfcSkipData,
} from "../lib/push-down/push-down-privacy-nfc-skip";

/** File name of the bundled script. */
export const GENERATOR_SCRIPT_FILE_NAME = "generate-privacy-lowercase-data.js";

/**
 * Derive a data file path in the extension source tree from the bundled
 * output folder.
 *
 * @param scriptDirectory Directory of the bundled script, `<extension>/out/tools`.
 * @param fileName File name in `src/lib/push-down/`.
 * @returns The path of the data file.
 */
function resolvePushDownDataPath(
  scriptDirectory: string,
  fileName: string,
): string {
  const extensionRoot = resolve(scriptDirectory, "..", "..");
  return join(extensionRoot, "src", "lib", "push-down", fileName);
}

/**
 * Derive the lowercase data file path from the bundled output folder.
 *
 * @param scriptDirectory Directory of the bundled script, `<extension>/out/tools`.
 * @returns The path of `push-down-privacy-lowercase.json` in the extension source tree.
 */
export function resolveDataPath(scriptDirectory: string): string {
  return resolvePushDownDataPath(
    scriptDirectory,
    "push-down-privacy-lowercase.json",
  );
}

/**
 * Derive the NFC skip data file path from the bundled output folder.
 *
 * @param scriptDirectory Directory of the bundled script, `<extension>/out/tools`.
 * @returns The path of `push-down-privacy-nfc-skip.json` in the extension source tree.
 */
export function resolveNfcSkipDataPath(scriptDirectory: string): string {
  return resolvePushDownDataPath(
    scriptDirectory,
    "push-down-privacy-nfc-skip.json",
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
 * Read the age source named by a command-line argument through `node:fs`.
 *
 * @param path Path of the age source, `process.argv[2]`, or `undefined`.
 * @returns The text of the age source.
 * @throws Error when the path is absent or empty, or the file cannot be read.
 */
export function readAgeSourceArgument(path: string | undefined): string {
  if (path === undefined || path.length === 0) {
    throw new Error(
      "push-down privacy NFC skip data: the age source path is missing; pass it as the first argument. No file was written.",
    );
  }
  return readFileSync(path, "utf8");
}

/**
 * Write both data files when the runtime Unicode version is pinned and the
 * age source passes every check.
 *
 * @param scriptDirectory Directory of the bundled script.
 * @param readUnicodeVersion Returns the Unicode version of the running runtime.
 * @param writeText Writes the text to a path; defaults to `node:fs`.
 * @param reportError Receives the error message on failure.
 * @param readAgeSource Returns the age source text; defaults to the file
 *   named by the first command-line argument.
 * @param nfcSeams Cn test and NFD seams of the NFC skip build; default to the
 *   running runtime.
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
  readAgeSource: () => string = () => readAgeSourceArgument(process.argv[2]),
  nfcSeams: PrivacyNfcSkipSeams = {},
): number {
  const runtimeUnicodeVersion = readUnicodeVersion();
  if (runtimeUnicodeVersion !== PRIVACY_LOWERCASE_UNICODE_VERSION) {
    reportError(
      `push-down privacy lowercase data: the runtime Unicode version ${String(runtimeUnicodeVersion)} is not the pinned version ${PRIVACY_LOWERCASE_UNICODE_VERSION}; no file was written.`,
    );
    return 1;
  }
  try {
    const ageSourceText = readAgeSource();
    const entries = parseDerivedAge(ageSourceText);
    const mismatch = findAgeSourceRuntimeMismatch(
      entries,
      nfcSeams.isUnassigned,
    );
    if (mismatch.length > 0) {
      const first = Number(mismatch[0]).toString(16).toUpperCase();
      reportError(
        `push-down privacy NFC skip data: the age source and the runtime disagree on ${mismatch.length} assigned code points (first U+${first.padStart(4, "0")}); no file was written.`,
      );
      return 1;
    }
    const ageSourceSha256 = createHash("sha256")
      .update(ageSourceText, "utf8")
      .digest("hex");
    const lowercaseText = serializePrivacyLowercaseData(
      buildPrivacyLowercaseData(),
    );
    const nfcSkipText = serializePrivacyNfcSkipData(
      buildPrivacyNfcSkipData(entries, ageSourceSha256, nfcSeams),
    );
    writeText(resolveDataPath(scriptDirectory), lowercaseText);
    writeText(resolveNfcSkipDataPath(scriptDirectory), nfcSkipText);
    return 0;
  } catch (error: unknown) {
    reportError(error instanceof Error ? error.message : String(error));
    return 1;
  }
}

if (isGeneratorScriptEntry(process.argv[1])) {
  process.exitCode = main(__dirname);
}
