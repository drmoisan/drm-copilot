# R1 Real-Git Check: ls-remote Peeled Patterns (Issue 723)

Timestamp: 2026-12-05T06-44
Finding: R1 (code review F2), light fix task P0-T1
Command: sh SCRATCH/issue-723-r1-probe.sh (runs SCRATCH/issue-723-r1-probe.ps1 with pwsh from the item worktree: dot-sources scripts/dev-tools/Invoke-ReleaseTagPush.ps1 with -ConfirmToken 'no', reads the ls-remote argument-list expression from the script text, evaluates it with the tags mcp-server-v2.0.3 and v2.0.3, runs it through Invoke-GitExe, parses the output with ConvertFrom-LsRemoteTagOutput, and compares each parsed commit with git rev-parse <tag>^{commit})
EXIT_CODE: 0
Mode: read-only. git ls-remote and git rev-parse only; no tag was created or pushed, and the tag-push script entry block was not run.

Output Summary:
- Argument list: git ls-remote --tags origin refs/tags/mcp-server-v2.0.3 refs/tags/mcp-server-v2.0.3^{} refs/tags/v2.0.3 refs/tags/v2.0.3^{}
- ls-remote exit 0, four lines: direct a806f8ea4480c627164b728c6ba70c1dc7e5f9ca (mcp-server-v2.0.3), peeled a70c40cf4fa4f6e8a836742f0a539d3e2369572f (mcp-server-v2.0.3^{}), direct 314d85937407230cb7543f90fdb5e730a87bc884 (v2.0.3), peeled fe64e5d91cbd607ea7a3610a8a7486f61946447a (v2.0.3^{})
- mcp-server-v2.0.3: parsed a70c40cf4fa4f6e8a836742f0a539d3e2369572f, rev-parse ^{commit} a70c40cf4fa4f6e8a836742f0a539d3e2369572f, match True
- v2.0.3: parsed fe64e5d91cbd607ea7a3610a8a7486f61946447a, rev-parse ^{commit} fe64e5d91cbd607ea7a3610a8a7486f61946447a, match True
- Result: PASS. With the peeled patterns, the parsed commit of each annotated release tag is the tagged commit, not the tag object, so the resume-path comparison with HEAD reads the correct value.
