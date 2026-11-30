/**
 * Build-time derivation of the CI bundle workflows (issue #1247).
 *
 * Purpose:
 *     Copy each harness workflow source under `.github/workflows/` to its
 *     bundle path under `resources/ci-workflows/workflows/`, and report drift
 *     between a bundle listing and the sources.
 *
 * Invariants / Constraints:
 *     - This module performs no I/O; every read, write, and directory
 *       creation goes through an injected seam.
 *     - Bytes are copied, not text, so line endings and encoding are kept.
 *     - A missing source raises an error that names the missing source path.
 */

import {
  CI_DERIVED_BUNDLE_FILES,
  type CiDerivedBundleFile,
} from "./push-down-ci-workflows";

/** Seams of {@link syncCiDerivedBundleFiles}. */
export interface CiBundleSyncSeams {
  /** Return the bytes of a repository-relative source, or `undefined` when it is missing. */
  readonly readSource: (sourcePath: string) => Uint8Array | undefined;
  /** Write bytes to a resources-relative bundle path. */
  readonly writeBundle: (bundlePath: string, bytes: Uint8Array) => void;
  /** Create a resources-relative bundle directory when it is absent. */
  readonly ensureBundleDirectory: (bundleDirectory: string) => void;
}

/** One file found under the bundle folder, with its bytes. */
export interface CiBundleListingEntry {
  /** Resources-relative bundle path. */
  readonly bundlePath: string;
  readonly bytes: Uint8Array;
}

/** One drift finding of {@link findCiDerivedBundleDrift}. */
export interface CiBundleDriftFinding {
  readonly bundlePath: string;
  /** `differs`: the bytes differ from the source; `extra`: no derived entry names the file. */
  readonly reason: "differs" | "extra";
}

/**
 * Return the directory part of a POSIX path.
 *
 * @param path POSIX path with at least one `/`.
 * @returns The path up to its last `/`.
 */
function posixDirectory(path: string): string {
  return path.slice(0, path.lastIndexOf("/"));
}

/**
 * Return whether two byte arrays hold the same bytes.
 *
 * @param left First array.
 * @param right Second array.
 * @returns `true` when the lengths and every byte are equal.
 */
export function bytesEqual(left: Uint8Array, right: Uint8Array): boolean {
  if (left.length !== right.length) {
    return false;
  }
  return left.every((value, index) => value === right[index]);
}

/**
 * Copy every derived bundle file from its source, byte for byte.
 *
 * @param seams Read, write, and directory seams.
 * @param files Derived files; defaults to {@link CI_DERIVED_BUNDLE_FILES}.
 * @returns The bundle paths written, in input order.
 * @throws Error naming the source path when a source is missing; nothing is written then.
 */
export function syncCiDerivedBundleFiles(
  seams: CiBundleSyncSeams,
  files: ReadonlyArray<CiDerivedBundleFile> = CI_DERIVED_BUNDLE_FILES,
): ReadonlyArray<string> {
  const copies = files.map((file) => {
    const bytes = seams.readSource(file.sourcePath);
    if (bytes === undefined) {
      throw new Error(
        `CI bundle sync: source ${file.sourcePath} is missing (bundle path ${file.bundlePath}).`,
      );
    }
    return { file, bytes: Uint8Array.from(bytes) };
  });
  const directories = new Set<string>();
  for (const { file, bytes } of copies) {
    const directory = posixDirectory(file.bundlePath);
    if (!directories.has(directory)) {
      seams.ensureBundleDirectory(directory);
      directories.add(directory);
    }
    seams.writeBundle(file.bundlePath, bytes);
  }
  return copies.map(({ file }) => file.bundlePath);
}

/**
 * Report each listed bundle file that differs from its source or that no
 * derived entry names.
 *
 * @param listing Files present under the bundle folder; empty when the folder is absent.
 * @param readSource Source reader; a missing source counts as a difference.
 * @param files Derived files; defaults to {@link CI_DERIVED_BUNDLE_FILES}.
 * @returns One finding per differing or extra file, in listing order.
 */
export function findCiDerivedBundleDrift(
  listing: ReadonlyArray<CiBundleListingEntry>,
  readSource: (sourcePath: string) => Uint8Array | undefined,
  files: ReadonlyArray<CiDerivedBundleFile> = CI_DERIVED_BUNDLE_FILES,
): ReadonlyArray<CiBundleDriftFinding> {
  const findings: CiBundleDriftFinding[] = [];
  for (const entry of listing) {
    const derived = files.find((file) => file.bundlePath === entry.bundlePath);
    if (derived === undefined) {
      findings.push({ bundlePath: entry.bundlePath, reason: "extra" });
      continue;
    }
    const source = readSource(derived.sourcePath);
    if (source === undefined || !bytesEqual(source, entry.bytes)) {
      findings.push({ bundlePath: entry.bundlePath, reason: "differs" });
    }
  }
  return findings;
}
