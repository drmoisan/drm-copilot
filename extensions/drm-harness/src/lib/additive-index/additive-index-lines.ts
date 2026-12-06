/**
 * Line model of the additive index resolver (issue #1248).
 *
 * Pure helpers that decode one stage blob, split its text into lines that
 * keep their own terminators, and read the link target of a pointer line.
 * The module has no `vscode` import and performs no I/O.
 */

/** Terminator of one line; `""` marks an unterminated final line. */
export type LineTerminator = "" | "\n" | "\r\n" | "\r";

/** One line of an index file, with its own terminator. */
export interface IndexLine {
  readonly content: string;
  readonly terminator: LineTerminator;
}

/** Decoded text of one stage blob and its byte-order-mark flag. */
export interface DecodedIndexBlob {
  readonly text: string;
  readonly hasBom: boolean;
}

/**
 * Pointer-line pattern of the spec: a list marker, a link title that may hold
 * escaped characters, and a link target that may be wrapped in angle brackets
 * and followed by a quoted link title.
 */
const POINTER_LINE_PATTERN =
  /^\s*[-*+]\s+\[(?:[^\]\\]|\\.)*\]\(\s*<?([^)\s>]+)>?(?:\s+"[^"]*")?\s*\)/;

/**
 * Decode one stage blob with a fatal UTF-8 decoder.
 *
 * A leading UTF-8 byte-order mark (`EF BB BF`) is removed from the text and
 * reported through `hasBom`.
 *
 * @param bytes Raw blob bytes.
 * @returns The decoded text and BOM flag, or `null` for invalid UTF-8.
 */
export function decodeIndexBlob(bytes: Uint8Array): DecodedIndexBlob | null {
  const hasBom =
    bytes.length >= 3 &&
    bytes[0] === 0xef &&
    bytes[1] === 0xbb &&
    bytes[2] === 0xbf;
  const body = hasBom ? bytes.subarray(3) : bytes;
  try {
    const text = new TextDecoder("utf-8", {
      fatal: true,
      ignoreBOM: true,
    }).decode(body);
    return { text, hasBom };
  } catch {
    return null;
  }
}

/**
 * Split text into lines that keep their own terminators.
 *
 * `\r\n`, `\n`, and `\r` each end a line; a final run of characters without a
 * terminator is a line with terminator `""`. Joining `content + terminator`
 * of every line reproduces the input exactly.
 *
 * @param text Decoded text.
 * @returns The lines in order; an empty text yields no lines.
 */
export function splitIndexLines(text: string): IndexLine[] {
  const lines: IndexLine[] = [];
  let start = 0;
  let index = 0;
  while (index < text.length) {
    const char = text[index];
    if (char === "\n") {
      lines.push({ content: text.slice(start, index), terminator: "\n" });
      index += 1;
      start = index;
    } else if (char === "\r") {
      const terminator = text[index + 1] === "\n" ? "\r\n" : "\r";
      lines.push({ content: text.slice(start, index), terminator });
      index += terminator.length;
      start = index;
    } else {
      index += 1;
    }
  }
  if (start < text.length) {
    lines.push({ content: text.slice(start), terminator: "" });
  }
  return lines;
}

/**
 * Join lines back into text.
 *
 * @param lines Lines with their terminators.
 * @returns The concatenated text.
 */
export function joinIndexLines(lines: ReadonlyArray<IndexLine>): string {
  return lines.map((line) => line.content + line.terminator).join("");
}

/**
 * Read the normalized link target of a pointer line.
 *
 * The target is normalized by converting `\` to `/` and removing a leading
 * `./`; a `#fragment` is kept. Comparison of targets is ordinal.
 *
 * @param content Line content without its terminator.
 * @returns The normalized target, or `null` for a non-pointer line.
 */
export function extractLinkTarget(content: string): string | null {
  const match = POINTER_LINE_PATTERN.exec(content);
  const target = match?.[1];
  if (target === undefined) {
    return null;
  }
  const slashed = target.replace(/\\/g, "/");
  return slashed.startsWith("./") ? slashed.slice(2) : slashed;
}
