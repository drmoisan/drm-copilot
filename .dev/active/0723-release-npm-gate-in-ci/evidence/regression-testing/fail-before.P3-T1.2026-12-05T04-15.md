# Fail-before: P3-T1

Timestamp: 2026-12-05T04-15
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/dev-tools/Invoke-ReleaseTagPush.Resume.Tests.ps1
EXIT_CODE: 1
ExpectedExitCode: 1

Tree state: tests/scripts/dev-tools/Invoke-ReleaseTagPush.Resume.Tests.ps1 created; scripts/dev-tools/Invoke-ReleaseTagPush.ps1 unchanged.

Output Summary: 13 tests, 0 passed, 13 failed (read from the shard JUnit under artifacts/pester/parallel/shard-1/, because merged reports are written only after a green run). Eight launcher attempts before the run exited 75 (queue timeout; the machine test-suite lock was held by other worktrees) and were re-run.

Expected failures (named by the acceptance) and the observed reason:
- maps an annotated tag to the commit of its peeled line: CommandNotFoundException, `ConvertFrom-LsRemoteTagOutput` does not exist
- maps a lightweight tag to the commit of its direct line: CommandNotFoundException, same function
- returns an empty map for empty ls-remote output: CommandNotFoundException, same function
- pushes only the extension tag and skips the registry pre-check: expected 0, got 1 (no remote-state decision; the old flow runs the pre-check and the publish verification)
- aborts with RELEASE_ALREADY_TAGGED when the extension tag is already on origin: expected 1, got 0 (no remote-state decision)
- aborts with MCP_TAG_COMMIT_MISMATCH naming both commits when the mcp-server tag is at another commit: expected 1, got 0 (no remote-state decision)
- returns 1 with RUN_NOT_FOUND when the resumed extension run is not found: expected 1, got 0 (no run confirmation after the pushes)
- pushes both tags and returns 1 with RUN_NOT_FOUND when only the mcp-server run is missing: the old flow stops after the mcp-server push when its verification does not resolve, so only one push occurred and no RUN_NOT_FOUND line was written

Further cases that also fail against the unchanged script (none passes):
- returns 1 without creating or pushing a tag when ls-remote fails: expected 0 tag creations, got 1 (the unchanged script never runs ls-remote and creates the tags)
- returns 1 without creating or pushing a tag when rev-parse HEAD fails: same reason
- reuses a local extension tag at HEAD without creating it: expected 0 tag creations, got 1 (no local-tag reuse)
- aborts without pushing when the local extension tag points at another commit: expected 0 pushes, got 1 (no local-tag check)
- prints the run URL of the pushed extension tag: expected 0, got 1 (no resume path and no URL output)
