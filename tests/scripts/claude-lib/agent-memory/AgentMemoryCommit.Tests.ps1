<#
.SYNOPSIS
    Pure rules of the agent memory commit check module (issue #1273, decision D-7).

.DESCRIPTION
    Covers .claude/lib/agent-memory/AgentMemoryCommit.psm1: status parsing, the ignore mode, the
    config/agent-memory.json pointer rules, the pattern file rules, the built-in host-token
    baseline, and the scan. Every input is an in-memory string. Host-token-shaped values are built
    at run time so this file carries none. The only file reads are read-only parity reads of
    config/push-down-privacy-patterns.json and of the cleanup preserve library.
#>

BeforeDiscovery {
    $script:InvalidConfigCase = @(
        @{ Label = 'malformed JSON'; Text = '{'; Detail = 'not a JSON object' }
        @{ Label = 'a JSON array'; Text = '[]'; Detail = 'not a JSON object' }
        @{ Label = 'an extra key'; Text = '{"schema_version":1,"privacy_patterns":"config/p.json","extra":true}'; Detail = "unknown key 'extra'" }
        @{ Label = 'a missing pointer'; Text = '{"schema_version":1}'; Detail = "missing the key 'privacy_patterns'" }
        @{ Label = 'another schema version'; Text = '{"schema_version":2,"privacy_patterns":"config/p.json"}'; Detail = 'schema_version is not the integer 1' }
        @{ Label = 'a fractional schema version'; Text = '{"schema_version":1.5,"privacy_patterns":"config/p.json"}'; Detail = 'schema_version is not the integer 1' }
        @{ Label = 'an empty pointer'; Text = '{"schema_version":1,"privacy_patterns":" "}'; Detail = 'not a non-empty string' }
        @{ Label = 'a numeric pointer'; Text = '{"schema_version":1,"privacy_patterns":3}'; Detail = 'not a non-empty string' }
        @{ Label = 'a leading slash'; Text = '{"schema_version":1,"privacy_patterns":"/config/p.json"}'; Detail = 'starts with /' }
        @{ Label = 'a .. segment'; Text = '{"schema_version":1,"privacy_patterns":"config/../p.json"}'; Detail = 'has a .. segment' }
        @{ Label = 'a backslash'; Text = '{"schema_version":1,"privacy_patterns":"config\\p.json"}'; Detail = 'contains a backslash' }
        @{ Label = 'a drive colon'; Text = '{"schema_version":1,"privacy_patterns":"c:p.json"}'; Detail = 'contains a drive colon' }
    )
    $script:InvalidPatternCase = @(
        @{ Label = 'malformed JSON'; Text = 'x'; Detail = 'not a JSON object' }
        @{ Label = 'an unknown top-level key'; Text = '{"schema_version":1,"patterns":[],"extra":1}'; Detail = "unknown key 'extra'" }
        @{ Label = 'another schema version'; Text = '{"schema_version":2,"patterns":[]}'; Detail = 'schema_version is not the integer 1' }
        @{ Label = 'a missing schema version'; Text = '{"patterns":[]}'; Detail = 'schema_version is not the integer 1' }
        @{ Label = 'a non-array patterns value'; Text = '{"schema_version":1,"patterns":{}}'; Detail = 'patterns value is not an array' }
        @{ Label = 'a non-object pattern'; Text = '{"schema_version":1,"patterns":[1]}'; Detail = 'patterns entry 0 is not an object' }
        @{ Label = 'an unknown pattern key'; Text = '{"schema_version":1,"patterns":[{"id":"A","kind":"regex","source":"a","extra":1}]}'; Detail = "unknown key 'extra'" }
        @{ Label = 'a pattern without an id'; Text = '{"schema_version":1,"patterns":[{"kind":"regex","source":"a"}]}'; Detail = 'has no id' }
        @{ Label = 'an unknown kind'; Text = '{"schema_version":1,"patterns":[{"id":"A","kind":"glob","source":"a"}]}'; Detail = "pattern 'A' has an unknown kind" }
        @{ Label = 'a regex without a source'; Text = '{"schema_version":1,"patterns":[{"id":"A","kind":"regex"}]}'; Detail = "pattern 'A' has no source" }
        @{ Label = 'unsupported flags'; Text = '{"schema_version":1,"patterns":[{"id":"A","kind":"regex","source":"a","flags":"g"}]}'; Detail = 'unsupported flags' }
        @{ Label = 'an invalid regex source'; Text = '{"schema_version":1,"patterns":[{"id":"A","kind":"regex","source":"("}]}'; Detail = 'invalid source' }
        @{ Label = 'a duplicate id'; Text = '{"schema_version":1,"patterns":[{"id":"A","kind":"git-user-name"},{"id":"A","kind":"git-user-name"}]}'; Detail = 'listed twice' }
        @{ Label = 'a non-array allow value'; Text = '{"schema_version":1,"patterns":[],"allow":{}}'; Detail = 'allow is not an array' }
        @{ Label = 'a non-object allow entry'; Text = '{"schema_version":1,"patterns":[],"allow":["x"]}'; Detail = 'allow entry 0 is not an object' }
        @{ Label = 'an unknown allow key'; Text = '{"schema_version":1,"patterns":[],"allow":[{"pattern_id":"A","rule":"noreply","extra":1}]}'; Detail = "unknown key 'extra'" }
        @{ Label = 'an unknown allow rule'; Text = '{"schema_version":1,"patterns":[{"id":"A","kind":"git-user-name"}],"allow":[{"pattern_id":"A","rule":"always"}]}'; Detail = 'unknown rule' }
        @{ Label = 'an allow entry naming no pattern'; Text = '{"schema_version":1,"patterns":[],"allow":[{"pattern_id":"B","rule":"noreply"}]}'; Detail = 'names no known pattern' }
    )
}

BeforeAll {
    # Resolve the repository root four levels up: agent-memory -> claude-lib -> scripts -> tests.
    $script:RepoRoot = (Resolve-Path "$PSScriptRoot/../../../..").Path
    Import-Module (Join-Path -Path $script:RepoRoot -ChildPath '.claude/lib/agent-memory/AgentMemoryCommit.psm1') -Force -ErrorAction Stop
    $script:Nul = [string][char]0
    $script:Note = '.claude/agent-memory/example-agent/MEMORY.md'
    # A synthetic email address, assembled so this file holds no address literal.
    $script:SyntheticEmail = 'user' + [char]64 + 'example.invalid'
    $script:NoreplyEmail = 'bot' + [char]64 + 'users.noreply.example.invalid'
}

Describe 'Test-AgentMemoryPath' {
    It 'returns <Expected> for <Label>' -ForEach @(
        @{ Label = 'a memory note'; Path = '.claude/agent-memory/a/MEMORY.md'; Expected = $true }
        @{ Label = 'the bare root'; Path = '.claude/agent-memory/'; Expected = $false }
        @{ Label = 'a sibling root'; Path = '.claude/agent-memoryx/a.md'; Expected = $false }
        @{ Label = 'a case variant'; Path = '.Claude/agent-memory/a.md'; Expected = $false }
        @{ Label = 'an empty path'; Path = ''; Expected = $false }
    ) {
        Test-AgentMemoryPath -Path $Path | Should -Be $Expected
    }
}

Describe 'ConvertFrom-AgentMemoryStatusText' {
    It 'returns the memory paths once each in ordinal order' {
        $text = "?? .claude/agent-memory/b.md$script:Nul M .claude/agent-memory/a.md$script:Nul M src/app.ps1${script:Nul}?? .claude/agent-memory/a.md$script:Nul"
        $paths = ConvertFrom-AgentMemoryStatusText -Text $text
        ($paths -join '|') | Should -BeExactly '.claude/agent-memory/a.md|.claude/agent-memory/b.md'
    }

    It 'skips the source path that follows a <Kind> record' -ForEach @(
        @{ Kind = 'rename'; Code = 'R ' }
        @{ Kind = 'copy'; Code = 'C ' }
    ) {
        $text = "$Code .claude/agent-memory/new.md$script:Nul.claude/agent-memory/old.md$script:Nul"
        $paths = ConvertFrom-AgentMemoryStatusText -Text $text
        ($paths -join '|') | Should -BeExactly '.claude/agent-memory/new.md'
    }

    It 'returns an empty array for <Label>' -ForEach @(
        @{ Label = 'empty output'; Text = '' }
        @{ Label = 'no output'; Text = $null }
        @{ Label = 'only non-memory paths'; Text = " M src/a.ps1$([char]0)" }
        @{ Label = 'a short record'; Text = "?? $([char]0)" }
    ) {
        $paths = @(ConvertFrom-AgentMemoryStatusText -Text $Text)
        $paths.Count | Should -Be 0
    }
}

Describe 'ConvertFrom-AgentMemoryStatusRecord' {
    It 'returns Deleted <Deleted> for a <Code> record' -ForEach @(
        @{ Code = ' D'; Deleted = $true }
        @{ Code = 'D '; Deleted = $true }
        @{ Code = 'DD'; Deleted = $true }
        @{ Code = 'AD'; Deleted = $true }
        @{ Code = '??'; Deleted = $false }
        @{ Code = ' M'; Deleted = $false }
        @{ Code = 'R '; Deleted = $false }
    ) {
        # Arrange: a rename record carries its source path after it.
        $source = if ($Code -ceq 'R ') { ".claude/agent-memory/old.md$script:Nul" } else { '' }
        $text = "$Code .claude/agent-memory/a.md$script:Nul$source"

        # Act
        $records = @(ConvertFrom-AgentMemoryStatusRecord -Text $text)

        # Assert
        $records.Count | Should -Be 1
        $records[0].Path | Should -BeExactly '.claude/agent-memory/a.md'
        $records[0].Deleted | Should -Be $Deleted
    }

    It 'treats a path named by a deletion record and an untracked record as not deleted' {
        $text = "D  .claude/agent-memory/a.md${script:Nul}?? .claude/agent-memory/a.md$script:Nul"
        $records = @(ConvertFrom-AgentMemoryStatusRecord -Text $text)
        $records.Count | Should -Be 1
        $records[0].Deleted | Should -BeFalse -Because 'a path is a deletion only when every record that names it is one'
    }

    It 'returns the paths in ordinal order and leaves the rename source unlisted' {
        $text = "R  .claude/agent-memory/new.md$script:Nul.claude/agent-memory/old.md${script:Nul} D .claude/agent-memory/b.md${script:Nul}?? .claude/agent-memory/B.md$script:Nul"
        $records = @(ConvertFrom-AgentMemoryStatusRecord -Text $text)
        (@($records | ForEach-Object { "$($_.Path)=$($_.Deleted)" }) -join '|') | Should -BeExactly '.claude/agent-memory/B.md=False|.claude/agent-memory/b.md=True|.claude/agent-memory/new.md=False'
    }

    It 'returns an empty array for <Label>' -ForEach @(
        @{ Label = 'empty output'; Text = '' }
        @{ Label = 'no output'; Text = $null }
    ) {
        @(ConvertFrom-AgentMemoryStatusRecord -Text $Text).Count | Should -Be 0
    }

    It 'returns a non-ASCII path unchanged' {
        $path = '.claude/agent-memory/ex/caf' + [char]0x00E9 + '.md'
        $records = @(ConvertFrom-AgentMemoryStatusRecord -Text "?? $path$script:Nul")
        $records[0].Path | Should -BeExactly $path
        $records[0].Deleted | Should -BeFalse
        (ConvertFrom-AgentMemoryStatusText -Text "?? $path$script:Nul") | Should -BeExactly $path -Because 'the path list is the Path values of the records'
    }
}

Describe 'Get-AgentMemoryMode' {
    It 'returns <Expected> for check-ignore exit <Exit>' -ForEach @(
        @{ Exit = 0; Expected = 'ignored' }
        @{ Exit = 1; Expected = 'tracked' }
        @{ Exit = 128; Expected = 'tracked' }
    ) {
        Get-AgentMemoryMode -CheckIgnoreExitCode $Exit | Should -BeExactly $Expected
    }
}

Describe 'ConvertFrom-AgentMemoryConfig (spec AC-14)' {
    It 'accepts exactly schema_version 1 and a relative pointer' {
        $result = ConvertFrom-AgentMemoryConfig -Text '{"schema_version":1,"privacy_patterns":"config/push-down-privacy-patterns.json"}'
        $result.Valid | Should -BeTrue
        $result.Value | Should -BeExactly 'config/push-down-privacy-patterns.json'
        $result.Detail | Should -BeExactly ''
    }

    It 'rejects <Label>' -ForEach $script:InvalidConfigCase {
        $result = ConvertFrom-AgentMemoryConfig -Text $Text
        $result.Valid | Should -BeFalse
        $result.Value | Should -BeNullOrEmpty
        $result.Detail | Should -BeLike "*$Detail*"
    }
}

Describe 'ConvertFrom-AgentMemoryPatternText (spec AC-14)' {
    It 'parses regex and git-user-name patterns and applies the noreply allow rule' {
        $text = '{"schema_version":1,"patterns":[{"id":"P1","kind":"regex","source":"abc","flags":"i","description":"d"},{"id":"P2","kind":"git-user-name","description":"d"},{"id":"P3","kind":"regex","source":"x"}],"allow":[{"pattern_id":"P1","rule":"noreply","reason":"r"}]}'
        $result = ConvertFrom-AgentMemoryPatternText -Text $text
        $result.Valid | Should -BeTrue -Because $result.Detail
        (@($result.Value | ForEach-Object { $_.Id }) -join '|') | Should -BeExactly 'P1|P2|P3'
        $result.Value[0].AllowNoreply | Should -BeTrue
        $result.Value[0].Regex.IsMatch('ABC') | Should -BeTrue -Because 'flags i matches case-insensitively'
        $result.Value[1].Regex | Should -BeNullOrEmpty
        $result.Value[1].AllowNoreply | Should -BeFalse
        $result.Value[2].Regex.IsMatch('X') | Should -BeFalse -Because 'empty flags match case-sensitively'
    }

    It 'accepts a file without an allow list' {
        $result = ConvertFrom-AgentMemoryPatternText -Text '{"schema_version":1,"patterns":[{"id":"P1","kind":"regex","source":"a"}]}'
        $result.Valid | Should -BeTrue
        $result.Value[0].AllowNoreply | Should -BeFalse
    }

    It 'accepts a git-user-name entry that carries a normalization key' {
        $text = '{"schema_version":1,"patterns":[{"id":"PD5","kind":"git-user-name","description":"d","normalization":"nfc"}]}'
        $result = ConvertFrom-AgentMemoryPatternText -Text $text
        $result.Valid | Should -BeTrue -Because $result.Detail
        (@($result.Value | ForEach-Object { $_.Id }) -join '|') | Should -BeExactly 'PD5'
    }

    It 'rejects <Label>' -ForEach $script:InvalidPatternCase {
        $result = ConvertFrom-AgentMemoryPatternText -Text $Text
        $result.Valid | Should -BeFalse
        $result.Value | Should -BeNullOrEmpty
        $result.Detail | Should -BeLike "*$Detail*"
    }
}

Describe 'Get-AgentMemoryBaselinePattern (spec AC-12)' {
    It 'returns HT1 to HT6 in order, case-insensitive, with no allow rule' {
        $baseline = Get-AgentMemoryBaselinePattern
        (@($baseline | ForEach-Object { $_.Id }) -join '|') | Should -BeExactly 'HT1|HT2|HT3|HT4|HT5|HT6'
        @($baseline | Where-Object { $_.AllowNoreply }).Count | Should -Be 0
        @($baseline | Where-Object { -not ($_.Regex.Options -band [System.Text.RegularExpressions.RegexOptions]::IgnoreCase) }).Count | Should -Be 0
    }

    It 'has the ids of preserve_scan_host_tokens (cleanup-wt-host-tokens-v1)' {
        # Arrange: read the ids array of the cleanup preserve library, read-only.
        $library = Get-Content -LiteralPath (Join-Path $script:RepoRoot '.claude/skills/cleanup-merged-worktrees/scripts/cleanup_worktrees_preserve_lib.sh') -Raw
        $match = [regex]::Match($library, '(?ms)^preserve_scan_host_tokens\(\).*?local -a ids=\(([^)]*)\)')
        $match.Success | Should -BeTrue -Because 'the library defines preserve_scan_host_tokens with an ids array'
        $libraryIds = @($match.Groups[1].Value.Trim() -split '\s+')

        # Act
        $moduleIds = @(Get-AgentMemoryBaselinePattern | ForEach-Object { $_.Id })

        # Assert
        ($moduleIds -join '|') | Should -BeExactly ($libraryIds -join '|')
    }

    It 'matches <Id> for a run-time-built token' -ForEach @(
        @{ Id = 'HT1'; Parts = @('D', ':', '\', 'USERS', '\', 'sample') }
        @{ Id = 'HT2'; Parts = @('/mnt/', 'c', '/users/', 'sample') }
        @{ Id = 'HT3'; Parts = @('/ho', 'me/', 'sample') }
        @{ Id = 'HT4'; Parts = @('\', 'sample', '~', '1', '\') }
        @{ Id = 'HT5'; Parts = @('user', [string][char]64, 'example.invalid') }
        @{ Id = 'HT6'; Parts = @('%', 'USERPROFILE', '%') }
    ) {
        $token = -join $Parts
        $pattern = @(Get-AgentMemoryBaselinePattern | Where-Object { $_.Id -ceq $Id })[0]
        $pattern.Regex.IsMatch("note text $token end") | Should -BeTrue
    }
}

Describe 'Find-AgentMemoryPrivacyFinding (spec AC-12)' {
    It 'returns no finding for clean text with the baseline only' {
        $findings = @(Find-AgentMemoryPrivacyFinding -RelativePath $script:Note -Text 'Use git -C <worktree> status.' -Pattern (Get-AgentMemoryBaselinePattern) -GitUserName '')
        $findings.Count | Should -Be 0
    }

    It 'returns only the path and the pattern id for a baseline finding' {
        $findings = @(Find-AgentMemoryPrivacyFinding -RelativePath $script:Note -Text "contact $script:SyntheticEmail" -Pattern (Get-AgentMemoryBaselinePattern) -GitUserName '')
        $findings.Count | Should -Be 1
        $findings[0].RelativePath | Should -BeExactly $script:Note
        $findings[0].PatternId | Should -BeExactly 'HT5'
        (@($findings[0].PSObject.Properties.Name) -join '|') | Should -BeExactly 'RelativePath|PatternId'
    }

    It 'applies the noreply allow rule only to the pattern that carries it' {
        # Arrange: a pointed pattern with the allow rule and the baseline HT5 without it.
        $pointed = (ConvertFrom-AgentMemoryPatternText -Text '{"schema_version":1,"patterns":[{"id":"PD4","kind":"regex","source":"[a-z.]+@[a-z.]+\\.[a-z]{2,}","flags":"i"}],"allow":[{"pattern_id":"PD4","rule":"noreply","reason":"r"}]}').Value
        $patterns = @(Get-AgentMemoryBaselinePattern) + @($pointed)

        # Act
        $findings = @(Find-AgentMemoryPrivacyFinding -RelativePath $script:Note -Text "trailer $script:NoreplyEmail" -Pattern $patterns -GitUserName '')

        # Assert
        (@($findings | ForEach-Object { $_.PatternId }) -join '|') | Should -BeExactly 'HT5'
    }

    It 'reports a pointed regex finding when the address is not noreply' {
        $pointed = (ConvertFrom-AgentMemoryPatternText -Text '{"schema_version":1,"patterns":[{"id":"PD4","kind":"regex","source":"[a-z.]+@[a-z.]+\\.[a-z]{2,}","flags":"i"}],"allow":[{"pattern_id":"PD4","rule":"noreply","reason":"r"}]}').Value
        $findings = @(Find-AgentMemoryPrivacyFinding -RelativePath $script:Note -Text "mail $script:SyntheticEmail" -Pattern @($pointed) -GitUserName '')
        (@($findings | ForEach-Object { $_.PatternId }) -join '|') | Should -BeExactly 'PD4'
    }

    It 'matches the trimmed git user name case-insensitively for <Label>' -ForEach @(
        @{ Label = 'a present name'; Name = '  Sample Person '; Text = 'written by sample person'; Expected = 1 }
        @{ Label = 'an absent name'; Name = 'Sample Person'; Text = 'written by someone'; Expected = 0 }
        @{ Label = 'a blank name'; Name = '   '; Text = 'any text'; Expected = 0 }
    ) {
        $pointed = (ConvertFrom-AgentMemoryPatternText -Text '{"schema_version":1,"patterns":[{"id":"PD5","kind":"git-user-name"}]}').Value
        $findings = @(Find-AgentMemoryPrivacyFinding -RelativePath $script:Note -Text $Text -Pattern @($pointed) -GitUserName $Name)
        $findings.Count | Should -Be $Expected
    }

    It 'skips null pattern entries and accepts null text' {
        $findings = @(Find-AgentMemoryPrivacyFinding -RelativePath $script:Note -Text $null -Pattern @($null) -GitUserName $null)
        $findings.Count | Should -Be 0
    }
}

Describe 'push-down privacy pattern parity (spec AC-15)' {
    It 'parses config/push-down-privacy-patterns.json with the ids of ConvertFrom-PushDownPrivacyPatternText' {
        # Arrange: read the repository pattern file read-only and load the CI parser for comparison only.
        $text = Get-Content -LiteralPath (Join-Path $script:RepoRoot 'config/push-down-privacy-patterns.json') -Raw
        Import-Module (Join-Path $script:RepoRoot 'scripts/ci/PushDownPrivacyScan.psm1') -Force -ErrorAction Stop
        # Assignment unrolls the array the CI parser returns as one pipeline object.
        $ciPatterns = ConvertFrom-PushDownPrivacyPatternText -Text $text
        $ciIds = @($ciPatterns | ForEach-Object { $_.Id })
        $ciAllowedIds = @($ciPatterns | Where-Object { $_.AllowNoreply } | ForEach-Object { $_.Id })

        # Act
        $result = ConvertFrom-AgentMemoryPatternText -Text $text

        # Assert
        $result.Valid | Should -BeTrue -Because $result.Detail
        (@($result.Value | ForEach-Object { $_.Id }) -join '|') | Should -BeExactly ($ciIds -join '|')
        (@($result.Value | Where-Object { $_.AllowNoreply } | ForEach-Object { $_.Id }) -join '|') | Should -BeExactly ($ciAllowedIds -join '|')
    }
}
