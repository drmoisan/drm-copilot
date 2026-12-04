# Task Check P2-T1

Timestamp: 2026-12-04T03-34
Command: ConvertFrom-Json of both files; grep -cE of the PD1 to PD4 sources over config/push-down-privacy-patterns.json; grep -rlE for both file names over the five payload roots; npm exec prettier --check on both files
EXIT_CODE: 0
Output Summary:
- Created: config/push-down-privacy-patterns.json (schema_version 1; PD1 to PD4 kind regex with id, kind, source, flags, description; PD5 kind git-user-name with no source; one allow entry PD4 noreply with a reason); tests/fixtures/push-down-privacy/vectors.json (21 vectors with name, text, gitUserName, expected_ids; synthetic values only)
- Both files parse; prettier --check: "All matched files use Prettier code style!"
- Self-match: PD1 to PD4 matches in the pattern file: 0
- Positive vectors present: pd1-lower-case-users (PD1), pd2-positive (PD2), pd3-positive (PD3); also each PD1 separator form, lower-case /users/ URL path, <user> and <runner> placeholders, regex source text, noreply local part and domain, PD4, PD5 positive and case-insensitive, empty and whitespace user names
- Payload roots naming either file: 0
- Selection: empty at this task (rule: tests that read the two files are created in P2-T2 and P2-T4 and run in their task checks)
