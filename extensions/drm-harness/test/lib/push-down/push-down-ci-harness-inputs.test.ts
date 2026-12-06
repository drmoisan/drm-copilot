/**
 * Contract table I of issue #1247: the `workflow_call` inputs of the four
 * harness workflows, written literally, with the completeness check in both
 * directions and an in-memory negative case. The workflows are read
 * read-only from `.github/workflows/`.
 */

import { readFileSync } from "node:fs";
import { join } from "node:path";

import { findBlock, workflowSteps } from "./push-down-ci-contract.test-helpers";

const REPO_ROOT = join(__dirname, "..", "..", "..", "..", "..");

/** One row of table I. */
interface InputRow {
  readonly id: string;
  readonly file: string;
  readonly input: string;
  readonly type: string;
  readonly defaultValue: string;
}

/** Table I, written literally (row I14 by decision D16). */
const TABLE_I: ReadonlyArray<InputRow> = [
  {
    id: "I01",
    file: "harness-dotnet.yml",
    input: "variant",
    type: "string",
    defaultValue: "modern",
  },
  {
    id: "I02",
    file: "harness-dotnet.yml",
    input: "working_directory",
    type: "string",
    defaultValue: ".",
  },
  {
    id: "I03",
    file: "harness-dotnet.yml",
    input: "artifact_name",
    type: "string",
    defaultValue: "dotnet-coverage",
  },
  {
    id: "I04",
    file: "harness-powershell.yml",
    input: "poshqc",
    type: "boolean",
    defaultValue: "true",
  },
  {
    id: "I05",
    file: "harness-powershell.yml",
    input: "harness_repository",
    type: "string",
    defaultValue: '""',
  },
  {
    id: "I06",
    file: "harness-powershell.yml",
    input: "harness_ref",
    type: "string",
    defaultValue: '""',
  },
  {
    id: "I07",
    file: "harness-powershell.yml",
    input: "working_directory",
    type: "string",
    defaultValue: ".",
  },
  {
    id: "I08",
    file: "harness-powershell.yml",
    input: "artifact_name",
    type: "string",
    defaultValue: "powershell-coverage",
  },
  {
    id: "I09",
    file: "harness-python.yml",
    input: "python_version",
    type: "string",
    defaultValue: '"3.13"',
  },
  {
    id: "I10",
    file: "harness-python.yml",
    input: "line_threshold",
    type: "number",
    defaultValue: "85",
  },
  {
    id: "I11",
    file: "harness-python.yml",
    input: "branch_threshold",
    type: "number",
    defaultValue: "75",
  },
  {
    id: "I12",
    file: "harness-python.yml",
    input: "working_directory",
    type: "string",
    defaultValue: ".",
  },
  {
    id: "I13",
    file: "harness-typescript.yml",
    input: "working_directory",
    type: "string",
    defaultValue: ".",
  },
  {
    id: "I14",
    file: "harness-python.yml",
    input: "artifact_name",
    type: "string",
    defaultValue: "python-coverage",
  },
];

/** The harness files that table I names. */
const FILES = [...new Set(TABLE_I.map((row) => row.file))];

/** One declared input: its type and default as written. */
interface DeclaredInput {
  readonly type: string;
  readonly defaultValue: string;
}

/** Parse the `workflow_call` inputs, with type and default. */
function declaredInputs(text: string): Map<string, DeclaredInput> {
  const inputs = new Map<string, { type: string; defaultValue: string }>();
  let current: { type: string; defaultValue: string } | undefined;
  for (const line of findBlock(text, "    inputs:").slice(1)) {
    const name = /^ {6}([A-Za-z0-9_-]+):\s*$/.exec(line);
    if (name?.[1] !== undefined) {
      current = { type: "", defaultValue: "" };
      inputs.set(name[1], current);
      continue;
    }
    const field = /^ {8}(type|default):\s*(.*?)\s*$/.exec(line);
    if (current !== undefined && field?.[1] === "type") {
      current.type = field[2] ?? "";
    } else if (current !== undefined && field?.[1] === "default") {
      current.defaultValue = field[2] ?? "";
    }
  }
  return inputs;
}

/** Read a harness workflow by file name. */
function workflow(file: string): string {
  return readFileSync(
    join(REPO_ROOT, ".github", "workflows", file),
    "utf8",
  ).replace(/\r\n?/g, "\n");
}

/**
 * Compare the table I rows of one file with its declared inputs.
 *
 * @returns Declared inputs absent from the table, and table rows absent from the file.
 */
function compareInputScope(
  file: string,
  text: string,
  rows: ReadonlyArray<InputRow>,
): { extra: string[]; removed: string[] } {
  const declared = [...declaredInputs(text).keys()];
  const expected = rows
    .filter((row) => row.file === file)
    .map((row) => row.input);
  return {
    extra: declared.filter((name) => !expected.includes(name)),
    removed: expected.filter((name) => !declared.includes(name)),
  };
}

/** Return the job blocks of a workflow (two-space keys under `jobs:`). */
function jobBlocks(text: string): string[][] {
  const lines = text.split("\n");
  const start = lines.indexOf("jobs:");
  const jobs: string[][] = [];
  for (const line of lines.slice(start + 1)) {
    if (/^ {2}[A-Za-z0-9_-]+:\s*$/.test(line)) {
      jobs.push([line]);
    } else if (
      jobs.length > 0 &&
      (line.startsWith("   ") || line.trim() === "")
    ) {
      jobs[jobs.length - 1]?.push(line);
    } else if (/^\S/.test(line)) {
      break;
    }
  }
  return jobs;
}

/** Return the upload-artifact steps of a workflow. */
function uploadSteps(text: string): string[] {
  return workflowSteps(text).filter((step) =>
    step.includes("uses: actions/upload-artifact@"),
  );
}

describe("harness workflow inputs (table I)", () => {
  it.each(TABLE_I)("harness input $id matches table I", (row) => {
    // Arrange
    const text = workflow(row.file);

    // Act
    const declared = declaredInputs(text).get(row.input);

    // Assert
    expect(declared).toEqual({
      type: row.type,
      defaultValue: row.defaultValue,
    });
    if (row.input === "working_directory") {
      for (const job of jobBlocks(text)) {
        expect(job.join("\n")).toContain(
          "    defaults:\n      run:\n        working-directory: ${{ inputs.working_directory }}",
        );
      }
      for (const step of uploadSteps(text)) {
        expect(step).toMatch(
          /\n {10}path: \$\{\{ inputs\.working_directory \}\}\//,
        );
      }
      if (row.file === "harness-typescript.yml") {
        expect(text).toContain(
          "cache-dependency-path: ${{ inputs.working_directory }}/package-lock.json",
        );
      }
    }
    if (row.input === "artifact_name") {
      const uploads = uploadSteps(text);
      expect(uploads.length).toBeGreaterThan(0);
      for (const step of uploads) {
        expect(step).toContain("\n          name: ${{ inputs.artifact_name }}");
      }
    }
  });

  it.each(FILES)(
    "names every workflow_call input of %s in table I and no other",
    (file) => {
      expect(compareInputScope(file, workflow(file), TABLE_I)).toEqual({
        extra: [],
        removed: [],
      });
    },
  );

  it("reports an extra input and a removed row in an in-memory harness workflow", () => {
    // Arrange: harness-typescript.yml with its input renamed.
    const changed = workflow("harness-typescript.yml").replace(
      "      working_directory:\n",
      "      work_dir:\n",
    );

    // Act and Assert
    expect(
      compareInputScope("harness-typescript.yml", changed, TABLE_I),
    ).toEqual({
      extra: ["work_dir"],
      removed: ["working_directory"],
    });
  });

  it("descriptions name no repository-local path", () => {
    for (const file of FILES) {
      const block = findBlock(workflow(file), "    inputs:").join("\n");
      for (const token of ["scripts/", "packages/", "extensions/drm-harness"]) {
        expect(block).not.toContain(token);
      }
    }
  });
});
