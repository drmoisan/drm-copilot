/**
 * Tests of the CI bundle derivation (issue #1247).
 *
 * The sync and drift functions run against in-memory seams; the two contract
 * cases read the repository read-only and write nothing.
 */

import { existsSync, readdirSync, readFileSync } from "node:fs";
import { join } from "node:path";

import {
  bytesEqual,
  findCiDerivedBundleDrift,
  syncCiDerivedBundleFiles,
  type CiBundleSyncSeams,
} from "../../../src/lib/push-down/push-down-ci-bundle-sync";
import {
  CI_DERIVED_BUNDLE_FILES,
  CI_STEMS,
  type CiDerivedBundleFile,
} from "../../../src/lib/push-down/push-down-ci-workflows";

const REPO_ROOT = join(__dirname, "..", "..", "..", "..", "..");
const RESOURCES_ROOT = join(
  REPO_ROOT,
  "extensions",
  "drm-harness",
  "resources",
);

/** Return distinct bytes per source, with CRLF and non-ASCII bytes. */
function sourceBytes(sourcePath: string): Uint8Array {
  return Uint8Array.from([
    ...new TextEncoder().encode(`name: ${sourcePath}\r\n`),
    0xc3,
    0xa9,
    0x0d,
    0x0a,
  ]);
}

/** In-memory seams that record every write and directory call. */
function recordingSeams(sources: ReadonlyMap<string, Uint8Array>): {
  seams: CiBundleSyncSeams;
  writes: Map<string, Uint8Array>;
  directories: string[];
} {
  const writes = new Map<string, Uint8Array>();
  const directories: string[] = [];
  return {
    seams: {
      readSource: (sourcePath) => sources.get(sourcePath),
      writeBundle: (bundlePath, bytes) => {
        writes.set(bundlePath, bytes);
      },
      ensureBundleDirectory: (directory) => {
        directories.push(directory);
      },
    },
    writes,
    directories,
  };
}

const ALL_SOURCES = new Map(
  CI_DERIVED_BUNDLE_FILES.map((file) => [
    file.sourcePath,
    sourceBytes(file.sourcePath),
  ]),
);

/** Return the derived file at an index, failing the test when it is absent. */
function derivedFile(index: number): CiDerivedBundleFile {
  const file = CI_DERIVED_BUNDLE_FILES[index];
  if (file === undefined) {
    throw new Error(`No derived bundle file at index ${String(index)}.`);
  }
  return file;
}

describe("syncCiDerivedBundleFiles", () => {
  it("writes each derived file byte for byte, including CRLF and non-ASCII bytes", () => {
    // Arrange
    const { seams, writes } = recordingSeams(ALL_SOURCES);

    // Act
    const written = syncCiDerivedBundleFiles(seams);

    // Assert
    expect(written).toEqual(CI_DERIVED_BUNDLE_FILES.map((f) => f.bundlePath));
    for (const file of CI_DERIVED_BUNDLE_FILES) {
      const bytes = writes.get(file.bundlePath);
      expect(bytes).toBeDefined();
      expect(
        bytesEqual(bytes ?? new Uint8Array(), sourceBytes(file.sourcePath)),
      ).toBe(true);
    }
  });

  it("writes a copy, not the source array", () => {
    // Arrange
    const source = sourceBytes("x");
    const file = {
      bundlePath: "ci-workflows/workflows/x.yml",
      sourcePath: "x",
    };
    const { seams, writes } = recordingSeams(new Map([["x", source]]));

    // Act
    syncCiDerivedBundleFiles(seams, [file]);
    source[0] = 0;

    // Assert
    expect(writes.get(file.bundlePath)?.[0]).not.toBe(0);
  });

  it("ensures the bundle directory once before writing", () => {
    // Arrange
    const { seams, directories } = recordingSeams(ALL_SOURCES);

    // Act
    syncCiDerivedBundleFiles(seams);

    // Assert
    expect(directories).toEqual(["ci-workflows/workflows"]);
  });

  it("throws an error naming the missing source and writes nothing", () => {
    // Arrange
    const missing = derivedFile(1);
    const sources = new Map(ALL_SOURCES);
    sources.delete(missing.sourcePath);
    const { seams, writes, directories } = recordingSeams(sources);

    // Act and Assert
    expect(() => syncCiDerivedBundleFiles(seams)).toThrow(missing.sourcePath);
    expect(writes.size).toBe(0);
    expect(directories).toEqual([]);
  });
});

describe("findCiDerivedBundleDrift", () => {
  const read = (sourcePath: string): Uint8Array | undefined =>
    ALL_SOURCES.get(sourcePath);

  it("reports no finding when every listed file equals its source", () => {
    const listing = CI_DERIVED_BUNDLE_FILES.map((file) => ({
      bundlePath: file.bundlePath,
      bytes: sourceBytes(file.sourcePath),
    }));

    expect(findCiDerivedBundleDrift(listing, read)).toEqual([]);
  });

  it("reports a differing file, including a line-ending-only difference", () => {
    // Arrange
    const file = derivedFile(0);
    const lf = new TextEncoder().encode(`name: ${file.sourcePath}\n`);

    // Act
    const findings = findCiDerivedBundleDrift(
      [{ bundlePath: file.bundlePath, bytes: lf }],
      read,
    );

    // Assert
    expect(findings).toEqual([
      { bundlePath: file.bundlePath, reason: "differs" },
    ]);
  });

  it("reports a file whose source is missing as differing", () => {
    const file = derivedFile(2);

    const findings = findCiDerivedBundleDrift(
      [{ bundlePath: file.bundlePath, bytes: sourceBytes(file.sourcePath) }],
      () => undefined,
    );

    expect(findings).toEqual([
      { bundlePath: file.bundlePath, reason: "differs" },
    ]);
  });

  it("reports an extra file that no derived entry names", () => {
    const findings = findCiDerivedBundleDrift(
      [
        {
          bundlePath: "ci-workflows/workflows/other.yml",
          bytes: new Uint8Array(),
        },
      ],
      read,
    );

    expect(findings).toEqual([
      { bundlePath: "ci-workflows/workflows/other.yml", reason: "extra" },
    ]);
  });

  it("reports no finding for an empty listing", () => {
    expect(findCiDerivedBundleDrift([], read)).toEqual([]);
  });
});

describe("bytesEqual", () => {
  it("compares length and every byte", () => {
    expect(bytesEqual(Uint8Array.from([1, 2]), Uint8Array.from([1, 2]))).toBe(
      true,
    );
    expect(bytesEqual(Uint8Array.from([1, 2]), Uint8Array.from([1, 3]))).toBe(
      false,
    );
    expect(bytesEqual(Uint8Array.from([1]), Uint8Array.from([1, 2]))).toBe(
      false,
    );
  });
});

describe("CI derived bundle contract", () => {
  it("`CI_DERIVED_BUNDLE_FILES` maps exactly the harness stems to existing sources", () => {
    expect(CI_DERIVED_BUNDLE_FILES).toEqual(
      CI_STEMS.map((stem) => ({
        bundlePath: `ci-workflows/workflows/harness-${stem}.yml`,
        sourcePath: `.github/workflows/harness-${stem}.yml`,
      })),
    );
    for (const file of CI_DERIVED_BUNDLE_FILES) {
      expect(existsSync(join(REPO_ROOT, ...file.sourcePath.split("/")))).toBe(
        true,
      );
    }
  });

  it("derived bundle files present on disk equal their sources and no other file is present", () => {
    // Arrange: a read-only listing of the derived folder; an absent folder lists nothing.
    const folder = join(RESOURCES_ROOT, "ci-workflows", "workflows");
    const listing = existsSync(folder)
      ? readdirSync(folder, { withFileTypes: true })
          .filter((entry) => entry.isFile())
          .map((entry) => ({
            bundlePath: `ci-workflows/workflows/${entry.name}`,
            bytes: new Uint8Array(readFileSync(join(folder, entry.name))),
          }))
      : [];

    // Act
    const findings = findCiDerivedBundleDrift(listing, (sourcePath) => {
      const path = join(REPO_ROOT, ...sourcePath.split("/"));
      return existsSync(path) ? new Uint8Array(readFileSync(path)) : undefined;
    });

    // Assert
    expect(findings).toEqual([]);
  });
});
