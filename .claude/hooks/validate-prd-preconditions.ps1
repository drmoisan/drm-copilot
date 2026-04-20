<#
.SYNOPSIS
    Pre-tool-use hook that blocks Write operations to spec.md or user-story.md
    when the target active feature folder has no issue.md.

.DESCRIPTION
    This script is invoked by the Claude Code PreToolUse hook before any Write
    tool call. If the destination path targets spec.md or user-story.md inside
    docs/features/active/<feature>/, the hook verifies that
    docs/features/active/<feature>/issue.md exists. If issue.md is absent, the
    script exits with code 1 and emits a PRECONDITION-FAILED message to block
    the write. This prevents the prd-feature worker from inventing feature
    documents when the promotion workflow has not been completed.

    The PRECONDITION-FAILED token in the error output is recognised by the
    SubagentStop hook pattern, which allows the subagent to stop cleanly after
    receiving the blocked-write error.

.NOTES
    Compatible with PowerShell 7+.
    This script must not modify any state; it is a read-only validation gate.
#>
[CmdletBinding()]
param(
    [Parameter(Position = 0, Mandatory = $false)]
    [string]$ToolInputArg
)

# Resolve the file path from CLAUDE_TOOL_INPUT JSON.
$filePath = ''

if ($env:CLAUDE_TOOL_INPUT) {
    try {
        $parsed = $env:CLAUDE_TOOL_INPUT | ConvertFrom-Json
        if ($parsed.file_path) {
            $filePath = $parsed.file_path
        }
    }
    catch {
        # If JSON parsing fails, nothing to validate.
        exit 0
    }
}

# Fall back to positional argument when the environment variable is absent or empty.
if (-not $filePath -and $ToolInputArg) {
    $filePath = $ToolInputArg
}

# Nothing to validate when no file path is present.
if (-not $filePath) {
    exit 0
}

# Normalize to forward slashes for consistent pattern matching.
$normalizedPath = $filePath -replace '\\', '/'

# Only enforce for spec.md and user-story.md under docs/features/active/.
$targetPattern = 'docs/features/active/([^/]+)/(spec|user-story)\.md$'
$match = [regex]::Match($normalizedPath, $targetPattern)
if (-not $match.Success) {
    exit 0
}

$featureFolder = $match.Groups[1].Value

# Resolve the repo root from the script's location (.claude/hooks -> .claude -> repo root).
$repoRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)

# Check for issue.md in the active feature folder.
$issuePath = Join-Path $repoRoot 'docs' 'features' 'active' $featureFolder 'issue.md'

if (-not (Test-Path -LiteralPath $issuePath)) {
    Write-Error "PRECONDITION-FAILED: docs/features/active/$featureFolder/issue.md not found. The feature must be promoted from potential to active and assigned a GitHub issue before spec.md or user-story.md can be produced. Complete the feature promotion workflow and add an issue.md before invoking /fill-feature-docs."
    exit 1
}

# Precondition satisfied.
exit 0
