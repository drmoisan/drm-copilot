# Task check P1-T4

Timestamp: 2026-12-03T20-28
Command: git diff origin/main -- .dev/active/0724-marketplace-trusted-publishing/spec.md (removed lines only); git grep -l 0724-marketplace-trusted-publishing -- tests
EXIT_CODE: 0
Output Summary:
- Changed file: spec.md. Appended AC-8, AC-9, AC-10 (all unchecked) after AC-7 and added section Revision 0.3; header Version 0.3 and Last Updated 2026-12-03T20-27.
- Removed lines in the diff against the merge base: only the header lines Last Updated and Version; no AC line is removed, so AC-1 to AC-7 are byte-identical.
- Search of the test tree for the feature folder name: no matches. Selection: no test reads spec.md.
- AC-10 is CI-dependent and stays unchecked until S9.
