/**
 * Unit tests of the positional gap union (issue #1248, AC-1 to AC-14, AC-61,
 * AC-62, and the named union rules of the plan).
 *
 * Inputs are decoded stages built in code; CRLF, BOM, and unterminated final
 * lines are composed from string literals, so no file is involved.
 */
import { describe, expect, it } from "@jest/globals";

import {
  decodeIndexBlob,
  splitIndexLines,
} from "../../../src/lib/additive-index/additive-index-lines";
import {
  checkNeverDropPostcondition,
  mergeAdditiveIndex,
  REFUSAL_REASONS,
  type UnionOutcome,
} from "../../../src/lib/additive-index/additive-index-union";

import { blob } from "./additive-index-fakes";

/** Build a decoded stage from lines joined with LF terminators. */
function lf(...lines: string[]): { text: string; hasBom: boolean } {
  return { text: lines.map((line) => `${line}\n`).join(""), hasBom: false };
}

/** Build a decoded stage from raw text. */
function raw(text: string, hasBom = false): { text: string; hasBom: boolean } {
  return { text, hasBom };
}

/** Assert a resolved outcome and return it. */
function expectResolved(
  outcome: UnionOutcome,
): Extract<UnionOutcome, { kind: "resolved" }> {
  if (outcome.kind !== "resolved") {
    throw new Error(
      `expected resolved, got ${outcome.reason}: ${outcome.detail}`,
    );
  }
  return outcome;
}

const header = "# Memory Index";
const blank = "";

describe("mergeAdditiveIndex: base-present union", () => {
  it("AC-1: ours and theirs appends follow the base, each once", () => {
    // Arrange
    const base = lf(header, blank, "- [a](a.md)");
    const ours = lf(header, blank, "- [a](a.md)", "- [o](o.md)");
    const theirs = lf(header, blank, "- [a](a.md)", "- [t](t.md)");

    // Act
    const outcome = expectResolved(mergeAdditiveIndex({ base, ours, theirs }));

    // Assert
    expect(outcome.text).toBe(
      lf(header, blank, "- [a](a.md)", "- [o](o.md)", "- [t](t.md)").text,
    );
    expect(outcome.addedFromOurs).toBe(1);
    expect(outcome.addedFromTheirs).toBe(1);
    expect(outcome.duplicatesDropped).toBe(0);
  });

  it("AC-2: only ours adds lines; the result equals ours", () => {
    const base = lf(header, "- [a](a.md)");
    const ours = lf(header, "- [a](a.md)", "- [o1](o1.md)", "- [o2](o2.md)");
    const outcome = expectResolved(
      mergeAdditiveIndex({ base, ours, theirs: base }),
    );
    expect(outcome.text).toBe(ours.text);
    expect(outcome.addedFromOurs).toBe(2);
    expect(outcome.addedFromTheirs).toBe(0);
  });

  it("AC-3: only theirs adds lines; the result equals theirs", () => {
    const base = lf(header, "- [a](a.md)");
    const theirs = lf(header, "- [a](a.md)", "- [t](t.md)");
    const outcome = expectResolved(
      mergeAdditiveIndex({ base, ours: base, theirs }),
    );
    expect(outcome.text).toBe(theirs.text);
    expect(outcome.addedFromOurs).toBe(0);
    expect(outcome.addedFromTheirs).toBe(1);
  });

  it("AC-4: additions stay in their own gaps, ours before theirs, base lines in place", () => {
    // Arrange
    const base = lf("B1", "B2");
    const ours = lf("o0", "B1", "o1", "B2", "o2");
    const theirs = lf("t0", "B1", "t1", "B2", "t2");

    // Act
    const outcome = expectResolved(mergeAdditiveIndex({ base, ours, theirs }));

    // Assert
    expect(outcome.text).toBe(
      lf("o0", "t0", "B1", "o1", "t1", "B2", "o2", "t2").text,
    );
    expect(outcome.addedFromOurs).toBe(3);
    expect(outcome.addedFromTheirs).toBe(3);
  });

  it("base lines match the leftmost occurrence", () => {
    const outcome = expectResolved(
      mergeAdditiveIndex({
        base: lf("a", "b"),
        ours: lf("a", "x", "a", "b"),
        theirs: lf("y", "a", "b"),
      }),
    );
    expect(outcome.text).toBe(lf("y", "a", "x", "a", "b").text);
  });

  it("an empty base file is a single gap: ours, then theirs", () => {
    const outcome = expectResolved(
      mergeAdditiveIndex({
        base: raw(""),
        ours: lf("- [o](o.md)"),
        theirs: lf("- [t](t.md)"),
      }),
    );
    expect(outcome.text).toBe(lf("- [o](o.md)", "- [t](t.md)").text);
  });
});

describe("mergeAdditiveIndex: base-absent union", () => {
  it("AC-5: shared frontmatter prefix, then the ours remainder, then the deduplicated theirs remainder", () => {
    // Arrange
    const frontmatter = ["---", "name: index", "---", blank];
    const ours = lf(...frontmatter, "- [o](o.md)", "- [s](shared.md)");
    const theirs = lf(...frontmatter, "- [t](t.md)", "- [S2](shared.md)");

    // Act
    const outcome = expectResolved(
      mergeAdditiveIndex({ base: null, ours, theirs }),
    );

    // Assert
    expect(outcome.text).toBe(
      lf(...frontmatter, "- [o](o.md)", "- [s](shared.md)", "- [t](t.md)").text,
    );
    expect(outcome.addedFromOurs).toBe(2);
    expect(outcome.addedFromTheirs).toBe(1);
    expect(outcome.duplicatesDropped).toBe(1);
  });

  it("AC-5: identical sides give the shared text unchanged", () => {
    const side = lf(header, "- [a](a.md)");
    const outcome = expectResolved(
      mergeAdditiveIndex({ base: null, ours: side, theirs: side }),
    );
    expect(outcome.text).toBe(side.text);
    expect(outcome.addedFromOurs).toBe(0);
  });
});

describe("mergeAdditiveIndex: deduplication", () => {
  it("AC-6: a theirs-added pointer with an existing target and a different title is dropped and counted", () => {
    const base = lf(header);
    const ours = lf(header, "- [First title](note.md)");
    const theirs = lf(header, "- [Second title](./note.md)");
    const outcome = expectResolved(mergeAdditiveIndex({ base, ours, theirs }));
    expect(outcome.text).toBe(lf(header, "- [First title](note.md)").text);
    expect(outcome.duplicatesDropped).toBe(1);
    expect(outcome.addedFromTheirs).toBe(0);
  });

  it("AC-7: same title with different targets, blank lines, and same-side duplicates are kept; an exact theirs duplicate non-pointer is dropped", () => {
    // Arrange
    const base = lf(header);
    const ours = lf(header, "- [Same](one.md)", blank, "note", "note");
    const theirs = lf(
      header,
      "- [Same](two.md)",
      blank,
      "note",
      "- [x](x.md)",
      "- [x2](x.md)",
    );

    // Act
    const outcome = expectResolved(mergeAdditiveIndex({ base, ours, theirs }));

    // Assert
    expect(outcome.text).toBe(
      lf(
        header,
        "- [Same](one.md)",
        blank,
        "note",
        "note",
        "- [Same](two.md)",
        blank,
        "- [x](x.md)",
        "- [x2](x.md)",
      ).text,
    );
    expect(outcome.duplicatesDropped).toBe(1);
    expect(outcome.addedFromTheirs).toBe(4);
  });

  it("targets differing only in case are both kept", () => {
    const base = lf(header, "- [lower](foo.md)");
    const theirs = lf(header, "- [lower](foo.md)", "- [upper](Foo.md)");
    const outcome = expectResolved(
      mergeAdditiveIndex({ base, ours: base, theirs }),
    );
    expect(outcome.text).toBe(theirs.text);
    expect(outcome.duplicatesDropped).toBe(0);
  });

  it("AC-61: targets differing only in case or only by fragment are both kept", () => {
    const base = lf(header, "- [lower](foo.md)", "- [a](a.md)");
    const theirs = lf(
      header,
      "- [lower](foo.md)",
      "- [a](a.md)",
      "- [upper](Foo.md)",
      "- [frag](a.md#x)",
    );
    const outcome = expectResolved(
      mergeAdditiveIndex({ base, ours: base, theirs }),
    );
    expect(outcome.text).toBe(theirs.text);
    expect(outcome.duplicatesDropped).toBe(0);
  });

  it("targets differing only by fragment are both kept", () => {
    const base = lf(header, "- [a](a.md)");
    const theirs = lf(header, "- [a](a.md)", "- [frag](a.md#x)");
    const outcome = expectResolved(
      mergeAdditiveIndex({ base, ours: base, theirs }),
    );
    expect(outcome.text).toBe(theirs.text);
    expect(outcome.duplicatesDropped).toBe(0);
  });

  it("AC-62: ours-added pointer duplicating a base target is kept", () => {
    const base = lf(header, "- [a](a.md)");
    const ours = lf(header, "- [a](a.md)", "- [again](a.md)");
    const outcome = expectResolved(
      mergeAdditiveIndex({ base, ours, theirs: base }),
    );
    expect(outcome.text).toBe(ours.text);
    expect(outcome.addedFromOurs).toBe(1);
  });

  it("AC-62: duplicate base targets are kept", () => {
    const base = lf("- [a](a.md)", "middle", "- [a again](a.md)");
    const ours = lf(
      "- [a](a.md)",
      "middle",
      "- [a again](a.md)",
      "- [o](o.md)",
    );
    const outcome = expectResolved(
      mergeAdditiveIndex({ base, ours, theirs: base }),
    );
    expect(outcome.text).toBe(ours.text);
  });

  it("AC-62: shared target added on both sides keeps the ours line", () => {
    const base = lf(header);
    const ours = lf(header, "- [Ours](shared.md)");
    const theirs = lf(header, "- [Theirs](shared.md)");
    const outcome = expectResolved(mergeAdditiveIndex({ base, ours, theirs }));
    expect(outcome.text).toBe(ours.text);
    expect(outcome.addedFromOurs).toBe(1);
    expect(outcome.duplicatesDropped).toBe(1);
  });

  it("theirs-added pointer duplicating a base target is dropped", () => {
    const base = lf(header, "- [a](a.md)");
    const theirs = lf(header, "- [a](a.md)", "- [renamed](a.md)");
    const outcome = expectResolved(
      mergeAdditiveIndex({ base, ours: base, theirs }),
    );
    expect(outcome.text).toBe(base.text);
    expect(outcome.duplicatesDropped).toBe(1);
  });

  it("a theirs-added pointer duplicating a base line that follows it is dropped", () => {
    const base = lf("- [a](a.md)");
    const theirs = lf("- [early](a.md)", "- [a](a.md)");
    const outcome = expectResolved(
      mergeAdditiveIndex({ base, ours: base, theirs }),
    );
    expect(outcome.text).toBe(base.text);
    expect(outcome.duplicatesDropped).toBe(1);
  });
});

describe("mergeAdditiveIndex: refusals", () => {
  it("AC-8: a base line removed from ours refuses with ours_not_additive", () => {
    const outcome = mergeAdditiveIndex({
      base: lf("a", "b"),
      ours: lf("a"),
      theirs: lf("a", "b", "t"),
    });
    expect(outcome).toEqual({
      kind: "refused",
      reason: "ours_not_additive",
      detail: "base line 2 is absent from stage 2",
    });
  });

  it("AC-8: a base line removed from theirs refuses with theirs_not_additive", () => {
    const outcome = mergeAdditiveIndex({
      base: lf("a", "b"),
      ours: lf("a", "b", "o"),
      theirs: lf("b"),
    });
    expect(outcome).toEqual({
      kind: "refused",
      reason: "theirs_not_additive",
      detail: "base line 1 is absent from stage 3",
    });
  });

  it("AC-9: a base line edited on ours or on theirs refuses on that side", () => {
    const base = lf("- [a](a.md)");
    const edited = lf("- [a edited](a.md)");
    expect(
      mergeAdditiveIndex({ base, ours: edited, theirs: base }),
    ).toMatchObject({
      reason: "ours_not_additive",
    });
    expect(
      mergeAdditiveIndex({ base, ours: base, theirs: edited }),
    ).toMatchObject({
      reason: "theirs_not_additive",
    });
  });

  it("AC-10: a base line whose terminator changes on either side refuses with line_ending_changed", () => {
    const base = raw("a\r\nb\r\n");
    const changed = raw("a\nb\r\nc\r\n");
    expect(
      mergeAdditiveIndex({ base, ours: changed, theirs: base }),
    ).toMatchObject({
      reason: "line_ending_changed",
    });
    expect(
      mergeAdditiveIndex({ base, ours: base, theirs: changed }),
    ).toMatchObject({
      reason: "line_ending_changed",
    });
  });

  it("AC-10: a base final line without a terminator that gains one is accepted", () => {
    const outcome = expectResolved(
      mergeAdditiveIndex({
        base: raw("a\nb"),
        ours: raw("a\nb\nc\n"),
        theirs: raw("a\nb"),
      }),
    );
    expect(outcome.text).toBe("a\nb\nc\n");
  });

  it("AC-10: a base final line that gains a terminator on both sides keeps it", () => {
    const outcome = expectResolved(
      mergeAdditiveIndex({
        base: raw("a\nb"),
        ours: raw("a\nb\n"),
        theirs: raw("a\nb\n"),
      }),
    );
    expect(outcome.text).toBe("a\nb\n");
  });

  it("AC-11: stages whose BOM flags differ refuse with bom_changed", () => {
    expect(
      mergeAdditiveIndex({
        base: raw("a\n", true),
        ours: raw("a\nb\n", true),
        theirs: raw("a\nc\n", false),
      }),
    ).toMatchObject({ kind: "refused", reason: "bom_changed" });
    expect(
      mergeAdditiveIndex({
        base: null,
        ours: raw("a\n", false),
        theirs: raw("a\n", true),
      }),
    ).toMatchObject({ reason: "bom_changed" });
  });

  it("AC-14: the post-condition refuses a crafted output that drops a line", () => {
    // Arrange
    const sides = {
      base: splitIndexLines("a\n"),
      ours: splitIndexLines("a\no\n"),
      theirs: splitIndexLines("a\nt\n"),
    };
    const crafted = splitIndexLines("a\no\n");

    // Act
    const outcome = checkNeverDropPostcondition(sides, crafted, []);

    // Assert
    expect(outcome).toEqual({
      kind: "refused",
      reason: "postcondition_failed",
      detail: "a theirs line is missing from the union output: t",
    });
  });

  it("AC-14: the post-condition refuses a crafted output that lost a repeated base line", () => {
    const sides = {
      base: splitIndexLines("a\na\n"),
      ours: splitIndexLines("a\na\n"),
      theirs: splitIndexLines("a\na\n"),
    };
    expect(
      checkNeverDropPostcondition(sides, splitIndexLines("a\n"), []),
    ).toMatchObject({ reason: "postcondition_failed" });
  });

  it("postcondition accepts deduplicated theirs lines", () => {
    const sides = {
      base: splitIndexLines("a\n"),
      ours: splitIndexLines("a\n- [o](x.md)\n"),
      theirs: splitIndexLines("a\n- [t](x.md)\n"),
    };
    const output = splitIndexLines("a\n- [o](x.md)\n");
    expect(
      checkNeverDropPostcondition(
        sides,
        output,
        splitIndexLines("- [t](x.md)\n"),
      ),
    ).toBeNull();
  });

  it("refusal reasons are exactly the eight spec reasons", () => {
    expect([...REFUSAL_REASONS]).toEqual([
      "deleted_on_one_side",
      "not_regular_file",
      "not_utf8",
      "bom_changed",
      "line_ending_changed",
      "ours_not_additive",
      "theirs_not_additive",
      "postcondition_failed",
    ]);
  });
});

describe("mergeAdditiveIndex: line endings and BOM", () => {
  it("AC-12: CRLF on all stages gives CRLF on every emitted line, and a common BOM is kept", () => {
    // Arrange
    const base = raw("# I\r\n- [a](a.md)\r\n", true);
    const ours = raw("# I\r\n- [a](a.md)\r\n- [o](o.md)", true);
    const theirs = raw("# I\r\n- [a](a.md)\r\n- [t](t.md)\r\n", true);

    // Act
    const outcome = expectResolved(mergeAdditiveIndex({ base, ours, theirs }));

    // Assert
    expect(outcome.text).toBe(
      "# I\r\n- [a](a.md)\r\n- [o](o.md)\r\n- [t](t.md)\r\n",
    );
    expect(outcome.hasBom).toBe(true);
  });

  it("AC-13: an unterminated side final line that is no longer last receives the dominant terminator", () => {
    const outcome = expectResolved(
      mergeAdditiveIndex({
        base: raw("a\r\n"),
        ours: raw("a\r\no"),
        theirs: raw("a\r\nt"),
      }),
    );
    expect(outcome.text).toBe("a\r\no\r\nt");
  });

  it("dominant terminator comes from base", () => {
    const outcome = expectResolved(
      mergeAdditiveIndex({
        base: raw("a\rb\r"),
        ours: raw("a\rb\ro"),
        theirs: raw("a\rb\rt\n"),
      }),
    );
    expect(outcome.text).toBe("a\rb\ro\rt\n");
  });

  it("dominant terminator comes from ours when base is absent", () => {
    const outcome = expectResolved(
      mergeAdditiveIndex({
        base: null,
        ours: raw("o1\r\no2"),
        theirs: raw("t1\n"),
      }),
    );
    expect(outcome.text).toBe("o1\r\no2\r\nt1\n");
  });

  it("dominant terminator is LF when no side has a terminator", () => {
    const outcome = expectResolved(
      mergeAdditiveIndex({ base: null, ours: raw("o"), theirs: raw("t") }),
    );
    expect(outcome.text).toBe("o\nt");
  });

  it("final line keeps theirs unterminated state", () => {
    const outcome = expectResolved(
      mergeAdditiveIndex({
        base: raw("a\n"),
        ours: raw("a\no\n"),
        theirs: raw("a\nt"),
      }),
    );
    expect(outcome.text).toBe("a\no\nt");
  });

  it("final line keeps theirs terminated state", () => {
    const outcome = expectResolved(
      mergeAdditiveIndex({
        base: raw("a\n"),
        ours: raw("a\no"),
        theirs: raw("a\nt\n"),
      }),
    );
    expect(outcome.text).toBe("a\no\nt\n");
  });
});

describe("mergeAdditiveIndex: agent memory index (issue #1273)", () => {
  it("AC-32: a MEMORY.md conflict keeps both appended entries and drops a duplicate link target", () => {
    // Arrange: decode base, ours, and theirs stages of an agent MEMORY.md from blobs.
    const decode = (text: string): { text: string; hasBom: boolean } => {
      const decoded = decodeIndexBlob(blob(text));
      if (decoded === null) {
        throw new Error("the memory index stage must decode as UTF-8");
      }
      return decoded;
    };
    const head =
      "# Agent Memory Index\n\n- [Existing](existing.md) - kept note\n";
    const base = decode(head);
    const ours = decode(`${head}- [Ours note](ours-note.md) - from ours\n`);
    const theirs = decode(
      `${head}- [Theirs note](theirs-note.md) - from theirs\n- [Ours again](./ours-note.md) - duplicate target\n`,
    );

    // Act
    const outcome = expectResolved(mergeAdditiveIndex({ base, ours, theirs }));

    // Assert
    expect(outcome.text).toBe(
      `${head}- [Ours note](ours-note.md) - from ours\n- [Theirs note](theirs-note.md) - from theirs\n`,
    );
    expect(outcome.addedFromOurs).toBe(1);
    expect(outcome.addedFromTheirs).toBe(1);
    expect(outcome.duplicatesDropped).toBe(1);
  });
});
