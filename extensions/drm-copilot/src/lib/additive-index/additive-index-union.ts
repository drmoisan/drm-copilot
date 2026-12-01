/**
 * Positional gap union of a purely additive index conflict (issue #1248).
 *
 * Base lines stay in place; each gap receives the stage 2 (ours) additions,
 * then the stage 3 (theirs) additions. Only theirs-added lines are dropped as
 * duplicates. A side that removed or changed a base line, or a BOM or line
 * ending change, refuses the path. The module is pure and has no `vscode`
 * import.
 */

import {
  extractLinkTarget,
  joinIndexLines,
  splitIndexLines,
  type DecodedIndexBlob,
  type IndexLine,
  type LineTerminator,
} from "./additive-index-lines";

/** Closed set of refusal reasons, in spec order. */
export const REFUSAL_REASONS = [
  "deleted_on_one_side",
  "not_regular_file",
  "not_utf8",
  "bom_changed",
  "line_ending_changed",
  "ours_not_additive",
  "theirs_not_additive",
  "postcondition_failed",
] as const;

/** One refusal reason. */
export type RefusalReason = (typeof REFUSAL_REASONS)[number];

/** A refused path outcome. */
export interface RefusedOutcome {
  readonly kind: "refused";
  readonly reason: RefusalReason;
  readonly detail: string;
}

/** A resolved path outcome; `text` excludes the BOM. */
export interface ResolvedOutcome {
  readonly kind: "resolved";
  readonly text: string;
  readonly hasBom: boolean;
  readonly addedFromOurs: number;
  readonly addedFromTheirs: number;
  readonly duplicatesDropped: number;
}

/** Outcome of {@link mergeAdditiveIndex}. */
export type UnionOutcome = ResolvedOutcome | RefusedOutcome;

/** Decoded stages of one conflicted path; `base` is `null` for add/add. */
export interface AdditiveIndexStages {
  readonly base: DecodedIndexBlob | null;
  readonly ours: DecodedIndexBlob;
  readonly theirs: DecodedIndexBlob;
}

/** Lines of the three sides, as the post-condition reads them. */
export interface AdditiveIndexSideLines {
  readonly base: ReadonlyArray<IndexLine>;
  readonly ours: ReadonlyArray<IndexLine>;
  readonly theirs: ReadonlyArray<IndexLine>;
}

/** The lines one side added in each gap; `gaps.length` is base length + 1. */
interface SideAdditions {
  readonly gaps: ReadonlyArray<ReadonlyArray<IndexLine>>;
  /** Terminator of the side's line matched to each base line. */
  readonly matchedTerminators: ReadonlyArray<LineTerminator>;
}

/**
 * Build a refused outcome.
 *
 * @param reason Refusal reason.
 * @param detail Human-readable detail.
 * @returns The outcome.
 */
function refuse(reason: RefusalReason, detail: string): RefusedOutcome {
  return { kind: "refused", reason, detail };
}

/**
 * Match the base lines as an ordered subsequence of one side (greedy,
 * leftmost, content compared without the terminator).
 *
 * @param base Base lines.
 * @param side The side's lines.
 * @param stage Stage number of the side, for the refusal detail.
 * @returns The side's additions per gap, or a refusal.
 */
function matchSide(
  base: ReadonlyArray<IndexLine>,
  side: ReadonlyArray<IndexLine>,
  stage: 2 | 3,
): SideAdditions | RefusedOutcome {
  const gaps: IndexLine[][] = [];
  const matchedTerminators: LineTerminator[] = [];
  let position = 0;
  for (const [baseIndex, baseLine] of base.entries()) {
    let found = position;
    while (found < side.length && side[found]?.content !== baseLine.content) {
      found += 1;
    }
    const matched = side[found];
    if (matched === undefined) {
      return refuse(
        stage === 2 ? "ours_not_additive" : "theirs_not_additive",
        `base line ${String(baseIndex + 1)} is absent from stage ${String(stage)}`,
      );
    }
    const isLastBaseLine = baseIndex === base.length - 1;
    const gainedFinalTerminator = isLastBaseLine && baseLine.terminator === "";
    if (matched.terminator !== baseLine.terminator && !gainedFinalTerminator) {
      return refuse(
        "line_ending_changed",
        `base line ${String(baseIndex + 1)} changed its line ending in stage ${String(stage)}`,
      );
    }
    gaps.push(side.slice(position, found));
    matchedTerminators.push(matched.terminator);
    position = found + 1;
  }
  gaps.push(side.slice(position));
  return { gaps, matchedTerminators };
}

/**
 * Return the length of the longest common prefix of two line lists (content
 * and terminator equal).
 *
 * @param left First list.
 * @param right Second list.
 * @returns The prefix length.
 */
function commonPrefixLength(
  left: ReadonlyArray<IndexLine>,
  right: ReadonlyArray<IndexLine>,
): number {
  let length = 0;
  while (
    length < left.length &&
    length < right.length &&
    left[length]?.content === right[length]?.content &&
    left[length]?.terminator === right[length]?.terminator
  ) {
    length += 1;
  }
  return length;
}

/**
 * Pick the dominant terminator: the first terminator of the base, otherwise
 * of ours, otherwise `\n`.
 *
 * @param base Base lines.
 * @param ours Ours lines.
 * @returns The dominant terminator.
 */
function dominantTerminator(
  base: ReadonlyArray<IndexLine>,
  ours: ReadonlyArray<IndexLine>,
): LineTerminator {
  for (const lines of [base, ours]) {
    const terminated = lines.find((line) => line.terminator !== "");
    if (terminated !== undefined) {
      return terminated.terminator;
    }
  }
  return "\n";
}

/** Duplicate keys of the lines already present in the output. */
interface DuplicateKeys {
  readonly targets: ReadonlySet<string>;
  readonly texts: ReadonlySet<string>;
}

/**
 * Collect the link targets and non-blank texts of the given lines.
 *
 * @param lines Base and ours-added lines.
 * @returns The duplicate keys.
 */
function collectDuplicateKeys(lines: ReadonlyArray<IndexLine>): DuplicateKeys {
  const targets = new Set<string>();
  const texts = new Set<string>();
  for (const line of lines) {
    const target = extractLinkTarget(line.content);
    if (target !== null) {
      targets.add(target);
    } else if (line.content.trim() !== "") {
      texts.add(line.content);
    }
  }
  return { targets, texts };
}

/**
 * Decide whether a theirs-added line duplicates a base or ours line.
 *
 * @param line The theirs-added line.
 * @param keys Duplicate keys of the base and ours lines.
 * @returns True when the line is dropped.
 */
function isDuplicate(line: IndexLine, keys: DuplicateKeys): boolean {
  const target = extractLinkTarget(line.content);
  if (target !== null) {
    return keys.targets.has(target);
  }
  return line.content.trim() !== "" && keys.texts.has(line.content);
}

/**
 * Count the occurrences of each line content.
 *
 * @param lines Lines.
 * @returns Content to count.
 */
function countContents(lines: ReadonlyArray<IndexLine>): Map<string, number> {
  const counts = new Map<string, number>();
  for (const line of lines) {
    counts.set(line.content, (counts.get(line.content) ?? 0) + 1);
  }
  return counts;
}

/**
 * Check the never-drop post-condition: every base, ours, and theirs line
 * content is present in the output as often as on its side, except the
 * theirs-added lines dropped as duplicates.
 *
 * @param sides Lines of the three sides.
 * @param output Output lines.
 * @param droppedFromTheirs Theirs-added lines dropped as duplicates.
 * @returns A `postcondition_failed` refusal, or `null` when the check holds.
 */
export function checkNeverDropPostcondition(
  sides: AdditiveIndexSideLines,
  output: ReadonlyArray<IndexLine>,
  droppedFromTheirs: ReadonlyArray<IndexLine>,
): RefusedOutcome | null {
  const outputCounts = countContents(output);
  const droppedCounts = countContents(droppedFromTheirs);
  const checks: ReadonlyArray<readonly [string, ReadonlyArray<IndexLine>]> = [
    ["base", sides.base],
    ["ours", sides.ours],
    ["theirs", sides.theirs],
  ];
  for (const [name, lines] of checks) {
    for (const [content, count] of countContents(lines)) {
      const exempt = name === "theirs" ? (droppedCounts.get(content) ?? 0) : 0;
      if ((outputCounts.get(content) ?? 0) < count - exempt) {
        return refuse(
          "postcondition_failed",
          `a ${name} line is missing from the union output: ${content}`,
        );
      }
    }
  }
  return null;
}

/**
 * Merge the three stages of one purely additive index conflict.
 *
 * @param stages Decoded stages; `base` is `null` for an add/add conflict.
 * @returns The union text and counts, or a refusal.
 */
export function mergeAdditiveIndex(stages: AdditiveIndexStages): UnionOutcome {
  const bomFlags = [stages.base, stages.ours, stages.theirs]
    .filter((stage): stage is DecodedIndexBlob => stage !== null)
    .map((stage) => stage.hasBom);
  if (bomFlags.some((flag) => flag !== bomFlags[0])) {
    return refuse("bom_changed", "the stages differ in their byte-order mark");
  }

  const oursLines = splitIndexLines(stages.ours.text);
  const theirsLines = splitIndexLines(stages.theirs.text);
  const baseLines =
    stages.base === null
      ? oursLines.slice(0, commonPrefixLength(oursLines, theirsLines))
      : splitIndexLines(stages.base.text);

  const ours = matchSide(baseLines, oursLines, 2);
  if ("kind" in ours) {
    return ours;
  }
  const theirs = matchSide(baseLines, theirsLines, 3);
  if ("kind" in theirs) {
    return theirs;
  }

  const keys = collectDuplicateKeys([...baseLines, ...ours.gaps.flat()]);
  const output: IndexLine[] = [];
  const dropped: IndexLine[] = [];
  let addedFromTheirs = 0;
  for (const [gapIndex, oursGap] of ours.gaps.entries()) {
    if (gapIndex > 0) {
      const baseLine = baseLines[gapIndex - 1] as IndexLine;
      const terminator =
        baseLine.terminator !== ""
          ? baseLine.terminator
          : ours.matchedTerminators[gapIndex - 1] ||
            (theirs.matchedTerminators[gapIndex - 1] ?? "");
      output.push({ content: baseLine.content, terminator });
    }
    output.push(...oursGap);
    for (const line of theirs.gaps[gapIndex] ?? []) {
      if (isDuplicate(line, keys)) {
        dropped.push(line);
      } else {
        output.push(line);
        addedFromTheirs += 1;
      }
    }
  }

  const dominant = dominantTerminator(baseLines, oursLines);
  const terminated = output.map((line, index) =>
    line.terminator === "" && index < output.length - 1
      ? { content: line.content, terminator: dominant }
      : line,
  );

  const violation = checkNeverDropPostcondition(
    { base: baseLines, ours: oursLines, theirs: theirsLines },
    terminated,
    dropped,
  );
  if (violation !== null) {
    return violation;
  }
  return {
    kind: "resolved",
    text: joinIndexLines(terminated),
    hasBom: stages.ours.hasBom,
    addedFromOurs: ours.gaps.reduce((total, gap) => total + gap.length, 0),
    addedFromTheirs,
    duplicatesDropped: dropped.length,
  };
}
