/**
 * Tests of the PD5 lowercase data generator entry point (issue #1272).
 *
 * `node:fs` is replaced by `jest.mock`, so no test reads or writes a file.
 * The expected text is produced by the same module functions on the same
 * runtime, never by a literal mapping entry.
 */

import * as fs from "node:fs";
import { join, resolve } from "node:path";

import {
  buildPrivacyLowercaseData,
  PRIVACY_LOWERCASE_UNICODE_VERSION,
  serializePrivacyLowercaseData,
} from "../../src/lib/push-down/push-down-privacy-lowercase";
import {
  isGeneratorScriptEntry,
  main,
  readRuntimeUnicodeVersion,
  resolveDataPath,
} from "../../src/tools/generate-privacy-lowercase-data";

jest.mock("node:fs", () => ({
  writeFileSync: jest.fn(),
}));

const mockedFs = jest.mocked(fs);
const SCRIPT_DIRECTORY = resolve(
  "/synthetic-repo",
  "extensions",
  "drm-copilot",
  "out",
  "tools",
);
const DATA_PATH = join(
  resolve("/synthetic-repo", "extensions", "drm-copilot"),
  "src",
  "lib",
  "push-down",
  "push-down-privacy-lowercase.json",
);

afterEach(() => {
  jest.resetAllMocks();
});

describe("resolveDataPath", () => {
  it("derives the data file path in the extension source tree from out/tools", () => {
    expect(resolveDataPath(SCRIPT_DIRECTORY)).toBe(DATA_PATH);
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

describe("main", () => {
  it("writes the serialized data to the data path and returns 0 for the pinned version", () => {
    // Arrange
    const reported: string[] = [];
    const expected = serializePrivacyLowercaseData(buildPrivacyLowercaseData());

    // Act
    const exitCode = main(
      SCRIPT_DIRECTORY,
      () => PRIVACY_LOWERCASE_UNICODE_VERSION,
      undefined,
      (message) => reported.push(message),
    );

    // Assert
    expect(exitCode).toBe(0);
    expect(mockedFs.writeFileSync).toHaveBeenCalledTimes(1);
    expect(mockedFs.writeFileSync).toHaveBeenCalledWith(
      DATA_PATH,
      expected,
      "utf8",
    );
    expect(reported).toEqual([]);
  });

  it.each([
    ["a different version", "16.0", "16.0"],
    ["an absent version", undefined, "undefined"],
  ] as const)(
    "writes nothing and returns 1 for %s",
    (_label, version, shown) => {
      // Arrange
      const reported: string[] = [];

      // Act
      const exitCode = main(
        SCRIPT_DIRECTORY,
        () => version,
        undefined,
        (message) => reported.push(message),
      );

      // Assert
      expect(exitCode).toBe(1);
      expect(mockedFs.writeFileSync).not.toHaveBeenCalled();
      expect(reported).toHaveLength(1);
      expect(reported[0]).toContain(`version ${shown} `);
      expect(reported[0]).toContain(
        `pinned version ${PRIVACY_LOWERCASE_UNICODE_VERSION}`,
      );
    },
  );

  it("returns 1 and reports the message when the write fails", () => {
    // Arrange
    mockedFs.writeFileSync.mockImplementation(() => {
      throw new Error("write refused");
    });
    const reported: string[] = [];

    // Act
    const exitCode = main(
      SCRIPT_DIRECTORY,
      () => PRIVACY_LOWERCASE_UNICODE_VERSION,
      undefined,
      (message) => reported.push(message),
    );

    // Assert
    expect(exitCode).toBe(1);
    expect(reported).toEqual(["write refused"]);
  });

  it("reports a non-Error throw as text", () => {
    // Arrange
    const reported: string[] = [];

    // Act
    const exitCode = main(
      SCRIPT_DIRECTORY,
      () => PRIVACY_LOWERCASE_UNICODE_VERSION,
      () => {
        throw "plain failure";
      },
      (message) => reported.push(message),
    );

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
    const exitCode = main(SCRIPT_DIRECTORY, () => "17.0");

    // Assert
    expect(exitCode).toBe(0);
    expect(mockedFs.writeFileSync).toHaveBeenCalledWith(
      DATA_PATH,
      expect.any(String),
      "utf8",
    );
  });
});
