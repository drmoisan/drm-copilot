<#
.SYNOPSIS
    Entry point of the agent memory commit check (issue #1273, decision D-7).

.DESCRIPTION
    Runs .claude/lib/agent-memory/Invoke-AgentMemoryCommitCheck.ps1 in process with injected git,
    file, and output seams. The git seam answers from an in-memory table and records every call;
    the file seam answers from an in-memory map keyed by the forward-slash relative path. No file
    is written and no process starts. The synthetic email address is built at run time.
#>

BeforeAll {
    # Resolve the repository root four levels up: agent-memory -> claude-lib -> scripts -> tests.
    $script:RepoRoot = (Resolve-Path "$PSScriptRoot/../../../..").Path
    $script:EntryPoint = Join-Path $script:RepoRoot '.claude/lib/agent-memory/Invoke-AgentMemoryCommitCheck.ps1'
    $script:Root = '/synthetic-worktrees/session/item'
    $script:Nul = [string][char]0
    $script:SyntheticEmail = 'user' + [char]64 + 'example.invalid'

    function Invoke-CheckUnderTest {
        # Run the entry point with in-memory seams; return the exit code, the lines, and the git calls.
        param(
            [int] $IgnoreExit = 1,
            [int] $StatusExit = 0,
            [string] $StatusOutput = '',
            [hashtable] $File = @{},
            [int] $UserNameExit = 0,
            [string] $UserName = ''
        )
        $calls = [System.Collections.Generic.List[string]]::new()
        $lines = [System.Collections.Generic.List[pscustomobject]]::new()
        $answer = @{
            'check-ignore' = [pscustomobject]@{ ExitCode = $IgnoreExit; Output = '' }
            'status'       = [pscustomobject]@{ ExitCode = $StatusExit; Output = $StatusOutput }
            'config'       = [pscustomobject]@{ ExitCode = $UserNameExit; Output = $UserName }
        }
        $files = $File
        $prefix = $script:Root
        $git = {
            param([string] $GitRoot, [string[]] $Arguments)
            $calls.Add("$GitRoot|" + ($Arguments -join ' '))
            return $answer[$Arguments[0]]
        }.GetNewClosure()
        $read = {
            param([string] $Path)
            $relative = ($Path -replace '\\', '/').Substring($prefix.Length).TrimStart('/')
            if ($files.ContainsKey($relative)) { return $files[$relative] }
            return $null
        }.GetNewClosure()
        $write = { param([string] $Stream, [string] $Line) $lines.Add([pscustomobject]@{ Stream = $Stream; Line = $Line }) }.GetNewClosure()
        & $script:EntryPoint -WorktreeRoot $script:Root -InvokeGit $git -ReadFile $read -WriteLine $write
        return [pscustomobject]@{ ExitCode = $LASTEXITCODE; Lines = $lines.ToArray(); Calls = [string[]]@($calls | ForEach-Object { $_.Substring($_.IndexOf('|') + 1) }); Roots = [string[]]@($calls | ForEach-Object { $_.Substring(0, $_.IndexOf('|')) } | Sort-Object -Unique) }
    }
}

Describe 'Invoke-AgentMemoryCommitCheck.ps1 modes (spec AC-11)' {
    It 'exits 0 with mode ignored and empty paths when check-ignore exits 0' {
        $run = Invoke-CheckUnderTest -IgnoreExit 0 -StatusOutput "?? .claude/agent-memory/a.md$script:Nul"

        $run.ExitCode | Should -Be 0
        $run.Lines.Count | Should -Be 1
        $run.Lines[0].Stream | Should -BeExactly 'Output'
        $json = $run.Lines[0].Line | ConvertFrom-Json
        $json.mode | Should -BeExactly 'ignored'
        @($json.paths).Count | Should -Be 0
        $json.scan.result | Should -BeExactly 'skipped'
        @($run.Calls | Where-Object { $_ -like 'status*' }).Count | Should -Be 0 -Because 'ignored mode reads no status'
    }

    It 'exits 0 in tracked mode with the changed and untracked memory paths and a baseline scan' {
        $status = "?? .claude/agent-memory/b/MEMORY.md$script:Nul M .claude/agent-memory/a/note.md$script:Nul"
        $run = Invoke-CheckUnderTest -StatusOutput $status -File @{ '.claude/agent-memory/b/MEMORY.md' = '- [Note](note.md)'; '.claude/agent-memory/a/note.md' = 'Use git -C <worktree>.' }

        $run.ExitCode | Should -Be 0
        $json = $run.Lines[0].Line | ConvertFrom-Json
        $json.mode | Should -BeExactly 'tracked'
        (@($json.paths) -join '|') | Should -BeExactly '.claude/agent-memory/a/note.md|.claude/agent-memory/b/MEMORY.md'
        $json.scan.pattern_source | Should -BeExactly 'baseline'
        $json.scan.result | Should -BeExactly 'clean'
        $run.Calls | Should -Contain 'status --porcelain=v1 -z --untracked-files=all -- .claude/agent-memory/'
        ($run.Roots -join '|') | Should -BeExactly $script:Root -Because 'every git call runs at the given worktree root'
    }

    It 'keeps paths a JSON array for one path and for no path' -ForEach @(
        @{ Status = "?? .claude/agent-memory/a.md$([char]0)"; Count = 1 }
        @{ Status = ''; Count = 0 }
    ) {
        $run = Invoke-CheckUnderTest -StatusOutput $Status -File @{ '.claude/agent-memory/a.md' = 'clean' }
        $run.ExitCode | Should -Be 0
        $run.Lines[0].Line | Should -BeLike '*"paths":`[*'
        @(($run.Lines[0].Line | ConvertFrom-Json).paths).Count | Should -Be $Count
    }

    It 'skips a listed path whose file no longer exists' {
        $run = Invoke-CheckUnderTest -StatusOutput " D .claude/agent-memory/gone.md$script:Nul"
        $run.ExitCode | Should -Be 0
        (($run.Lines[0].Line | ConvertFrom-Json).paths -join '|') | Should -BeExactly '.claude/agent-memory/gone.md'
    }

    It 'applies the pointed pattern file named by config/agent-memory.json' {
        $config = '{"schema_version":1,"privacy_patterns":"config/patterns.json"}'
        $patterns = '{"schema_version":1,"patterns":[{"id":"PX","kind":"regex","source":"forbidden-word"},{"id":"PN","kind":"git-user-name"}]}'
        $run = Invoke-CheckUnderTest -StatusOutput "?? .claude/agent-memory/a.md$script:Nul" -File @{ 'config/agent-memory.json' = $config; 'config/patterns.json' = $patterns; '.claude/agent-memory/a.md' = 'clean text' } -UserName 'Sample Person'

        $run.ExitCode | Should -Be 0
        ($run.Lines[0].Line | ConvertFrom-Json).scan.pattern_source | Should -BeExactly 'baseline+config/patterns.json'
        $run.Calls | Should -Contain 'config user.name'
    }

    It 'treats a failed user.name read as an empty name' {
        $config = '{"schema_version":1,"privacy_patterns":"config/patterns.json"}'
        $patterns = '{"schema_version":1,"patterns":[{"id":"PN","kind":"git-user-name"}]}'
        $run = Invoke-CheckUnderTest -StatusOutput "?? .claude/agent-memory/a.md$script:Nul" -File @{ 'config/agent-memory.json' = $config; 'config/patterns.json' = $patterns; '.claude/agent-memory/a.md' = 'Sample Person' } -UserNameExit 1 -UserName 'Sample Person'
        $run.ExitCode | Should -Be 0
    }

    It 'exits 1 with AGENT_MEMORY_CHECK_FAILED when git status fails' {
        $run = Invoke-CheckUnderTest -StatusExit 128
        $run.ExitCode | Should -Be 1
        $run.Lines[0].Stream | Should -BeExactly 'Error'
        $run.Lines[0].Line | Should -BeExactly 'AGENT_MEMORY_CHECK_FAILED: git status exited 128.'
    }
}

Describe 'Invoke-AgentMemoryCommitCheck.ps1 privacy findings (spec AC-13)' {
    It 'exits 3 with one finding line per finding and never prints the matched text or stages' {
        # Arrange
        $status = "?? .claude/agent-memory/a.md${script:Nul}?? .claude/agent-memory/b.md$script:Nul"
        $file = @{ '.claude/agent-memory/a.md' = "mail $script:SyntheticEmail"; '.claude/agent-memory/b.md' = 'see %USERPROFILE% and ' + $script:SyntheticEmail }

        # Act
        $run = Invoke-CheckUnderTest -StatusOutput $status -File $file

        # Assert
        $run.ExitCode | Should -Be 3
        (@($run.Lines | Where-Object { $_.Stream -ceq 'Error' } | ForEach-Object { $_.Line }) -join '|') | Should -BeExactly 'AGENT_MEMORY_PRIVACY_FINDING: .claude/agent-memory/a.md HT5|AGENT_MEMORY_PRIVACY_FINDING: .claude/agent-memory/b.md HT5|AGENT_MEMORY_PRIVACY_FINDING: .claude/agent-memory/b.md HT6'
        @($run.Lines | Where-Object { $_.Stream -ceq 'Output' }).Count | Should -Be 0
        @($run.Lines | Where-Object { $_.Line.Contains($script:SyntheticEmail) }).Count | Should -Be 0 -Because 'the matched text is never printed'
        @($run.Calls | Where-Object { $_ -match '^(add|stage|update-index|commit)\b' }).Count | Should -Be 0 -Because 'the check never stages'
    }
}

Describe 'Invoke-AgentMemoryCommitCheck.ps1 invalid configuration (spec AC-14)' {
    It 'exits 2 with AGENT_MEMORY_PRIVACY_CONFIG_INVALID for <Label>' -ForEach @(
        @{ Label = 'an invalid pointer'; File = @{ 'config/agent-memory.json' = '{"schema_version":1,"privacy_patterns":"../p.json"}' }; Detail = 'privacy_patterns has a .. segment' }
        @{ Label = 'a missing pattern file'; File = @{ 'config/agent-memory.json' = '{"schema_version":1,"privacy_patterns":"config/p.json"}' }; Detail = 'the pattern file config/p.json does not exist' }
        @{ Label = 'an invalid pattern file'; File = @{ 'config/agent-memory.json' = '{"schema_version":1,"privacy_patterns":"config/p.json"}'; 'config/p.json' = '{"schema_version":3,"patterns":[]}' }; Detail = 'the pattern file schema_version is not the integer 1' }
    ) {
        $run = Invoke-CheckUnderTest -StatusOutput "?? .claude/agent-memory/a.md$script:Nul" -File $File
        $run.ExitCode | Should -Be 2
        $run.Lines.Count | Should -Be 1
        $run.Lines[0].Stream | Should -BeExactly 'Error'
        $run.Lines[0].Line | Should -BeExactly "AGENT_MEMORY_PRIVACY_CONFIG_INVALID: $Detail."
    }
}

Describe 'Invoke-AgentMemoryCommitCheck.ps1 default seams' {
    It 'writes to the console streams through the default output seam' {
        # Arrange: only the git and file seams are injected; the default output seam writes to the console.
        $git = { param([string] $GitRoot, [string[]] $Arguments) [pscustomobject]@{ ExitCode = [int]($Arguments.Count -eq 0); Output = $GitRoot.Substring(0, 0) } }
        $read = { param([string] $Path) if ($Path.Length -lt 0) { $Path } }
        $writer = [System.IO.StringWriter]::new()
        $previous = [Console]::Out
        [Console]::SetOut($writer)
        try {
            # Act
            & $script:EntryPoint -WorktreeRoot $script:Root -InvokeGit $git -ReadFile $read
        } finally {
            [Console]::SetOut($previous)
        }

        # Assert
        $LASTEXITCODE | Should -Be 0
        $writer.ToString() | Should -BeLike '*"mode":"ignored"*'
    }
}
