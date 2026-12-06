# Deviation: Evidence Filename Stamp (non-blocking)

Timestamp: 2026-12-06T05-24
Command: date -u +%Y-%m-%dT%H-%M
EXIT_CODE: 0
Output Summary: The file `evidence/regression-testing/check-scripts-fail-before.2026-12-06T05-28.md` carries a filename stamp (05-28) that was composed instead of read from the clock; the clock read 05-24 at the time of the next reading. The file content is accurate (four scripts exited 1 against the absent runbook before authoring). Evidence is append-only, so the file is not renamed or rewritten. Every later artifact takes its stamp from a clock read immediately before the write.
