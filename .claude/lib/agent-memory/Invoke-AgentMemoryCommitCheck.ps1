<#
.SYNOPSIS
    Agent memory commit check: list the memory paths to stage and scan them before staging (issue #1273).

.DESCRIPTION
    Run by a coordinator at each memory commit point, for the worktree it commits. It never
    stages: the coordinator issues git add -- <paths> itself after a passing check.

      - Ignored mode (git check-ignore -q .claude/agent-memory/ exits 0): exit 0 with the JSON
        object {"mode":"ignored","paths":[],"scan":{"pattern_source":"none","result":"skipped"}}.
      - Tracked mode: lists the changed and untracked paths below .claude/agent-memory/, reads the
        optional config/agent-memory.json and the pattern file it points at, and scans the listed
        files with the built-in baseline cleanup-wt-host-tokens-v1 and the pointed patterns.
        Clean: exit 0 with JSON mode, paths, and scan (pattern_source and result clean).
      - A finding: exit 3 with one AGENT_MEMORY_PRIVACY_FINDING: <relative path> <pattern id> line
        per finding on stderr; the matched text is never printed.
      - An invalid pointer or pattern file: exit 2 with AGENT_MEMORY_PRIVACY_CONFIG_INVALID: <detail>.
      - A git failure: exit 1 with AGENT_MEMORY_CHECK_FAILED: <detail>.
    Exit 2 and exit 3 are both stops.

.PARAMETER WorktreeRoot
    The root of the worktree whose memory is committed. Every printed path is repository-relative.

.PARAMETER InvokeGit
    Seam: called with the worktree root and the git arguments; returns ExitCode and Output.

.PARAMETER ReadFile
    Seam: called with an absolute path; returns the file text, or $null when no file exists.

.PARAMETER WriteLine
    Seam: called with the stream name (Output or Error) and one line.

.NOTES
    PowerShell 7+. Imports AgentMemoryCommit.psm1 from its own directory.
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string] $WorktreeRoot,
    [scriptblock] $InvokeGit = {
        param([string] $Root, [string[]] $Arguments)
        $output = & git -C $Root @Arguments 2>$null
        [pscustomobject]@{ ExitCode = $LASTEXITCODE; Output = (@($output) -join "`n") }
    },
    [scriptblock] $ReadFile = {
        param([string] $Path)
        if (Test-Path -LiteralPath $Path -PathType Leaf) { Get-Content -LiteralPath $Path -Raw } else { $null }
    },
    [scriptblock] $WriteLine = {
        param([string] $Stream, [string] $Line)
        if ($Stream -ceq 'Error') { [Console]::Error.WriteLine($Line) } else { [Console]::Out.WriteLine($Line) }
    }
)

Set-StrictMode -Version Latest
Import-Module (Join-Path $PSScriptRoot 'AgentMemoryCommit.psm1') -ErrorAction Stop

function Invoke-AgentMemoryCommitCheckCore {
    # Run the check and return ExitCode and the Output and Error lines; no process exits here.
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param([string] $Root, [scriptblock] $Git, [scriptblock] $Read)

    $result = [pscustomobject]@{ ExitCode = 0; Output = [System.Collections.Generic.List[string]]::new(); Error = [System.Collections.Generic.List[string]]::new() }
    $ignore = & $Git $Root ([string[]]@('check-ignore', '-q', '.claude/agent-memory/'))
    if ((Get-AgentMemoryMode -CheckIgnoreExitCode ([int]$ignore.ExitCode)) -ceq 'ignored') {
        $result.Output.Add((ConvertTo-Json -Compress -Depth 4 -InputObject ([ordered]@{ mode = 'ignored'; paths = @(); scan = [ordered]@{ pattern_source = 'none'; result = 'skipped' } })))
        return $result
    }
    $status = & $Git $Root ([string[]]@('status', '--porcelain=v1', '-z', '--untracked-files=all', '--', '.claude/agent-memory/'))
    if ([int]$status.ExitCode -ne 0) {
        $result.ExitCode = 1
        $result.Error.Add("AGENT_MEMORY_CHECK_FAILED: git status exited $($status.ExitCode).")
        return $result
    }
    $paths = [string[]]@(ConvertFrom-AgentMemoryStatusText -Text ([string]$status.Output))

    $patterns = [System.Collections.Generic.List[object]]::new()
    $patterns.AddRange([object[]]@(Get-AgentMemoryBaselinePattern))
    $source = 'baseline'
    $configText = & $Read (Join-Path $Root 'config/agent-memory.json')
    if ($null -ne $configText) {
        $config = ConvertFrom-AgentMemoryConfig -Text ([string]$configText)
        $patternText = if ($config.Valid) { & $Read (Join-Path $Root $config.Value) } else { $null }
        $parsed = if ($config.Valid -and $null -ne $patternText) { ConvertFrom-AgentMemoryPatternText -Text ([string]$patternText) } else { $null }
        $detail = if (-not $config.Valid) { $config.Detail } elseif ($null -eq $parsed) { "the pattern file $($config.Value) does not exist" } elseif (-not $parsed.Valid) { $parsed.Detail } else { '' }
        if ($detail) {
            $result.ExitCode = 2
            $result.Error.Add("AGENT_MEMORY_PRIVACY_CONFIG_INVALID: $detail.")
            return $result
        }
        $patterns.AddRange([object[]]@($parsed.Value))
        $source = "baseline+$($config.Value)"
    }

    $userName = ''
    if (@($patterns | Where-Object { $_.Kind -ceq 'git-user-name' }).Count -gt 0) {
        $name = & $Git $Root ([string[]]@('config', 'user.name'))
        if ([int]$name.ExitCode -eq 0) { $userName = [string]$name.Output }
    }
    foreach ($path in $paths) {
        $text = & $Read (Join-Path $Root $path)
        if ($null -eq $text) { continue }
        foreach ($finding in @(Find-AgentMemoryPrivacyFinding -RelativePath $path -Text ([string]$text) -Pattern $patterns.ToArray() -GitUserName $userName)) {
            $result.Error.Add("AGENT_MEMORY_PRIVACY_FINDING: $($finding.RelativePath) $($finding.PatternId)")
        }
    }
    if ($result.Error.Count -gt 0) {
        $result.ExitCode = 3
        return $result
    }
    $result.Output.Add((ConvertTo-Json -Compress -Depth 4 -InputObject ([ordered]@{ mode = 'tracked'; paths = [string[]]$paths; scan = [ordered]@{ pattern_source = $source; result = 'clean' } })))
    return $result
}

$check = Invoke-AgentMemoryCommitCheckCore -Root $WorktreeRoot -Git $InvokeGit -Read $ReadFile
foreach ($line in $check.Output) { & $WriteLine 'Output' $line }
foreach ($line in $check.Error) { & $WriteLine 'Error' $line }
exit $check.ExitCode
