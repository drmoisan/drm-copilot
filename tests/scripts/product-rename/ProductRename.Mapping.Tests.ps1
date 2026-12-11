Set-StrictMode -Version Latest

# Unit suite for scripts/product-rename/ProductRename.Mapping.psm1 (issue #1250).
#
# The committed-load cases read scripts/product-rename/rename-mapping.json and assert rules and supersets
# only (spec rule R1): they never pin a count, a position, or the mapping_version value, so later surface
# children that append entries or spans leave them passing. Every other case builds its mapping from the
# in-memory spec-table fixture ProductRename.SpecTables.ps1 (rule R2, decision TG-D19).

BeforeDiscovery {
    . (Join-Path -Path $PSScriptRoot -ChildPath 'ProductRename.SpecTables.ps1')
    $script:EntryRows = @(Get-ProductRenameSpecEntry | ForEach-Object { @{ From = $_.From; To = $_.To } })
    $script:SpanRows = @(Get-ProductRenameSpecSpan | ForEach-Object { @{ Number = $_.Number; Value = $_.Value; Paths = $_.Paths; LineContains = $_.LineContains } })
    $script:UnqualifiedSpanRows = @($script:SpanRows | Where-Object { $_.Number -le 14 })
}

BeforeAll {
    . (Join-Path -Path $PSScriptRoot -ChildPath 'ProductRename.SpecTables.ps1')
    $script:ModulePath = Join-Path -Path $PSScriptRoot -ChildPath '../../../scripts/product-rename/ProductRename.Mapping.psm1'
    Import-Module -Name $script:ModulePath -Force -ErrorAction Stop
    $script:CommittedPath = Join-Path -Path $PSScriptRoot -ChildPath '../../../scripts/product-rename/rename-mapping.json'
    $script:Fixture = ConvertFrom-ProductRenameMappingJson -JsonText (Get-ProductRenameSpecMappingJson)

    function Get-InvalidMappingRule {
        # Serialize a mutated spec mapping, load it, and return the rule label of the named error.
        param([scriptblock] $Mutate)
        $object = Get-ProductRenameSpecMappingObject
        & $Mutate $object
        try {
            $null = ConvertFrom-ProductRenameMappingJson -JsonText ($object | ConvertTo-Json -Depth 8)
        } catch {
            $_.Exception.Message | Should -BeLike 'PRODUCT_RENAME_MAPPING_INVALID: *'
            return ($_.Exception.Message -split ': ')[1]
        }
        return 'NO_ERROR'
    }

    function Invoke-FixtureRewrite {
        param([string] $Text, [string] $Path = 'docs/probe.md')
        return Invoke-ProductRenameRewrite -Text $Text -Path $Path -TokenSet $script:Fixture.TokenSet -Spans $script:Fixture.Spans
    }
}

Describe 'Committed rename-mapping.json (rule R1)' {
    BeforeAll {
        $script:Committed = ConvertFrom-ProductRenameMappingJson -JsonText ([System.IO.File]::ReadAllText($script:CommittedPath))
    }

    It 'passes M1 to M6 with schema_version 1 and a positive integer mapping_version' {
        $script:Committed.SchemaVersion | Should -Be 1
        $script:Committed.MappingVersion | Should -BeGreaterThan 0
    }

    It 'contains the spec entry <From> -> <To>' -ForEach $script:EntryRows {
        $found = @($script:Committed.Entries | Where-Object { $_.From -ceq $From -and $_.To -ceq $To })
        $found.Count | Should -Be 1 -Because "the spec entry $From must be committed"
    }

    It 'contains spec span <Number> with equal value, paths, and line_contains' -ForEach $script:SpanRows {
        $found = @($script:Committed.Spans | Where-Object {
                $_.Value -ceq $Value -and $_.LineContains -ceq $LineContains -and ((@($_.Paths) -join '|') -ceq (@($Paths) -join '|'))
            })
        $found.Count | Should -Be 1 -Because "spec span $Number must be committed with its qualifiers"
    }

    It 'rewrites every loaded from, alone in a probe file, to its own to' {
        $failing = [System.Collections.Generic.List[string]]::new()
        foreach ($entry in $script:Committed.Entries) {
            $result = Invoke-ProductRenameRewrite -Text $entry.From -Path 'probe/probe.txt' -TokenSet $script:Committed.TokenSet -Spans $script:Committed.Spans
            if ($result.Text -cne $entry.To) { $failing.Add($entry.From) }
        }
        $script:Committed.Entries.Count | Should -BeGreaterThan 0
        $failing | Should -BeNullOrEmpty -Because "every loaded from must rewrite to its to: $($failing -join ', ')"
    }
}

Describe 'ConvertFrom-ProductRenameMappingJson rules (fixture)' {
    It 'loads the fixture with 17 entries and 17 spans' {
        $script:Fixture.Entries.Count | Should -Be 17
        $script:Fixture.Spans.Count | Should -Be 17
        $script:Fixture.MappingVersion | Should -Be 1
    }

    It 'names M1 for an empty from' {
        Get-InvalidMappingRule { param($m) $m.entries = @([ordered]@{ from = ''; to = '' }) + $m.entries } | Should -Be 'M1'
    }

    It 'names M1 for a duplicate from' {
        Get-InvalidMappingRule { param($m) $m.entries = @($m.entries) + @([ordered]@{ from = 'drmcopilot'; to = 'drmharness' }) } | Should -Be 'M1'
    }

    It 'names M1 for a from with no base form' {
        Get-InvalidMappingRule { param($m) $m.entries = @($m.entries) + @([ordered]@{ from = 'copilot'; to = 'harness' }) } | Should -Be 'M1'
    }

    It 'names M1 when entries is not an array of from/to objects' {
        Get-InvalidMappingRule { param($m) $m.entries = 'none' } | Should -Be 'M1'
        Get-InvalidMappingRule { param($m) $m.entries = @([ordered]@{ from = 'drm-copilot' }) } | Should -Be 'M1'
    }

    It 'names M2 for a to that is not the base-form rewrite of its from' {
        Get-InvalidMappingRule { param($m) $m.entries[8].to = 'drmfooext' } | Should -Be 'M2'
    }

    It 'names M3 for a to that contains a from' {
        Get-InvalidMappingRule { param($m) $m.entries = @([ordered]@{ from = 'drm-copilot'; to = 'drm-copilot-x' }); $m.protected_spans = @() } | Should -Be 'M3'
    }

    It 'names M4 for schema_version <Value>' -ForEach @(@{ Value = 2 }, @{ Value = '1' }) {
        $version = $Value
        Get-InvalidMappingRule { param($m) $m.schema_version = $version }.GetNewClosure() | Should -Be 'M4'
    }

    It 'names M4 for mapping_version <Value>' -ForEach @(@{ Value = 0 }, @{ Value = -1 }, @{ Value = 1.5 }) {
        $version = $Value
        Get-InvalidMappingRule { param($m) $m.mapping_version = $version }.GetNewClosure() | Should -Be 'M4'
    }

    It 'names M5 for the 0.2 order with drmcopilotextension before DanMoisan.drm-copilot' {
        Get-InvalidMappingRule {
            param($m)
            $list = [System.Collections.Generic.List[object]]::new([object[]]$m.entries)
            $moved = $list[4]
            $list.RemoveAt(4)
            $list.Insert(1, $moved)
            $m.entries = $list.ToArray()
        } | Should -Be 'M5'
    }

    It 'names M5 for a CR or LF in a value' {
        Get-InvalidMappingRule { param($m) $m.entries[16].to = "drmharness`r" } | Should -Be 'M5'
        Get-InvalidMappingRule { param($m) $m.entries[16].to = "drmharness`n" } | Should -Be 'M5'
    }

    It 'names M6 for <Case>' -ForEach @(
        @{ Case = 'an unknown span key'; Edit = { param($s) $s[0]['note'] = 'x' } }
        @{ Case = 'a kind other than literal'; Edit = { param($s) $s[0]['kind'] = 'regex' } }
        @{ Case = 'an empty value'; Edit = { param($s) $s[0]['value'] = '' } }
        @{ Case = 'a value holding no from'; Edit = { param($s) $s[0]['value'] = 'example.com' } }
        @{ Case = 'empty paths'; Edit = { param($s) $s[16]['paths'] = [string[]]@() } }
        @{ Case = 'a paths glob with a backslash'; Edit = { param($s) $s[16]['paths'] = [string[]]@('extensions\README.md') } }
        @{ Case = 'empty line_contains'; Edit = { param($s) $s[16]['line_contains'] = '' } }
        @{ Case = 'a duplicate span'; Edit = { param($s) $s.Add($s[0]) } }
        @{ Case = 'a span that is not an object'; Edit = { param($s) $s[0] = 'drm-copilot' } }
    ) {
        $edit = $Edit
        Get-InvalidMappingRule {
            param($m)
            $list = [System.Collections.Generic.List[object]]::new([object[]]$m.protected_spans)
            & $edit $list
            $m.protected_spans = $list.ToArray()
        }.GetNewClosure() | Should -Be 'M6'
    }

    It 'names M6 when protected_spans is not an array' {
        Get-InvalidMappingRule { param($m) $m.protected_spans = 'none' } | Should -Be 'M6'
    }

    It 'names JSON for text that is not a JSON object' {
        { ConvertFrom-ProductRenameMappingJson -JsonText '{' } | Should -Throw 'PRODUCT_RENAME_MAPPING_INVALID: JSON: *'
        { ConvertFrom-ProductRenameMappingJson -JsonText '[1]' } | Should -Throw 'PRODUCT_RENAME_MAPPING_INVALID: JSON: *'
    }

    It 'carries the named code and line on the error' {
        $caught = $null
        try { ConvertFrom-ProductRenameMappingJson -JsonText '{' } catch { $caught = $_ }
        $caught.Exception.Data['ProductRenameCode'] | Should -Be 'PRODUCT_RENAME_MAPPING_INVALID'
        @($caught.Exception.Data['ProductRenameLines']).Count | Should -Be 1
    }
}

Describe 'Scope moves: rule M7 and the M2 scope move (fixture)' {
    # Each case sets or removes scope_moves and sets the to of the scoped package entry explicitly, so it
    # does not depend on the values the fixture or the committed file carry.
    It 'loads a mapping whose scoped to follows a declared scope move' {
        $object = Get-ProductRenameSpecMappingObject
        $object['scope_moves'] = @([ordered]@{ from = '@danmoisan/'; to = '@dmoisan/' })
        foreach ($entry in $object.entries) { if ($entry.from -ceq '@danmoisan/drm-copilot-mcp') { $entry.to = '@dmoisan/drm-harness-mcp' } }
        $loaded = ConvertFrom-ProductRenameMappingJson -JsonText ($object | ConvertTo-Json -Depth 8)
        @($loaded.ScopeMoves).Count | Should -Be 1
        $loaded.ScopeMoves[0].From | Should -BeExactly '@danmoisan/'
        $loaded.ScopeMoves[0].To | Should -BeExactly '@dmoisan/'
        $result = Invoke-ProductRenameRewrite -Text '@danmoisan/drm-copilot-mcp' -Path 'probe/probe.txt' -TokenSet $loaded.TokenSet -Spans $loaded.Spans
        $result.Text | Should -BeExactly '@dmoisan/drm-harness-mcp'
    }

    It 'names M2 for a @dmoisan/ target without scope_moves' {
        Get-InvalidMappingRule {
            param($m)
            $m.Remove('scope_moves')
            foreach ($entry in $m.entries) { if ($entry.from -ceq '@danmoisan/drm-copilot-mcp') { $entry.to = '@dmoisan/drm-harness-mcp' } }
        } | Should -Be 'M2'
    }

    It 'names M2 for a scoped to that no declared move produces' {
        Get-InvalidMappingRule {
            param($m)
            $m['scope_moves'] = @([ordered]@{ from = '@danmoisan/'; to = '@dmoisan/' })
            foreach ($entry in $m.entries) { if ($entry.from -ceq '@danmoisan/drm-copilot-mcp') { $entry.to = '@other/drm-harness-mcp' } }
        } | Should -Be 'M2'
        Get-InvalidMappingRule {
            param($m)
            $m['scope_moves'] = @([ordered]@{ from = '@danmoisan/'; to = '@dmoisan/' })
            foreach ($entry in $m.entries) { if ($entry.from -ceq '@danmoisan/drm-copilot-mcp') { $entry.to = '@danmoisan/drm-harness-' + 'mcp' } }
        } | Should -Be 'M2' -Because 'a declared move applies to every entry whose rewrite starts with its from'
    }

    It 'names M7 for <Case>' -ForEach @(
        @{ Case = 'scope_moves that is not an array'; Moves = [ordered]@{ from = '@danmoisan/'; to = '@dmoisan/' } }
        @{ Case = 'an item that is not an object'; Moves = @('@danmoisan/') }
        @{ Case = 'a missing from'; Moves = @([ordered]@{ to = '@dmoisan/' }) }
        @{ Case = 'a non-string from'; Moves = @([ordered]@{ from = 5; to = '@dmoisan/' }) }
        @{ Case = 'a missing to'; Moves = @([ordered]@{ from = '@danmoisan/' }) }
        @{ Case = 'a non-string to'; Moves = @([ordered]@{ from = '@danmoisan/'; to = $true }) }
        @{ Case = 'a from without the trailing slash'; Moves = @([ordered]@{ from = '@danmoisan'; to = '@dmoisan/' }) }
        @{ Case = 'a from without the leading at sign'; Moves = @([ordered]@{ from = 'danmoisan/'; to = '@dmoisan/' }) }
        @{ Case = 'an upper-case to'; Moves = @([ordered]@{ from = '@danmoisan/'; to = '@DMoisan/' }) }
        @{ Case = 'a duplicate from'; Moves = @([ordered]@{ from = '@danmoisan/'; to = '@dmoisan/' }, [ordered]@{ from = '@danmoisan/'; to = '@other/' }) }
        @{ Case = 'a from equal to its to'; Moves = @([ordered]@{ from = '@dmoisan/'; to = '@dmoisan/' }) }
    ) {
        $moves = $Moves
        Get-InvalidMappingRule {
            param($m)
            $m['scope_moves'] = $moves
            foreach ($entry in $m.entries) { if ($entry.from -ceq '@danmoisan/drm-copilot-mcp') { $entry.to = '@dmoisan/drm-harness-mcp' } }
        }.GetNewClosure() | Should -Be 'M7'
    }

    It 'validates a mapping without scope_moves as before' {
        $object = Get-ProductRenameSpecMappingObject
        $object.Remove('scope_moves')
        $object.entries = @($object.entries | Where-Object { $_.from -cne '@danmoisan/drm-copilot-mcp' })
        $loaded = ConvertFrom-ProductRenameMappingJson -JsonText ($object | ConvertTo-Json -Depth 8)
        $loaded.Entries.Count | Should -Be 16
        $loaded.PSObject.Properties.Name | Should -Contain 'ScopeMoves'
        @($loaded.ScopeMoves).Count | Should -Be 0
        $object['scope_moves'] = @()
        @((ConvertFrom-ProductRenameMappingJson -JsonText ($object | ConvertTo-Json -Depth 8)).ScopeMoves).Count | Should -Be 0
    }
}

Describe 'Invoke-ProductRenameRewrite (fixture)' {
    It 'rewrites <From> to <To>' -ForEach $script:EntryRows {
        $result = Invoke-FixtureRewrite -Text "x $From y"
        $result.Text | Should -BeExactly "x $To y"
        $result.Total | Should -Be 1
    }

    It 'rewrites the Copilot tool prefix drmcopilotextension/ to drmharnessextension/' {
        (Invoke-FixtureRewrite -Text 'tools: [drmcopilotextension/run]').Text | Should -BeExactly 'tools: [drmharnessextension/run]'
    }

    It 'leaves DRM-copilot unchanged (case-sensitive)' {
        $result = Invoke-FixtureRewrite -Text 'DRM-copilot'
        $result.Text | Should -BeExactly 'DRM-copilot'
        $result.Changed | Should -BeFalse
    }

    It 'leaves span <Number> unchanged and uncounted while a bare drm-copilot on the line is rewritten' -ForEach $script:UnqualifiedSpanRows {
        $result = Invoke-FixtureRewrite -Text "$Value drm-copilot"
        $result.Text | Should -BeExactly "$Value drm-harness"
        $result.Total | Should -Be 1
    }

    It 'keeps the old repository slug in <Path>' -ForEach @(
        @{ Path = '.dev/active/0001-x/issue.md' }
        @{ Path = 'extensions/drm-harness/test/lib/a.test.ts' }
        @{ Path = 'tests/fixtures/a.json' }
    ) {
        $text = "uses: drmoisan/drm-copilot/.github/workflows/ci.yml@main`nsee https://github.com/drmoisan/drm-copilot/issues drm-copilot`n"
        $result = Invoke-FixtureRewrite -Text $text -Path $Path
        $result.Text | Should -BeExactly "uses: drmoisan/drm-copilot/.github/workflows/ci.yml@main`nsee https://github.com/drmoisan/drm-copilot/issues drm-harness`n"
        $result.Total | Should -Be 1
    }

    It 'rewrites the old repository slug in <Path>' -ForEach @(
        @{ Path = 'packages/mcp-server/package.json' }
        @{ Path = 'extensions/drm-harness/src/a.ts' }
        @{ Path = '.github/workflows/a.yml' }
    ) {
        $result = Invoke-FixtureRewrite -Text 'https://github.com/drmoisan/drm-copilot.git' -Path $Path
        $result.Text | Should -BeExactly 'https://github.com/drmoisan/drm-harness.git'
        $result.Total | Should -Be 1
    }

    It 'leaves a token that overlaps a span unchanged and uncounted' {
        $result = Invoke-FixtureRewrite -Text 'DanMoisan.drm-copilot.generation'
        $result.Text | Should -BeExactly 'DanMoisan.drm-copilot.generation'
        $result.Total | Should -Be 0
    }

    It 'counts per from under longest match first' {
        $result = Invoke-FixtureRewrite -Text 'drmcopilotextension drmcopilotshell drm-copilot drm-copilot'
        $result.Counts['drmcopilotextension'] | Should -Be 1
        $result.Counts['drmcopilotshell'] | Should -Be 1
        $result.Counts['drm-copilot'] | Should -Be 2
        $result.Counts.Contains('drmcopilot') | Should -BeFalse
        $result.Counts.Contains('drmcopilotext') | Should -BeFalse
    }

    It 'counts case-variant from keys drmCopilotExtension and drmcopilotextension separately' {
        $result = Invoke-FixtureRewrite -Text 'drmCopilotExtension drmcopilotextension drmcopilotextension'
        $result.Counts['drmCopilotExtension'] | Should -Be 1
        $result.Counts['drmcopilotextension'] | Should -Be 2
        ($result.Counts.Values | Measure-Object -Sum).Sum | Should -Be $result.Total
    }

    It 'gives the same output for the entries in another order (M2)' {
        $text = (@(Get-ProductRenameSpecEntry | ForEach-Object { $_.From }) -join ' | ')
        $reversed = New-ProductRenameTokenSet -Entries ([object[]]@($script:Fixture.Entries[($script:Fixture.Entries.Count - 1)..0]))
        $forward = Invoke-FixtureRewrite -Text $text
        $backward = Invoke-ProductRenameRewrite -Text $text -Path 'docs/probe.md' -TokenSet $reversed -Spans $script:Fixture.Spans
        $backward.Text | Should -BeExactly $forward.Text
    }

    It 'reports an input with no token unchanged' {
        $result = Invoke-FixtureRewrite -Text 'nothing to rename'
        $result.Changed | Should -BeFalse
        $result.Text | Should -BeExactly 'nothing to rename'
    }

    It 'handles an empty token set and empty text' {
        $empty = New-ProductRenameTokenSet -Entries @()
        (Invoke-ProductRenameRewrite -Text 'drm-copilot' -Path 'a' -TokenSet $empty -Spans @()).Changed | Should -BeFalse
        (Invoke-FixtureRewrite -Text '').Total | Should -Be 0
        ConvertTo-ProductRenameMappedString -Value 'drm-copilot' -TokenSet $empty | Should -BeExactly 'drm-copilot'
    }
}

Describe 'Qualified protected spans (X-5, fixture)' {
    BeforeAll {
        $script:GateText = "`$legacyRulesetName = 'drm-copilot CI Required Gate'`n`$RulesetName = 'drm-copilot CI Required Gate'`n"
        $script:GateExpected = "`$legacyRulesetName = 'drm-copilot CI Required Gate'`n`$RulesetName = 'drm-harness CI Required Gate'`n"
    }

    It 'protects span 16 on the Legacy line in <Path>' -ForEach @(
        @{ Path = 'scripts/ci/Set-CiRequiredChecks.ps1' }
        @{ Path = 'extensions/drm-harness/resources/ci-workflows/Set-CiRequiredChecks.ps1' }
        @{ Path = 'tests/scripts/ci/Set-CiRequiredChecks.Tests.ps1' }
    ) {
        (Invoke-FixtureRewrite -Text $script:GateText -Path $Path).Text | Should -BeExactly $script:GateExpected
    }

    It 'rewrites the same Legacy line in another path' {
        (Invoke-FixtureRewrite -Text $script:GateText -Path 'scripts/ci/Other.ps1').Text | Should -BeExactly $script:GateText.Replace('drm-copilot', 'drm-harness')
    }

    It 'treats a qualifying line ending in CRLF as its LF form' {
        $crlf = $script:GateText.Replace("`n", "`r`n")
        (Invoke-FixtureRewrite -Text $crlf -Path 'scripts/ci/Set-CiRequiredChecks.ps1').Text | Should -BeExactly $script:GateExpected.Replace("`n", "`r`n")
    }

    It 'protects span 17 only on a deprecated line of extensions/*/README.md' {
        $text = "- ``drmCopilotExtension.run`` (deprecated)`n- ``drmCopilotExtension.open```n"
        $expected = "- ``drmCopilotExtension.run`` (deprecated)`n- ``drmHarnessExtension.open```n"
        (Invoke-FixtureRewrite -Text $text -Path 'extensions/drm-copilot/README.md').Text | Should -BeExactly $expected
        (Invoke-FixtureRewrite -Text $text -Path 'docs/README.md').Text | Should -BeExactly $text.Replace('drmCopilotExtension', 'drmHarnessExtension')
    }

    It 'matches the line qualifier ignoring case (TG-D13)' {
        $text = "LEGACY 'drm-copilot CI Required Gate'"
        (Invoke-FixtureRewrite -Text $text -Path 'scripts/ci/Set-CiRequiredChecks.ps1').Text | Should -BeExactly $text
    }
}

Describe 'Get-ProductRenameTextDecision and byte round trip' {
    It 'round-trips <Case> byte for byte with a UTF-8 BOM restored' -ForEach @(
        @{ Case = 'BOM, CRLF, LF, mixed, no final newline'; Text = "a drm-copilot`r`nb`nc drm-copilot"; Bom = $true }
        @{ Case = 'LF with a final newline'; Text = "drm-copilot`n"; Bom = $false }
        @{ Case = 'CRLF only'; Text = "x`r`ndrm-copilot`r`n"; Bom = $false }
    ) {
        $body = [System.Text.UTF8Encoding]::new($false).GetBytes($Text)
        $bytes = if ($Bom) { [byte[]](@(0xEF, 0xBB, 0xBF) + $body) } else { $body }
        $decision = Get-ProductRenameTextDecision -Bytes $bytes
        $decision.Status | Should -Be 'TEXT'
        $decision.HasBom | Should -Be $Bom
        $result = Invoke-FixtureRewrite -Text $decision.Text
        $written = ConvertTo-ProductRenameFileByte -Text $result.Text -HasBom:$decision.HasBom
        $expectedBody = [System.Text.UTF8Encoding]::new($false).GetBytes($Text.Replace('drm-copilot', 'drm-harness'))
        $expected = if ($Bom) { [byte[]](@(0xEF, 0xBB, 0xBF) + $expectedBody) } else { $expectedBody }
        [System.Convert]::ToBase64String($written) | Should -BeExactly ([System.Convert]::ToBase64String($expected))
        $unchanged = ConvertTo-ProductRenameFileByte -Text $decision.Text -HasBom:$decision.HasBom
        [System.Convert]::ToBase64String($unchanged) | Should -BeExactly ([System.Convert]::ToBase64String($bytes))
    }

    It 'gives BINARY for a NUL at byte index 7999' {
        $bytes = [byte[]]::new(9000); for ($i = 0; $i -lt $bytes.Length; $i++) { $bytes[$i] = 0x61 }; $bytes[7999] = 0
        (Get-ProductRenameTextDecision -Bytes $bytes).Status | Should -Be 'BINARY'
    }

    It 'does not give BINARY for a NUL only at index 8000 or later' {
        $bytes = [byte[]]::new(9000); for ($i = 0; $i -lt $bytes.Length; $i++) { $bytes[$i] = 0x61 }; $bytes[8000] = 0
        (Get-ProductRenameTextDecision -Bytes $bytes).Status | Should -Be 'TEXT'
    }

    It 'gives UNSUPPORTED_ENCODING for <Name>' -ForEach @(@{ Name = 'FF FE'; Bytes = [byte[]](0xFF, 0xFE, 0x61, 0x00) }, @{ Name = 'FE FF'; Bytes = [byte[]](0xFE, 0xFF, 0x00, 0x61) }) {
        (Get-ProductRenameTextDecision -Bytes $Bytes).Status | Should -Be 'UNSUPPORTED_ENCODING'
    }

    It 'gives NOT_UTF8 for an invalid UTF-8 sequence' {
        (Get-ProductRenameTextDecision -Bytes ([byte[]](0x61, 0xC3, 0x28))).Status | Should -Be 'NOT_UTF8'
    }

    It 'gives SYMLINK for mode 120000' {
        (Get-ProductRenameTextDecision -Bytes ([byte[]](0x61)) -Mode '120000').Status | Should -Be 'SYMLINK'
    }

    It 'uses no Get-Content or Set-Content command in the module' {
        $ast = [System.Management.Automation.Language.Parser]::ParseFile($script:ModulePath, [ref]$null, [ref]$null)
        $names = @($ast.FindAll({ param($node) $node -is [System.Management.Automation.Language.CommandAst] }, $true) | ForEach-Object { $_.GetCommandName() })
        $names | Should -Not -Contain 'Get-Content'
        $names | Should -Not -Contain 'Set-Content'
    }
}

Describe 'Glob helpers' {
    It 'compiles a matcher that agrees with Test-GlobMatch' -ForEach @(
        @{ Glob = 'extensions/*/README.md'; Path = 'extensions/drm-copilot/README.md'; Expected = $true }
        @{ Glob = 'extensions/*/README.md'; Path = 'extensions/a/b/README.md'; Expected = $false }
        @{ Glob = '.dev/active/*/evidence/**'; Path = '.dev/active/0999-x/evidence/a.md'; Expected = $true }
        @{ Glob = 'scripts/product-rename/**'; Path = 'scripts/product-rename/a.json'; Expected = $true }
        @{ Glob = 'a?c'; Path = 'abc'; Expected = $true }
    ) {
        $matcher = New-ProductRenameGlobMatcher -Glob @($Glob, 'unrelated/**')
        Test-ProductRenameGlobMatcher -Matcher $matcher -Path $Path | Should -Be $Expected
    }

    It 'returns no matcher for an empty set, which matches nothing' {
        $matcher = New-ProductRenameGlobMatcher -Glob @()
        $matcher | Should -BeNullOrEmpty
        Test-ProductRenameGlobMatcher -Matcher $null -Path 'a' | Should -BeFalse
    }

    It 'checks glob shape (rule S3): <Glob> -> <Expected>' -ForEach @(
        @{ Glob = 'a/**'; Expected = $true }
        @{ Glob = ''; Expected = $false }
        @{ Glob = 'a\b'; Expected = $false }
        @{ Glob = '/a'; Expected = $false }
        @{ Glob = 'C:/a'; Expected = $false }
    ) {
        Test-ProductRenameGlobShape -Glob $Glob | Should -Be $Expected
    }

    It 'rejects a non-string glob' {
        Test-ProductRenameGlobShape -Glob 5 | Should -BeFalse
    }

    It 'returns the eight base forms' {
        @(Get-ProductRenameBaseForm).Count | Should -Be 8
    }

    It 'applies a span without qualifiers in any path' {
        Test-ProductRenameSpanPath -Span ([pscustomobject]@{ Value = 'x'; Paths = $null; LineContains = $null }) -Path 'any/path' | Should -BeTrue
    }
}
