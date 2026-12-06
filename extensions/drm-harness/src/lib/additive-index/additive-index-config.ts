/**
 * Optional `additive_index_paths` key of `config/blast-radius.json` (issue
 * #1248).
 *
 * An absent file or key gives the default glob list. A present key replaces
 * the default and must be a non-empty array of non-empty repository-relative
 * POSIX globs; every invalid shape fails with `ADDITIVE_INDEX_CONFIG_INVALID:`.
 */

import { toPosixPath, type FileSystem } from "../file-system";

/** Default globs: every `MEMORY.md` index at any depth. */
export const DEFAULT_ADDITIVE_INDEX_GLOBS: ReadonlyArray<string> =
  Object.freeze(["**/MEMORY.md"]);

/** Code that prefixes every configuration error. */
export const ADDITIVE_INDEX_CONFIG_INVALID = "ADDITIVE_INDEX_CONFIG_INVALID";

/** Repository-relative path of the configuration file. */
export const ADDITIVE_INDEX_CONFIG_PATH = "config/blast-radius.json";

/**
 * Build a configuration error.
 *
 * @param detail What is invalid.
 * @returns The code-prefixed error.
 */
function invalid(detail: string): Error {
  return new Error(`${ADDITIVE_INDEX_CONFIG_INVALID}: ${detail}`);
}

/**
 * Check one configured glob.
 *
 * @param value The member.
 * @param index Its position, for the error detail.
 * @returns The glob.
 * @throws Error When the member is not a valid glob.
 */
function validateGlob(value: unknown, index: number): string {
  const label = `additive_index_paths[${String(index)}]`;
  if (typeof value !== "string") {
    throw invalid(`${label} is not a string.`);
  }
  if (value === "") {
    throw invalid(`${label} is empty.`);
  }
  if (value.includes("\\")) {
    throw invalid(`${label} contains a backslash.`);
  }
  if (value.startsWith("/")) {
    throw invalid(`${label} starts with "/".`);
  }
  if (value.split("/").some((segment) => segment === "." || segment === "..")) {
    throw invalid(`${label} contains a "." or ".." segment.`);
  }
  return value;
}

/**
 * Read the globs in effect from `config/blast-radius.json` at the top level.
 *
 * @param fileSystem File system.
 * @param topLevel Worktree top level.
 * @returns The configured globs, or {@link DEFAULT_ADDITIVE_INDEX_GLOBS}.
 * @throws Error With the `ADDITIVE_INDEX_CONFIG_INVALID:` prefix for an
 *   unparseable file, a file that is not a JSON object, or an invalid key.
 */
export function readAdditiveIndexGlobs(
  fileSystem: FileSystem,
  topLevel: string,
): ReadonlyArray<string> {
  const path = `${toPosixPath(topLevel).replace(/\/+$/, "")}/${ADDITIVE_INDEX_CONFIG_PATH}`;
  if (!fileSystem.isFile(path)) {
    return DEFAULT_ADDITIVE_INDEX_GLOBS;
  }
  let parsed: unknown;
  try {
    parsed = JSON.parse(fileSystem.readTextFile(path));
  } catch (error: unknown) {
    const message = error instanceof Error ? error.message : String(error);
    throw invalid(
      `${ADDITIVE_INDEX_CONFIG_PATH} is not valid JSON: ${message}`,
    );
  }
  if (typeof parsed !== "object" || parsed === null || Array.isArray(parsed)) {
    throw invalid(`${ADDITIVE_INDEX_CONFIG_PATH} is not a JSON object.`);
  }
  if (!Object.prototype.hasOwnProperty.call(parsed, "additive_index_paths")) {
    return DEFAULT_ADDITIVE_INDEX_GLOBS;
  }
  const value: unknown = (parsed as Record<string, unknown>)[
    "additive_index_paths"
  ];
  if (!Array.isArray(value)) {
    throw invalid("additive_index_paths is not an array.");
  }
  if (value.length === 0) {
    throw invalid("additive_index_paths is empty.");
  }
  return value.map((member: unknown, index) => validateGlob(member, index));
}
