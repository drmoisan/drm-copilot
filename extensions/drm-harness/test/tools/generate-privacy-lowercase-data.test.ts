/**
 * Tests of the PD5 data generator entry point (issue #1272).
 *
 * `node:fs` is replaced by `jest.mock`, so no test reads or writes a file.
 * The age source is a synthetic text and the NFC skip build runs on stub
 * seams, so no case depends on the category or normalization data of the
 * running runtime. The expected texts are produced by the same module
 * functions, never by a literal data entry.
 */

import { createHash } from "node:crypto";
import * as fs from "node:fs";
import { join, resolve } from "node:path";

import {
  buildPrivacyLowercaseData,
  PRIVACY_LOWERCASE_UNICODE_VERSION,
  serializePrivacyLowercaseData,
} from "../../src/lib/push-down/push-down-privacy-lowercase";
import {
  buildPrivacyNfcSkipData,
  parseDerivedAge,
  type PrivacyNfcSkipSeams,
  serializePrivacyNfcSkipData,
} from "../../src/lib/push-down/push-down-privacy-nfc-skip";
import {
  isGeneratorScriptEntry,
  main,
  readAgeSourceArgument,
  readRuntimeUnicodeVersion,
  resolveDataPath,
  resolveNfcSkipDataPath,
} from "../../src/tools/generate-privacy-lowercase-data";

jest.mock("node:fs", () => ({
  readFileSync: jest.fn(),
  writeFileSync: jest.fn(),
}));

const mockedFs = jest.mocked(fs);
const EXTENSION_ROOT = resolve("/synthetic-repo", "extensions", "drm-harness");
const SCRIPT_DIRECTORY = join(EXTENSION_ROOT, "out", "tools");
const DATA_DIRECTORY = join(EXTENSION_ROOT, "src", "lib", "push-down");
const DATA_PATH = join(DATA_DIRECTORY, "push-down-privacy-lowercase.json");
const NFC_SKIP_DATA_PATH = join(
  DATA_DIRECTORY,
  "push-down-privacy-nfc-skip.json",
);

/** Synthetic age source listing only U+0041 and U+0042. */
const STUB_AGE_SOURCE =
  "# DerivedAge-17.0.0.txt\n0041..0042 ; 1.1 # synthetic\n";

/** Stub seams: only U+0041 and U+0042 are assigned, and nothing decomposes. */
const STUB_SEAMS: PrivacyNfcSkipSeams = {
  isUnassigned: (codePoint) => codePoint !== 0x41 && codePoint !== 0x42,
  normalizeToNfd: (text) => text,
};

/** SHA-256 of the UTF-8 bytes of a text, computed by the test. */
function sha256(text: string): string {
  return createHash("sha256").update(text, "utf8").digest("hex");
}

/** Run `main` for the pinned version with the stub age source and seams. */
function runPinned(
  reported: string[],
  readAgeSource: () => string = () => STUB_AGE_SOURCE,
  seams: PrivacyNfcSkipSeams = STUB_SEAMS,
  writeText?: (path: string, text: string) => void,
): number {
  return main(
    SCRIPT_DIRECTORY,
    () => PRIVACY_LOWERCASE_UNICODE_VERSION,
    writeText,
    (message) => reported.push(message),
    readAgeSource,
    seams,
  );
}

afterEach(() => {
  jest.resetAllMocks();
});

describe("resolveDataPath", () => {
  it("derives the data file path in the extension source tree from out/tools", () => {
    expect(resolveDataPath(SCRIPT_DIRECTORY)).toBe(DATA_PATH);
  });
});

describe("resolveNfcSkipDataPath", () => {
  it("derives the NFC skip data file path beside the lowercase data file", () => {
    expect(resolveNfcSkipDataPath(SCRIPT_DIRECTORY)).toBe(NFC_SKIP_DATA_PATH);
  });
});

describe("isGeneratorScriptEntry", () => {
  it("is true only for the bundled script file name", () => {
    expect(
      isGeneratorScriptEntry(
        join(SCRIPT_DIRECTORY, "generate-privacy-lowercase-data.js"),
      ),
    ).toBe(true);
    expect(isGeneratorScriptEntry(join(SCRIPT_DIRECTORY, "other.js"))).toBe(
      false,
    );
    expect(isGeneratorScriptEntry(undefined)).toBe(false);
  });
});

describe("readRuntimeUnicodeVersion", () => {
  it("returns the Unicode version that process.versions reports", () => {
    // Assert: compared with process.versions itself, so the case holds on
    // every Node.js release.
    expect(readRuntimeUnicodeVersion()).toBe(process.versions["unicode"]);
  });
});

describe("readAgeSourceArgument", () => {
  it("reads the named file as UTF-8 through node:fs", () => {
    // Arrange
    mockedFs.readFileSync.mockReturnValue(STUB_AGE_SOURCE);

    // Act
    const text = readAgeSourceArgument("/synthetic/DerivedAge.txt");

    // Assert
    expect(text).toBe(STUB_AGE_SOURCE);
    expect(mockedFs.readFileSync).toHaveBeenCalledWith(
      "/synthetic/DerivedAge.txt",
      "utf8",
    );
  });

  it.each([
    ["an absent path", undefined],
    ["an empty path", ""],
  ])("throws for %s without reading a file", (_label, path) => {
    expect(() => readAgeSourceArgument(path)).toThrow(
      /age source path is missing/,
    );
    expect(mockedFs.readFileSync).not.toHaveBeenCalled();
  });
});

describe("main", () => {
  it("writes the serialized data to the data path and returns 0 for the pinned version", () => {
    // Arrange
    const reported: string[] = [];
    const expectedLowercase = serializePrivacyLowercaseData(
      buildPrivacyLowercaseData(),
    );
    const expectedNfcSkip = serializePrivacyNfcSkipData(
      buildPrivacyNfcSkipData(
        parseDerivedAge(STUB_AGE_SOURCE),
        sha256(STUB_AGE_SOURCE),
        STUB_SEAMS,
      ),
    );

    // Act
    const exitCode = runPinned(reported);

    // Assert
    expect(exitCode).toBe(0);
    expect(mockedFs.writeFileSync).toHaveBeenCalledTimes(2);
    expect(mockedFs.writeFileSync).toHaveBeenNthCalledWith(
      1,
      DATA_PATH,
      expectedLowercase,
      "utf8",
    );
    expect(mockedFs.writeFileSync).toHaveBeenNthCalledWith(
      2,
      NFC_SKIP_DATA_PATH,
      expectedNfcSkip,
      "utf8",
    );
    expect(reported).toEqual([]);
  });

  it("writes the SHA-256 of the age source as age_source_sha256", () => {
    // Arrange
    const reported: string[] = [];

    // Act
    const exitCode = runPinned(reported);

    // Assert
    expect(exitCode).toBe(0);
    const written = mockedFs.writeFileSync.mock.calls.find(
      (call) => call[0] === NFC_SKIP_DATA_PATH,
    );
    const document = JSON.parse(String(written?.[1])) as {
      readonly age_source_sha256: string;
    };
    expect(document.age_source_sha256).toBe(sha256(STUB_AGE_SOURCE));
  });

  it.each([
    ["a different version", "16.0", "16.0"],
    ["an absent version", undefined, "undefined"],
  ] as const)(
    "writes nothing and returns 1 for %s",
    (_label, version, shown) => {
      // Arrange
      const reported: string[] = [];
      const readAgeSource = jest.fn(() => STUB_AGE_SOURCE);

      // Act
      const exitCode = main(
        SCRIPT_DIRECTORY,
        () => version,
        undefined,
        (message) => reported.push(message),
        readAgeSource,
        STUB_SEAMS,
      );

      // Assert: the version check runs before the age source is read.
      expect(exitCode).toBe(1);
      expect(mockedFs.writeFileSync).not.toHaveBeenCalled();
      expect(readAgeSource).not.toHaveBeenCalled();
      expect(reported).toHaveLength(1);
      expect(reported[0]).toContain(`version ${shown} `);
      expect(reported[0]).toContain(
        `pinned version ${PRIVACY_LOWERCASE_UNICODE_VERSION}`,
      );
    },
  );

  it.each([
    [
      "a missing age source",
      (): string => {
        throw new Error("synthetic: no such file");
      },
      STUB_SEAMS,
      "synthetic: no such file",
    ],
    [
      "a wrong header",
      (): string => "# DerivedAge-16.0.0.txt\n0041..0042 ; 1.1\n",
      STUB_SEAMS,
      "does not start with the line # DerivedAge-17.0.0.txt",
    ],
    [
      "a listed-set mismatch",
      (): string => STUB_AGE_SOURCE,
      {
        ...STUB_SEAMS,
        isUnassigned: (codePoint: number) => codePoint !== 0x41,
      },
      "disagree on 1 assigned code points (first U+0042)",
    ],
  ] as const)(
    "writes nothing and returns 1 for %s",
    (_label, readAgeSource, seams, message) => {
      // Arrange
      const reported: string[] = [];

      // Act
      const exitCode = runPinned(reported, readAgeSource, seams);

      // Assert
      expect(exitCode).toBe(1);
      expect(mockedFs.writeFileSync).not.toHaveBeenCalled();
      expect(reported).toHaveLength(1);
      expect(reported[0]).toContain(message);
    },
  );

  it("returns 1 and reports the message when the write fails", () => {
    // Arrange
    mockedFs.writeFileSync.mockImplementation(() => {
      throw new Error("write refused");
    });
    const reported: string[] = [];

    // Act
    const exitCode = runPinned(reported);

    // Assert
    expect(exitCode).toBe(1);
    expect(reported).toEqual(["write refused"]);
  });

  it("reports a non-Error throw as text", () => {
    // Arrange
    const reported: string[] = [];

    // Act
    const exitCode = runPinned(reported, undefined, undefined, () => {
      throw "plain failure";
    });

    // Assert
    expect(exitCode).toBe(1);
    expect(reported).toEqual(["plain failure"]);
  });

  it("reports through console.error by default", () => {
    // Arrange
    const spy = jest
      .spyOn(console, "error")
      .mockImplementation(() => undefined);

    try {
      // Act
      const exitCode = main(SCRIPT_DIRECTORY, () => "0.0");

      // Assert
      expect(exitCode).toBe(1);
      expect(spy).toHaveBeenCalledTimes(1);
      expect(String(spy.mock.calls[0]?.[0])).toContain("version 0.0 ");
      expect(mockedFs.writeFileSync).not.toHaveBeenCalled();
    } finally {
      spy.mockRestore();
    }
  });

  it("writes through node:fs by default for the pinned version", () => {
    // Act
    const exitCode = main(
      SCRIPT_DIRECTORY,
      () => "17.0",
      undefined,
      undefined,
      () => STUB_AGE_SOURCE,
      STUB_SEAMS,
    );

    // Assert
    expect(exitCode).toBe(0);
    expect(mockedFs.writeFileSync).toHaveBeenCalledWith(
      DATA_PATH,
      expect.any(String),
      "utf8",
    );
    expect(mockedFs.writeFileSync).toHaveBeenCalledWith(
      NFC_SKIP_DATA_PATH,
      expect.any(String),
      "utf8",
    );
  });
});
