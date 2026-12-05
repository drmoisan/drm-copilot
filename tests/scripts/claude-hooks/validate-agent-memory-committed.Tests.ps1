#Requires -Version 7.0
<#
.SYNOPSIS
    Pester tests for .claude/hooks/validate-agent-memory-committed.ps1 (issue #1273, spec AC-16 to AC-18).

.DESCRIPTION
    The hook is dot-sourced, so only its functions load. The envelope is an in-memory string, the
    delegation prompt comes from an in-memory ReadTranscriptHead seam, the registered worktrees
    from an in-memory WorktreeListInvoker seam, and git status from an injected StatusReader seam
    that records the root it receives. The git wrapper runs with a test-local invoker stand-in.
    No file is written and no process starts. Fixture roots are /-rooted forward-slash paths.
#>

BeforeAll {
    $script:RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot '../../..')).Path
    . (Join-Path $script:RepoRoot '.claude/hooks/validate-agent-memory-committed.ps1')
    . (Join-Path $PSScriptRoot 'EpicStateIsolation.Baseline.Helpers.ps1')
    Register-EpicStateBaselineMock -Seam 'Get-WorktreeItemCheckpointText', 'Get-WorktreeItemLiveRoot' -Surface 'Claude'

    $script:SessionRoot = '/synthetic-worktrees/main'
    $script:ItemRoot = '/synthetic-worktrees/main/.claude/worktrees/bug-1273'
    $script:Nul = [string][char]0
    $porcelainText = @(
        'worktree /synthetic-worktrees/main', 'branch refs/heads/main', '',
        'worktree /synthetic-worktrees/main/.claude/worktrees/bug-1273', 'branch refs/heads/bug/sample-1273', ''
    ) -join "`n"
    $script:ListInvoker = { param($SessionRoot) $null = $SessionRoot; $porcelainText }.GetNewClosure()

    function Get-TranscriptReader {
        # Returns a ReadTranscriptHead seam that serves one user entry with the given prompt text.
        param([string] $Prompt)
        $lines = [string[]]@((@{ type = 'user'; message = @{ role = 'user'; content = $Prompt } } | ConvertTo-Json -Compress -Depth 5))
        return { param([string] $Path) $null = $Path; $lines }.GetNewClosure()
    }

    function Invoke-MemoryStopCase {
        # Runs the validation with a status seam that records its root and answers from the arguments.
        param(
            [AllowNull()] $Status = [pscustomobject]@{ ExitCode = 0; Output = '' },
            [bool] $StopHookActive = $false,
            [string] $Prompt = "Canonical issue number for this item is 1273.`nbranch: bug/sample-1273",
            [AllowNull()] [string] $Cwd = $null,
            [switch] $StatusThrows
        )
        $roots = [System.Collections.Generic.List[string]]::new()
        $answer = $Status
        $throws = [bool]$StatusThrows
        $reader = {
            param([string] $Root)
            $roots.Add($Root)
            if ($throws) { throw "status seam failed`nsecond line" }
            return $answer
        }.GetNewClosure()
        $raw = [ordered]@{
            session_id = 'am-1273'; hook_event_name = 'SubagentStop'; agent_type = 'orchestrator'; stop_hook_active = $StopHookActive
            agent_transcript_path = 'transcripts/subagents/agent-1273.jsonl'; last_assistant_message = 'done'
        }
        if ($Cwd) { $raw['cwd'] = $Cwd }
        $result = Invoke-AgentMemoryCommittedValidation -InputText ($raw | ConvertTo-Json -Compress) -SessionRoot $script:SessionRoot -ReadTranscriptHead (Get-TranscriptReader -Prompt $Prompt) -WorktreeListInvoker $script:ListInvoker -StatusReader $reader
        return [pscustomobject]@{ Result = $result; Roots = $roots.ToArray() }
    }
}

Describe 'epic-state baseline isolation (issue #1273)' {
    It 'baseline mock interception probe' { Invoke-EpicStateInterceptionProbe -Surface 'Claude' -Seam 'Get-WorktreeItemCheckpointText', 'Get-WorktreeItemLiveRoot' }
}

Describe 'validate-agent-memory-committed registration (spec AC-16)' {
    It 'is registered as the last SubagentStop entry with the coordinator matcher in <Settings>' -ForEach @(
        @{ Settings = '.claude/settings.json' }
        @{ Settings = 'extensions/drm-copilot/resources/claude-customizations/.claude/settings.json' }
    ) {
        # Arrange: read the settings file read-only.
        $settings = Get-Content -LiteralPath (Join-Path $script:RepoRoot $Settings) -Raw | ConvertFrom-Json
        $stopEntries = @($settings.hooks.SubagentStop)

        # Act
        $positions = @(0..($stopEntries.Count - 1) | Where-Object { @($stopEntries[$_].hooks | Where-Object { $_.command -ceq 'pwsh -NoProfile -File .claude/hooks/validate-agent-memory-committed.ps1' }).Count -gt 0 })

        # Assert
        $positions.Count | Should -Be 1
        $positions[0] | Should -Be ($stopEntries.Count - 1) -Because 'the entry is appended after the existing entries'
        $stopEntries[$positions[0]].matcher | Should -BeExactly 'orchestrator|epic-orchestrator|parallel-orchestrator|epic-planner|parallel-planner'
    }
}

Describe 'validate-agent-memory-committed blocking (spec AC-17)' {
    It 'blocks in the resolved item worktree with the count and the listed paths' {
        # Arrange
        $status = [pscustomobject]@{ ExitCode = 0; Output = "?? .claude/agent-memory/a/MEMORY.md$script:Nul M .claude/agent-memory/a/note.md$script:Nul" }

        # Act
        $run = Invoke-MemoryStopCase -Status $status

        # Assert
        ($run.Roots -join '|') | Should -BeExactly $script:ItemRoot
        $run.Result.Ok | Should -BeFalse
        $run.Result.Message | Should -BeLike 'AGENT_MEMORY_UNCOMMITTED: 2 file(s): .claude/agent-memory/a/MEMORY.md, .claude/agent-memory/a/note.md. *'
        $run.Result.Warning | Should -BeNullOrEmpty
    }

    It 'lists only the first five paths and counts every path' {
        $output = -join (1..7 | ForEach-Object { "?? .claude/agent-memory/n$_.md$script:Nul" })
        $run = Invoke-MemoryStopCase -Status ([pscustomobject]@{ ExitCode = 0; Output = $output })
        $run.Result.Message | Should -BeLike 'AGENT_MEMORY_UNCOMMITTED: 7 file(s): .claude/agent-memory/n1.md, .claude/agent-memory/n2.md, .claude/agent-memory/n3.md, .claude/agent-memory/n4.md, .claude/agent-memory/n5.md. *'
    }

    It 'counts the new path of a rename and skips its source path' {
        $run = Invoke-MemoryStopCase -Status ([pscustomobject]@{ ExitCode = 0; Output = "R  .claude/agent-memory/new.md$script:Nul.claude/agent-memory/old.md$script:Nul" })
        $run.Result.Message | Should -BeLike 'AGENT_MEMORY_UNCOMMITTED: 1 file(s): .claude/agent-memory/new.md. *'
    }

    It 'falls back to the payload cwd when the target is not derivable' {
        # Arrange
        Mock Resolve-SubagentStopTargetWorktree { [pscustomobject]@{ WorktreeRoot = $null; Source = 'DelegationPrompt'; ReasonCode = 'TARGET_WORKTREE_NOT_DERIVABLE' } }

        # Act
        $run = Invoke-MemoryStopCase -Status ([pscustomobject]@{ ExitCode = 0; Output = "?? .claude/agent-memory/a.md$script:Nul" }) -Cwd '/synthetic-worktrees/other'

        # Assert
        ($run.Roots -join '|') | Should -BeExactly '/synthetic-worktrees/other'
        $run.Result.Ok | Should -BeFalse
    }

    It 'falls back to the session root when the target is not derivable and no cwd is present' {
        Mock Resolve-SubagentStopTargetWorktree { [pscustomobject]@{ WorktreeRoot = $null; Source = 'DelegationPrompt'; ReasonCode = 'TARGET_WORKTREE_NOT_DERIVABLE' } }
        $run = Invoke-MemoryStopCase
        ($run.Roots -join '|') | Should -BeExactly $script:SessionRoot
    }

    It 'ignores non-memory, bare-root, and short status records' {
        $run = Invoke-MemoryStopCase -Status ([pscustomobject]@{ ExitCode = 0; Output = " M src/app.ps1${script:Nul}?? ${script:Nul}?? .claude/agent-memory/$script:Nul" })
        $run.Result.Ok | Should -BeTrue
        $run.Result.Message | Should -BeNullOrEmpty
        $run.Result.Warning | Should -BeNullOrEmpty
    }
}

Describe 'validate-agent-memory-committed allowed stops (spec AC-18)' {
    It 'emits nothing for empty status output, including a worktree that ignores the memory root' {
        $run = Invoke-MemoryStopCase
        $run.Result.Ok | Should -BeTrue
        $run.Result.Message | Should -BeNullOrEmpty
        $run.Result.Warning | Should -BeNullOrEmpty
    }

    It 'reports AGENT_MEMORY_CHECK_UNAVAILABLE and allows when <Label>' -ForEach @(
        @{ Label = 'git status exits non-zero'; Status = [pscustomobject]@{ ExitCode = 128; Output = '' }; Throws = $false; Expected = 'AGENT_MEMORY_CHECK_UNAVAILABLE: git status of .claude/agent-memory/ failed (exit 128); the stop is allowed.' }
        @{ Label = 'the status seam returns nothing'; Status = $null; Throws = $false; Expected = 'AGENT_MEMORY_CHECK_UNAVAILABLE: git status of .claude/agent-memory/ failed (no result); the stop is allowed.' }
        @{ Label = 'the status seam throws'; Status = $null; Throws = $true; Expected = 'AGENT_MEMORY_CHECK_UNAVAILABLE: git status could not run: status seam failed' }
    ) {
        $run = Invoke-MemoryStopCase -Status $Status -StatusThrows:$Throws
        $run.Result.Ok | Should -BeTrue
        $run.Result.Message | Should -BeNullOrEmpty
        $run.Result.Warning | Should -BeExactly $Expected
    }

    It 'reports the finding and allows when stop_hook_active is true' {
        $run = Invoke-MemoryStopCase -Status ([pscustomobject]@{ ExitCode = 0; Output = "?? .claude/agent-memory/a.md$script:Nul" }) -StopHookActive $true
        $run.Result.Ok | Should -BeTrue
        $run.Result.Message | Should -BeNullOrEmpty
        $run.Result.Warning | Should -BeLike 'AGENT_MEMORY_UNCOMMITTED: 1 file(s): .claude/agent-memory/a.md. *'
    }

    It 'returns the dependency decision first, before any envelope or status read' {
        # Arrange
        Mock Get-HookDependencyFailureDecision { [pscustomobject]@{ ExitCode = 2; Reason = 'validate-agent-memory-committed: dependency failed' } }
        $statusReads = [System.Collections.Generic.List[string]]::new()
        $reader = { param([string] $Root) $statusReads.Add($Root) }.GetNewClosure()

        # Act
        $result = Invoke-AgentMemoryCommittedValidation -InputText '{}' -SessionRoot $script:SessionRoot -StatusReader $reader

        # Assert
        $result.ExitCode | Should -Be 2
        $result.Reason | Should -BeExactly 'validate-agent-memory-committed: dependency failed'
        $statusReads.Count | Should -Be 0
        Should -Invoke Get-HookDependencyFailureDecision -Times 1 -Exactly -ParameterFilter { $HookEvent -eq 'SubagentStop' -and $ReasonPrefix -ceq 'validate-agent-memory-committed:' }
    }

    It 'reports and allows without a status read when the envelope cannot be read' {
        $statusReads = [System.Collections.Generic.List[string]]::new()
        $reader = { param([string] $Root) $statusReads.Add($Root) }.GetNewClosure()
        $result = Invoke-AgentMemoryCommittedValidation -InputText 'not json' -SessionRoot $script:SessionRoot -StatusReader $reader
        $result.Ok | Should -BeTrue
        $result.Warning | Should -BeLike 'AGENT_MEMORY_CHECK_UNAVAILABLE: the SubagentStop envelope could not be read (*).'
        $statusReads.Count | Should -Be 0
    }
}

Describe 'validate-agent-memory-committed status seams' {
    It 'reads the status of the memory root through the git wrapper' {
        # Arrange
        Mock Invoke-AgentMemoryStopGitExe { [pscustomobject]@{ ExitCode = 0; Output = 'listing' } }

        # Act
        $status = Get-AgentMemoryStopStatus -WorktreeRoot $script:ItemRoot

        # Assert
        $status.Output | Should -BeExactly 'listing'
        Should -Invoke Invoke-AgentMemoryStopGitExe -Times 1 -Exactly -ParameterFilter { ($GitArgs -join ' ') -ceq "-C $script:ItemRoot status --porcelain=v1 -z --untracked-files=all -- .claude/agent-memory/" }
    }

    It 'returns the exit code and the joined output of the git invoker' {
        # Arrange: a test-local invoker stand-in sets the exit code and emits two output records.
        $invoker = { param([string[]] $Arguments) $global:LASTEXITCODE = $Arguments.Count; 'first'; 'second' }

        # Act
        $result = Invoke-AgentMemoryStopGitExe -GitArgs ([string[]]@('status', '-z')) -GitInvoker $invoker

        # Assert
        $result.ExitCode | Should -Be 2
        $result.Output | Should -BeExactly 'firstsecond'
    }

    It 'uses Get-AgentMemoryStopStatus as the StatusReader default' {
        Mock Get-AgentMemoryStopStatus { [pscustomobject]@{ ExitCode = 0; Output = '' } }
        $raw = [ordered]@{ session_id = 'am-1273'; hook_event_name = 'SubagentStop'; agent_type = 'orchestrator'; stop_hook_active = $false; last_assistant_message = 'done' } | ConvertTo-Json -Compress
        $result = Invoke-AgentMemoryCommittedValidation -InputText $raw -SessionRoot $script:SessionRoot -WorktreeListInvoker $script:ListInvoker
        $result.Ok | Should -BeTrue
        Should -Invoke Get-AgentMemoryStopStatus -Times 1 -Exactly
    }
}
