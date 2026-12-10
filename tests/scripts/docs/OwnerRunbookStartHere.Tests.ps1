Set-StrictMode -Version Latest

# Repository gate for the shared Start here section of the two owner runbooks (issue #1286, decision
# D-1286-8). The release runbook and the rename runbook both open with the same Start here section, which
# holds the division of work and the one sequence table for both runbooks. This suite proves that the two
# copies are byte-identical after line-ending normalization and that each is the first section after the
# document title. The helpers are exercised with in-memory strings; the repository cases read the two
# tracked runbooks and write nothing.

BeforeDiscovery {
    $script:RunbookRows = @(
        @{ Runbook = 'the release runbook'; Kind = 'Release' }
        @{ Runbook = 'the rename runbook'; Kind = 'Rename' }
    )
}

BeforeAll {
    $script:RepoRoot = [System.IO.Path]::GetFullPath((Join-Path -Path $PSScriptRoot -ChildPath '../../..'))
    $script:ReleaseActivePath = '.dev/active/1254-drm-harness-release-and-deprecation/release-and-deprecation.runbook.md'
    $script:ReleaseCompletedPath = '.dev/completed/1254-drm-harness-release-and-deprecation/release-and-deprecation.runbook.md'
    $script:RenamePath = 'docs/drm-harness-rename-runbook.md'
    $script:StartHereHeading = 'Start here'

    function ConvertTo-RunbookLfText {
        # Normalize CRLF and lone CR line endings to LF.
        param([Parameter(Mandatory = $true)][AllowEmptyString()][string] $Text)
        return ($Text -replace "`r`n", "`n") -replace "`r", "`n"
    }

    function Get-RunbookHeadingLevel {
        # Return the ATX heading level of a line, or 0 when the line is not a heading.
        param([AllowEmptyString()][string] $Line)
        if ($Line -cmatch '^(#{1,6}) ') { return $Matches[1].Length }
        return 0
    }

    function Get-RunbookSection {
        # Return the text from the named heading up to the next heading of equal or higher level, or $null.
        param(
            [Parameter(Mandatory = $true)][AllowEmptyString()][string] $Text,
            [Parameter(Mandatory = $true)][string] $Heading,
            [int] $Level = 2
        )
        $lines = (ConvertTo-RunbookLfText -Text $Text) -split "`n"
        $marker = ('#' * $Level) + ' ' + $Heading
        $start = -1
        $inFence = $false
        $collected = [System.Collections.Generic.List[string]]::new()
        foreach ($line in $lines) {
            if ($line.TrimStart().StartsWith('```', [System.StringComparison]::Ordinal)) { $inFence = -not $inFence }
            $lineLevel = 0
            if (-not $inFence) { $lineLevel = Get-RunbookHeadingLevel -Line $line }
            if ($start -lt 0) {
                if ($line -ceq $marker) { $start = $collected.Count; $collected.Add($line) }
                continue
            }
            if ($lineLevel -gt 0 -and $lineLevel -le $Level) { break }
            $collected.Add($line)
        }
        if ($start -lt 0) { return $null }
        return ($collected.ToArray() -join "`n").TrimEnd("`n")
    }

    function Test-RunbookSectionFirst {
        # True when the first line is a '# ' title and the next non-blank line is the named level-2 heading.
        param(
            [Parameter(Mandatory = $true)][AllowEmptyString()][string] $Text,
            [Parameter(Mandatory = $true)][string] $Heading
        )
        $lines = @(((ConvertTo-RunbookLfText -Text $Text) -split "`n") | Where-Object { $_.Trim().Length -gt 0 })
        if ($lines.Count -lt 2) { return $false }
        if (-not $lines[0].StartsWith('# ', [System.StringComparison]::Ordinal)) { return $false }
        return ($lines[1] -ceq ('## ' + $Heading))
    }

    function Get-RunbookSectionDifference {
        # Compare two section texts after line-ending normalization; return $null when equal, else a message
        # naming the first differing line.
        param(
            [AllowNull()][string] $Left,
            [AllowNull()][string] $Right
        )
        if ([string]::IsNullOrEmpty($Left) -or [string]::IsNullOrEmpty($Right)) { return 'a Start here section is missing' }
        $leftText = ConvertTo-RunbookLfText -Text $Left
        $rightText = ConvertTo-RunbookLfText -Text $Right
        if ($leftText -ceq $rightText) { return $null }
        $leftLines = $leftText -split "`n"
        $rightLines = $rightText -split "`n"
        $count = [System.Math]::Max($leftLines.Count, $rightLines.Count)
        for ($index = 0; $index -lt $count; $index++) {
            $a = if ($index -lt $leftLines.Count) { $leftLines[$index] } else { '<end of section>' }
            $b = if ($index -lt $rightLines.Count) { $rightLines[$index] } else { '<end of section>' }
            if ($a -cne $b) { return "line $($index + 1) differs: '$a' versus '$b'" }
        }
        return 'the sections differ'
    }

    function Resolve-ReleaseRunbookPath {
        # Return the repository-relative path of the release runbook: the active path, else the completed
        # path; throw a clear message when neither exists. The existence check is injected.
        param([Parameter(Mandatory = $true)][scriptblock] $TestExists)
        foreach ($candidate in @($script:ReleaseActivePath, $script:ReleaseCompletedPath)) {
            if (& $TestExists $candidate) { return $candidate }
        }
        throw "RELEASE_RUNBOOK_NOT_FOUND: neither '$script:ReleaseActivePath' nor '$script:ReleaseCompletedPath' exists."
    }

    function Read-RunbookText {
        # Read a tracked runbook by its repository-relative path.
        param([Parameter(Mandatory = $true)][string] $RelativePath)
        $full = $script:RepoRoot
        foreach ($segment in ($RelativePath -split '/')) { $full = Join-Path -Path $full -ChildPath $segment }
        return [System.IO.File]::ReadAllText($full)
    }

    function Test-RunbookFile {
        param([Parameter(Mandatory = $true)][string] $RelativePath)
        $full = $script:RepoRoot
        foreach ($segment in ($RelativePath -split '/')) { $full = Join-Path -Path $full -ChildPath $segment }
        return (Test-Path -LiteralPath $full -PathType Leaf)
    }

    $script:SampleSection = "## Start here`n`nStart with the release runbook.`n`n| Order | Runbook |`n| --- | --- |`n| 1 | Release |"
}

Describe 'Owner runbook Start here helpers (in memory)' {
    It 'finds the release runbook at the active or completed path' {
        $activePath = $script:ReleaseActivePath
        $completedPath = $script:ReleaseCompletedPath
        Resolve-ReleaseRunbookPath -TestExists { param($p) -not [string]::IsNullOrEmpty($p) } | Should -BeExactly $activePath
        Resolve-ReleaseRunbookPath -TestExists { param($p) $p -ceq $completedPath }.GetNewClosure() | Should -BeExactly $completedPath
    }

    It 'fails with a clear message when neither release runbook path exists' {
        { Resolve-ReleaseRunbookPath -TestExists { param($p) [string]::IsNullOrEmpty($p) } } | Should -Throw 'RELEASE_RUNBOOK_NOT_FOUND: *1254-drm-harness-release-and-deprecation*'
    }

    It 'treats CRLF and LF copies as equal' {
        $lfDocument = "# Title`n`n$($script:SampleSection)`n`n## Next`n"
        $crlfDocument = $lfDocument.Replace("`n", "`r`n")
        $left = Get-RunbookSection -Text $lfDocument -Heading 'Start here'
        $right = Get-RunbookSection -Text $crlfDocument -Heading 'Start here'
        $left | Should -BeExactly $script:SampleSection
        Get-RunbookSectionDifference -Left $left -Right $right | Should -BeNullOrEmpty
    }

    It 'reports a one-character difference' {
        $changed = $script:SampleSection.Replace('| 1 | Release |', '| 2 | Release |')
        $message = Get-RunbookSectionDifference -Left $script:SampleSection -Right $changed
        $message | Should -BeLike 'line 7 differs:*'
    }

    It 'stops the section at the next heading of equal or higher level only' {
        $document = "# Title`n`n## Start here`n`nText.`n`n### Detail`n`nMore.`n`n# Other`n"
        Get-RunbookSection -Text $document -Heading 'Start here' | Should -BeExactly "## Start here`n`nText.`n`n### Detail`n`nMore."
    }

    It 'ignores heading-like lines inside a fenced code block' {
        $document = "# Title`n`n## Start here`n`n``````text`n## not a heading`n```````n`n## Next`n"
        Get-RunbookSection -Text $document -Heading 'Start here' | Should -BeExactly "## Start here`n`n``````text`n## not a heading`n``````"
    }

    It 'reports a Start here section that is not first' {
        $document = "# Title`n`n## Purpose`n`nText.`n`n$($script:SampleSection)`n"
        Test-RunbookSectionFirst -Text $document -Heading 'Start here' | Should -BeFalse
        Test-RunbookSectionFirst -Text "Intro`n`n$($script:SampleSection)`n" -Heading 'Start here' | Should -BeFalse
        Test-RunbookSectionFirst -Text "# Title`n" -Heading 'Start here' | Should -BeFalse
        Test-RunbookSectionFirst -Text "# Title`r`n`r`n$($script:SampleSection)" -Heading 'Start here' | Should -BeTrue
    }

    It 'reports a missing Start here section' {
        $document = "# Title`n`n## Purpose`n`nText.`n"
        $section = Get-RunbookSection -Text $document -Heading 'Start here'
        $section | Should -BeNullOrEmpty
        Get-RunbookSectionDifference -Left $section -Right $script:SampleSection | Should -BeExactly 'a Start here section is missing'
    }

    It 'reports a section that is longer in one copy' {
        $longer = $script:SampleSection + "`n| 2 | Rename |"
        Get-RunbookSectionDifference -Left $script:SampleSection -Right $longer | Should -BeLike "line 8 differs: '<end of section>'*"
    }
}

Describe 'Owner runbook Start here identity (repository)' {
    BeforeAll {
        $script:ReleasePath = Resolve-ReleaseRunbookPath -TestExists { param($p) Test-RunbookFile -RelativePath $p }
        $script:RunbookText = @{
            Release = Read-RunbookText -RelativePath $script:ReleasePath
            Rename  = Read-RunbookText -RelativePath $script:RenamePath
        }
    }

    It 'has byte-identical Start here sections after line-ending normalization' {
        $release = Get-RunbookSection -Text $script:RunbookText.Release -Heading $script:StartHereHeading
        $rename = Get-RunbookSection -Text $script:RunbookText.Rename -Heading $script:StartHereHeading
        $release | Should -Not -BeNullOrEmpty -Because "$($script:ReleasePath) must have a '## Start here' section"
        $rename | Should -Not -BeNullOrEmpty -Because "$($script:RenamePath) must have a '## Start here' section"
        $difference = Get-RunbookSectionDifference -Left $release -Right $rename
        $difference | Should -BeNullOrEmpty -Because "both Start here sections must be identical: $difference"
        $releaseBytes = [System.Text.Encoding]::UTF8.GetBytes((ConvertTo-RunbookLfText -Text $release))
        $renameBytes = [System.Text.Encoding]::UTF8.GetBytes((ConvertTo-RunbookLfText -Text $rename))
        [System.Convert]::ToBase64String($releaseBytes) | Should -BeExactly ([System.Convert]::ToBase64String($renameBytes))
    }

    It 'places Start here first after the title in <Runbook>' -ForEach $script:RunbookRows {
        Test-RunbookSectionFirst -Text $script:RunbookText[$Kind] -Heading $script:StartHereHeading | Should -BeTrue -Because "$Runbook must open with '## Start here' directly after its title"
    }
}
