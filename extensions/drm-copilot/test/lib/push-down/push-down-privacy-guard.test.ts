/**
 * Tests of the push-down privacy guard (issue #1270).
 *
 * The pattern constants are pinned to `config/push-down-privacy-patterns.json`
 * and every vector of the shared corpus `tests/fixtures/push-down-privacy/
 * vectors.json` (also run by the Pester scanner suite) is checked, including
 * the PD5 normalization vectors of issue #1272. The real
 * payload roots are read through `ReadThroughPushDownFileSystem`, so no test
 * creates a file. All personal values are synthetic.
 */

import * as nodePath from "node:path";

import { describe, expect, it, jest } from "@jest/globals";

import { RealPushDownFileSystem } from "../../../src/lib/push-down/filesystem-adapter";
import {
  assertNoPrivacyFindings,
  findPrivacyFindings,
  normalizePrivacyComparableText,
  PRIVACY_ALLOW_RULES,
  PRIVACY_PATTERNS,
  readGitUserName,
  resolveGitUserName,
} from "../../../src/lib/push-down/push-down-privacy-guard";
import {
  type CommandResult,
  type CommandRunner,
} from "../../../src/lib/subprocess-runner";
import { buildInMemoryFileSystem } from "./push-down.test-helpers";
import { ReadThroughPushDownFileSystem } from "./real-bundle-filesystem.test-helpers";

const REPO_ROOT = nodePath
  .resolve(__dirname, "../../../../..")
  .replace(/\\/g, "/");
const EXTENSION_ROOT = `${REPO_ROOT}/extensions/drm-copilot`;
const real = new RealPushDownFileSystem();

interface PatternFile {
  readonly schema_version: number;
  readonly patterns: ReadonlyArray<{
    readonly id: string;
    readonly kind: string;
    readonly source?: string;
    readonly flags?: string;
  }>;
  readonly allow: ReadonlyArray<{
    readonly pattern_id: string;
    readonly rule: string;
  }>;
}

interface Vector {
  readonly name: string;
  readonly text: string;
  readonly gitUserName: string;
  readonly expected_ids: ReadonlyArray<string>;
}

const PATTERN_FILE = JSON.parse(
  real.readTextFile(`${REPO_ROOT}/config/push-down-privacy-patterns.json`),
) as PatternFile;
interface NormalizationVector {
  readonly name: string;
  readonly input: string;
  readonly expected: string;
}

const CORPUS = JSON.parse(
  real.readTextFile(
    `${REPO_ROOT}/tests/fixtures/push-down-privacy/vectors.json`,
  ),
) as {
  vectors: ReadonlyArray<Vector>;
  normalization_vectors: ReadonlyArray<NormalizationVector>;
};
const VECTORS = CORPUS.vectors;
const NORMALIZATION_VECTORS = CORPUS.normalization_vectors;

/**
 * The PD5 trim set (`PRIVACY_TRIM_CODE_POINTS` of the guard), listed here so
 * that the PD2 and PD3 segment class is checked against an explicit list.
 */
const PD5_TRIM_CODE_POINTS: ReadonlyArray<number> = [
  0x0009, 0x000a, 0x000b, 0x000c, 0x000d, 0x0020, 0x0085, 0x00a0, 0x1680,
  0x2000, 0x2001, 0x2002, 0x2003, 0x2004, 0x2005, 0x2006, 0x2007, 0x2008,
  0x2009, 0x200a, 0x2028, 0x2029, 0x202f, 0x205f, 0x3000, 0xfeff,
];

const PAYLOAD_ROOTS = [
  "claude-customizations",
  "codex-and-agents-customizations",
  "customizations",
  "ci-workflows",
  "claude-dir-customizations",
];

/** A command runner that answers every call with one fixed result. */
function fixedRunner(result: CommandResult): CommandRunner & {
  readonly calls: ReadonlyArray<ReadonlyArray<string>>;
} {
  const calls: Array<ReadonlyArray<string>> = [];
  return {
    calls,
    run(args) {
      calls.push(args);
      return result;
    },
  };
}

describe("privacy pattern constants", () => {
  it("equal config/push-down-privacy-patterns.json", () => {
    // Arrange
    const fromConfig = PATTERN_FILE.patterns.map((pattern) =>
      pattern.kind === "regex"
        ? {
            id: pattern.id,
            kind: pattern.kind,
            source: pattern.source,
            flags: pattern.flags,
          }
        : { id: pattern.id, kind: pattern.kind },
    );

    // Assert
    expect(PATTERN_FILE.schema_version).toBe(1);
    expect(PRIVACY_PATTERNS).toEqual(fromConfig);
    expect(
      PRIVACY_ALLOW_RULES.map((rule) => ({
        pattern_id: rule.patternId,
        rule: rule.rule,
      })),
    ).toEqual(
      PATTERN_FILE.allow.map((rule) => ({
        pattern_id: rule.pattern_id,
        rule: rule.rule,
      })),
    );
  });

  it("declare empty flags for every regex constant", () => {
    const regexPatterns = PRIVACY_PATTERNS.filter(
      (pattern) => pattern.kind === "regex",
    );
    expect(regexPatterns.map((pattern) => [pattern.id, pattern.flags])).toEqual(
      [
        ["PD1", ""],
        ["PD2", ""],
        ["PD3", ""],
        ["PD4", ""],
      ],
    );
  });

  it("exclude exactly the PD5 trim set from the PD2 and PD3 segment class", () => {
    // Arrange: every BMP code unit except / is probed in the segment position.
    const probes: ReadonlyArray<readonly [string, string]> = [
      ["PD2", "/Users/a"],
      ["PD3", "/home/a"],
    ];

    for (const [id, prefix] of probes) {
      // Act
      const pattern = PRIVACY_PATTERNS.find((entry) => entry.id === id);
      const regex = new RegExp(pattern?.source ?? "", pattern?.flags ?? "");
      const excluded: number[] = [];
      for (let unit = 0; unit <= 0xffff; unit += 1) {
        if (
          unit !== 0x2f &&
          !regex.test(`${prefix}${String.fromCharCode(unit)}x/`)
        ) {
          excluded.push(unit);
        }
      }

      // Assert
      expect({ id, excluded }).toEqual({ id, excluded: PD5_TRIM_CODE_POINTS });
    }
  });
});

describe("findPrivacyFindings over the shared vector corpus", () => {
  it.each(VECTORS.map((vector) => [vector.name, vector] as const))(
    "returns the expected pattern ids for vector %s",
    (_name, vector) => {
      // Act
      const findings = findPrivacyFindings(
        vector.text,
        "vectors/sample.md",
        vector.gitUserName,
      );

      // Assert
      expect(findings.map((finding) => finding.patternId)).toEqual(
        vector.expected_ids,
      );
    },
  );

  it("records the relative path on every finding", () => {
    const findings = findPrivacyFindings("/home/example/x", "a/b.md");
    expect(findings).toEqual([{ relativePath: "a/b.md", patternId: "PD3" }]);
  });
});

describe("normalizePrivacyComparableText", () => {
  it.each(
    NORMALIZATION_VECTORS.map((vector) => [vector.name, vector] as const),
  )(
    "normalizePrivacyComparableText returns the expected output for normalization vector %s",
    (_name, vector) => {
      // Act
      const actual = normalizePrivacyComparableText(vector.input);

      // Assert
      expect(actual).toBe(vector.expected);
    },
  );

  it("passes an unpaired surrogate through and leaves the text uncomposed", () => {
    // Arrange: an unpaired high surrogate, then a and a combining diaeresis.
    const text = String.fromCharCode(0xd800, 0x0061, 0x0308);

    // Act
    const actual = normalizePrivacyComparableText(text);

    // Assert
    expect(Array.from(actual, (char) => char.charCodeAt(0))).toEqual([
      0xd800, 0x0061, 0x0308,
    ]);
  });

  it("lowers through the pinned data without String.prototype.toLowerCase", () => {
    // Arrange: any call of toLowerCase throws, so the case fails if the guard
    // reads the case data of the running runtime.
    const normalizeWithoutToLowerCase = (
      text: string,
    ): { readonly actual: string; readonly calls: number } => {
      const spy = jest
        .spyOn(String.prototype, "toLowerCase")
        .mockImplementation(() => {
          throw new Error("toLowerCase must not be called");
        });
      try {
        const actual = normalizePrivacyComparableText(text);
        return { actual, calls: spy.mock.calls.length };
      } finally {
        spy.mockRestore();
      }
    };

    // Act
    const result = normalizeWithoutToLowerCase(
      String.fromCodePoint(0x00c4, 0x0042),
    );

    // Assert (after the restore, so no matcher meets the throwing spy)
    expect(result.actual).toBe(String.fromCodePoint(0x00e4, 0x0062));
    expect(result.calls).toBe(0);
  });

  it("skips NFC for text holding U+FFFE", () => {
    // Arrange: a, a combining diaeresis, and U+FFFE.
    const text = String.fromCharCode(0x0061, 0x0308, 0xfffe);

    // Act
    const actual = normalizePrivacyComparableText(text);

    // Assert
    expect(Array.from(actual, (char) => char.charCodeAt(0))).toEqual([
      0x0061, 0x0308, 0xfffe,
    ]);
  });
});

describe("PD5 git user name", () => {
  it("matches the provider value case-insensitively", () => {
    const findings = findPrivacyFindings(
      "EXAMPLE AUTHOR wrote this",
      "x.md",
      resolveGitUserName(() => "Example Author"),
    );
    expect(findings.map((finding) => finding.patternId)).toEqual(["PD5"]);
  });

  const emptyProvider = (): string | undefined => "";
  const unsetProvider = (): string | undefined => undefined;
  const throwingProvider = (): string | undefined => {
    throw new Error("provider failed");
  };
  const providers: ReadonlyArray<readonly [string, () => string | undefined]> =
    [
      ["empty", emptyProvider],
      ["unset", unsetProvider],
      ["throwing", throwingProvider],
    ];

  it.each(providers)("is skipped for an %s provider", (_label, provider) => {
    const findings = findPrivacyFindings(
      "Example Author",
      "x.md",
      resolveGitUserName(provider),
    );
    expect(findings).toEqual([]);
  });

  it("is skipped when no provider is supplied", () => {
    expect(resolveGitUserName()).toBeUndefined();
  });
});

describe("assertNoPrivacyFindings", () => {
  it("returns without error when no entry has a finding", () => {
    expect(() =>
      assertNoPrivacyFindings(
        [{ relativePath: "a.md", text: "clean text" }],
        "Example Author",
      ),
    ).not.toThrow();
  });

  it("lists every finding as <relative path> (<pattern id>) without the matched text", () => {
    // Arrange
    const entries = [
      { relativePath: ".claude/a.md", text: "C:\\Users\\example\\x" },
      { relativePath: "b/c.md", text: "mail someone@example.invalid" },
      { relativePath: "d.md", text: "by Example Author" },
    ];

    // Act
    let message = "";
    try {
      assertNoPrivacyFindings(entries, "Example Author");
    } catch (error) {
      message = (error as Error).message;
    }

    // Assert
    expect(message).toContain(".claude/a.md (PD1)");
    expect(message).toContain("b/c.md (PD4)");
    expect(message).toContain("d.md (PD5)");
    expect(message).not.toContain("example\\x");
    expect(message).not.toContain("someone@example.invalid");
    expect(message).not.toContain("Example Author");
  });
});

describe("readGitUserName", () => {
  it("returns the trimmed value and asks for git config user.name", () => {
    // Arrange
    const runner = fixedRunner({
      stdout: "  Example Author  ",
      stderr: "",
      code: 0,
    });

    // Act
    const value = readGitUserName(runner, "/dest");

    // Assert
    expect(value).toBe("Example Author");
    expect(runner.calls).toEqual([["git", "config", "user.name"]]);
  });

  it("returns undefined on a non-zero exit", () => {
    const runner = fixedRunner({ stdout: "", stderr: "unset", code: 1 });
    expect(readGitUserName(runner)).toBeUndefined();
  });

  it("returns undefined for an empty value", () => {
    const runner = fixedRunner({ stdout: "   ", stderr: "", code: 0 });
    expect(readGitUserName(runner)).toBeUndefined();
  });

  it("returns undefined when the runner throws", () => {
    const runner: CommandRunner = {
      run() {
        throw new Error("spawn failed");
      },
    };
    expect(readGitUserName(runner)).toBeUndefined();
  });
});

describe("guard over the real payload roots", () => {
  it("reports zero findings across the five payload roots with an empty user name", () => {
    // Arrange
    const fs = new ReadThroughPushDownFileSystem(
      EXTENSION_ROOT,
      buildInMemoryFileSystem(),
    );
    const entries = PAYLOAD_ROOTS.flatMap((root) => {
      const base = `${EXTENSION_ROOT}/resources/${root}`;
      return fs.listFiles(base).map((path) => ({
        relativePath: path.slice(EXTENSION_ROOT.length + 1),
        text: fs.readTextFile(path),
      }));
    });

    // Act and Assert
    expect(entries.length).toBeGreaterThan(0);
    expect(
      entries.some((entry) =>
        entry.relativePath.endsWith(
          "claude-customizations/.claude/settings.json",
        ),
      ),
    ).toBe(true);
    expect(() => assertNoPrivacyFindings(entries, "")).not.toThrow();
  });
});
