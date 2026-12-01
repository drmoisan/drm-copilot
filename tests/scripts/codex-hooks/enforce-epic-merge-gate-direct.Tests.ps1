#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Data-driven rows of the Codex copy of enforce-epic-merge-gate-direct.ps1 (issue #1246).

.DESCRIPTION
    Every entry of the shared row set tests/fixtures/epic_merge_gate_direct/decision-table.json
    (decision DEC-19) is one It against the Codex leg, loaded beside the Codex merge gate. The three reader scriptblocks are in-memory
    fakes that count their invocations, Invoke-DocsOnlyGitExe answers from the entry, and
    Invoke-DocsOnlyGhExe throws on any call (AC-7). The data-integrity rows check the index against
    the rule of the member plan ## Row-Set Derivation. No row writes a file, starts a process, or
    reads a clock; roots are synthetic forward-slash paths under /synthetic-worktrees/.
#>

BeforeDiscovery {
    $tablePath = Join-Path $PSScriptRoot '../../fixtures/epic_merge_gate_direct/decision-table.json'
    $discoveryTable = Get-Content -Raw -LiteralPath $tablePath | ConvertFrom-Json
    $script:DirectCases = @($discoveryTable.entries | ForEach-Object { @{ Id = $_.id; AlternativeId = $_.alternative_id } })
}

BeforeAll {
    $script:RepoRoot = (Resolve-Path "$PSScriptRoot/../../..").Path
    . (Join-Path $script:RepoRoot '.codex/hooks/enforce-epic-merge-gate.ps1')
    $legPath = Join-Path $script:RepoRoot '.codex/hooks/enforce-epic-merge-gate-direct.ps1'
    if (Test-Path -LiteralPath $legPath) { . $legPath }
    . (Join-Path $PSScriptRoot '../claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1')
    Import-Module (Resolve-Path (Join-Path $PSScriptRoot '../../../.claude/lib/worktree-resolution/WorktreeItemResolution.psm1')).Path -ErrorAction Stop
    Import-Module (Resolve-Path (Join-Path $PSScriptRoot '../../../.claude/lib/worktree-resolution/WorktreeRunResolution.psm1')).Path -ErrorAction Stop
    if (Get-Command Get-ChildOrchestratorCheckpointContent -ErrorAction SilentlyContinue) { Mock Get-ChildOrchestratorCheckpointContent { $null } }
    if (Get-Command Get-EpicOrchestratorCheckpointContent -ErrorAction SilentlyContinue) { Mock Get-EpicOrchestratorCheckpointContent { $null } }
    if (Get-Command Get-ParallelOrchestratorCheckpointContent -ErrorAction SilentlyContinue) { Mock Get-ParallelOrchestratorCheckpointContent { $null } }
    Mock Get-WorktreeItemCheckpointText -ModuleName WorktreeItemResolution { $null }
    Mock Get-WorktreeItemLiveRoot -ModuleName WorktreeItemResolution { $null }
    Mock Get-WorktreeRunCheckpointText -ModuleName WorktreeRunResolution { $null }

    $script:TableText = Get-Content -Raw -LiteralPath (Join-Path $script:RepoRoot 'tests/fixtures/epic_merge_gate_direct/decision-table.json')
    $script:Table = $script:TableText | ConvertFrom-Json
    $script:TableDocument = [System.Text.Json.JsonDocument]::Parse($script:TableText)
    $script:StageOrder = @('listing', 'T', 'X', 'A', 'F', 'S', 'O', 'M', 'P', 'C', 'R', 'L1', 'L2', 'L3')
    $script:Prefix = 'EPIC_MERGE_GATE_BLOCKED: EPIC_FAST_MERGE_NOT_VERIFIED: '
    $script:Row = $null
    $script:EpicTexts = @{}
    $script:ChildTexts = @{}
    $script:GitCalls = [System.Collections.Generic.List[object]]::new()
    $script:SessionCalls = 0
    $script:ReaderCalls = 0

    function Initialize-DirectEntry {
        # Select one entry and load its reader texts, read from the raw JSON so no value is converted.
        param([Parameter(Mandatory)] [string] $Id)
        $script:Row = @($script:Table.entries | Where-Object { $_.id -ceq $Id })[0]
        $element = @($script:TableDocument.RootElement.GetProperty('entries').EnumerateArray() | Where-Object { $_.GetProperty('id').GetString() -ceq $Id })[0]
        $script:EpicTexts = @{}
        $script:ChildTexts = @{}
        foreach ($pair in @(@{ Name = 'epic_checkpoints'; Map = $script:EpicTexts }, @{ Name = 'child_checkpoints'; Map = $script:ChildTexts })) {
            foreach ($item in $element.GetProperty($pair.Name).EnumerateArray()) {
                $names = @($item.EnumerateObject() | ForEach-Object { $_.Name })
                if ($names -ccontains 'text') { $pair.Map[$item.GetProperty('root').GetString()] = $item.GetProperty('text').GetString() }
                else { $pair.Map[$item.GetProperty('root').GetString()] = $item.GetProperty('checkpoint').GetRawText() }
            }
        }
        $script:GitCalls = [System.Collections.Generic.List[object]]::new()
        $script:SessionCalls = 0
        $script:ReaderCalls = 0
    }

    function Get-DirectExpectedReason {
        # Substitute the entry's placeholder values into its reason template.
        param([Parameter(Mandatory)] $Row)
        $template = $Row.expected.reason_template
        if ($null -eq $template) { return $null }
        foreach ($property in $Row.expected.placeholders.PSObject.Properties) { $template = $template.Replace("<$($property.Name)>", [string]$property.Value) }
        return $template
    }

    function Invoke-DirectLeg {
        # Run the leg on the selected entry with the counting fakes.
        return Get-EpicMergeGateDirectMergeDecision -CommandText ([string]$script:Row.command) -GetSessionRoot $script:GetSessionRoot -ReadEpicCheckpointText $script:ReadEpic -ReadChildCheckpointText $script:ReadChild
    }

    function Invoke-DirectCodexGate {
        # Run the Codex gate on the selected entry's command with the counting reader fakes, or without readers.
        param([switch] $WithoutReaders, [string] $EpicCheckpointRaw = '')
        $payloadRaw = @{ tool_name = 'Bash'; tool_input = @{ command = [string]$script:Row.command } } | ConvertTo-Json -Compress
        $arguments = @{ PayloadRaw = $payloadRaw; ChildCheckpointRaw = ''; EpicCheckpointRaw = $EpicCheckpointRaw; RepositoryRoot = [string]$script:Row.session_root }
        if (-not $WithoutReaders) { $arguments.ReadEpicCheckpointText = $script:ReadEpic; $arguments.ReadChildCheckpointText = $script:ReadChild }
        return Invoke-CodexEpicMergeDecision @arguments
    }

    $script:RealDirectLeg = if (Get-Command Get-EpicMergeGateDirectMergeDecision -CommandType Function -ErrorAction SilentlyContinue) { ${function:Get-EpicMergeGateDirectMergeDecision} }
    $script:GetSessionRoot = { $script:SessionCalls++; return [string]$script:Row.session_root }
    $script:ReadEpic = {
        param($Root)
        $script:ReaderCalls++
        if ($script:Row.reader_throws.epic) { throw [string]$script:Row.reader_throws.epic }
        if ($script:EpicTexts.ContainsKey([string]$Root)) { return $script:EpicTexts[[string]$Root] }
        return $null
    }
    $script:ReadChild = {
        param($Root)
        $script:ReaderCalls++
        if ($script:Row.reader_throws.child) { throw [string]$script:Row.reader_throws.child }
        if ($script:ChildTexts.ContainsKey([string]$Root)) { return $script:ChildTexts[[string]$Root] }
        return $null
    }

    Mock Invoke-DocsOnlyGhExe { throw 'Invoke-DocsOnlyGhExe must not be called by the direct-merge leg (AC-7).' }
    Mock Invoke-DocsOnlyGitExe {
        $script:GitCalls.Add([string[]]$GitArgs)
        $git = $script:Row.git
        if ($GitArgs[0] -ceq 'worktree') {
            if ($script:Row.worktree_listing.no_result) { return $null }
            return [pscustomobject]@{ ExitCode = [int]$script:Row.worktree_listing.exit; Output = [string]$script:Row.worktree_listing.text }
        }
        if ($GitArgs -ccontains 'MERGE_HEAD') { return [pscustomobject]@{ ExitCode = [int]$git.merge_head_exit; Output = '' } }
        if (@($GitArgs | Where-Object { $_.StartsWith('refs/remotes/origin/') }).Count -gt 0) {
            if ($git.pushed_head_throw) { throw [string]$git.pushed_head_throw }
            return [pscustomobject]@{ ExitCode = [int]$git.pushed_head_exit; Output = [string]$git.pushed_head_output }
        }
        if ($GitArgs[0] -ceq 'merge-base') { return [pscustomobject]@{ ExitCode = [int]$git.ancestry_exit; Output = '' } }
        if ($GitArgs[0] -ceq 'diff') { return [pscustomobject]@{ ExitCode = [int]$git.diff_exit; Output = [string]$git.diff_output } }
        if ($GitArgs[0] -ceq 'cat-file') { return [pscustomobject]@{ ExitCode = [int]$git.evidence_exit; Output = [string]$git.evidence_text } }
        return [pscustomobject]@{ ExitCode = 1; Output = '' }
    }
}

AfterAll {
    if ($script:TableDocument) { $script:TableDocument.Dispose() }
    foreach ($name in 'Initialize-DirectEntry', 'Get-DirectExpectedReason', 'Invoke-DirectLeg', 'Invoke-DirectCodexGate') { Remove-Item -LiteralPath "Function:\$name" -ErrorAction SilentlyContinue }
}

Describe 'Codex direct-merge leg of the epic merge gate (issue #1246)' {
    It 'baseline mock interception probe' { Invoke-EpicStateInterceptionProbe -Surface 'Claude' -Seam 'Get-WorktreeItemCheckpointText', 'Get-WorktreeItemLiveRoot', 'Get-WorktreeRunCheckpointText' }

    Context 'shared row set entries' {
        It '<AlternativeId> decides as its entry records (AC-4, AC-6 to AC-9)' -ForEach $script:DirectCases {
            # Arrange
            Initialize-DirectEntry -Id $Id
            $row = $script:Row
            $expectedReason = Get-DirectExpectedReason -Row $row

            # Act
            $result = Invoke-DirectLeg

            # Assert
            $result.Applies | Should -Be ([bool]$row.expected.applies) -Because "$AlternativeId records Applies $($row.expected.applies)"
            $result.Allowed | Should -Be ([bool]$row.expected.allowed) -Because "$AlternativeId records Allowed $($row.expected.allowed)"
            if ($null -eq $expectedReason) { $result.Reason | Should -BeNullOrEmpty } else { $result.Reason | Should -BeExactly $expectedReason }
            Should -Invoke Invoke-DocsOnlyGitExe -Exactly -Times ([int]$row.git_calls) -Scope It
            Should -Invoke Invoke-DocsOnlyGhExe -Exactly -Times 0 -Scope It
            $script:SessionCalls | Should -Be ([int]$row.session_root_calls) -Because 'the -GetSessionRoot fake count is recorded per entry'
            $reached = @($row.stages_reached)
            $joined = @($script:GitCalls | ForEach-Object { $_ -join ' ' })
            @($joined | Where-Object { $_ -match '(^| )fetch( |$)' }).Count | Should -Be 0 -Because 'the leg never fetches'
            if ($reached -ccontains 'listing') { @($joined | Where-Object { $_ -ceq 'worktree list --porcelain' }).Count | Should -Be 1 }
            if ($reached -ccontains 'M') { @($joined | Where-Object { $_ -ceq 'rev-parse -q --verify MERGE_HEAD' }).Count | Should -Be 1 }
            if ($reached -ccontains 'P') { @($joined | Where-Object { $_.StartsWith('rev-parse --verify refs/remotes/origin/') }).Count | Should -Be 1 }
            if ($reached -ccontains 'L3') { @($joined | Where-Object { $_.StartsWith('cat-file -p ') }).Count | Should -Be 1 }
            $reviewCalls = @($joined | Where-Object { $_.StartsWith('merge-base ') -or $_.StartsWith('diff ') }).Count
            if ($reviewCalls -gt 0) { $reached | Should -Contain 'R' }
        }
    }

    Context 'row set bounds and call counts' {
        It 'records git_calls at most the sum of the spec bounds of the stages each entry reaches' {
            # Arrange
            $bound = @{ listing = 1; M = 1; P = 1; R = 2; L3 = 1 }

            # Act
            $over = @(foreach ($row in $script:Table.entries) {
                    $sum = 0
                    foreach ($stage in @($row.stages_reached)) { if ($bound.ContainsKey($stage)) { $sum += $bound[$stage] } }
                    if ([int]$row.git_calls -gt $sum) { $row.alternative_id }
                })

            # Assert
            $over | Should -BeNullOrEmpty -Because 'no entry exceeds the git-call bound of the stages it reaches'
        }

        It 'starts no seam for an entry without a candidate invocation (DEC-21)' {
            # Arrange
            $zero = @($script:Table.entries | Where-Object { @($_.row_ids | Where-Object { @('D22', 'D23', 'D24', 'D33', 'D34') -ccontains $_ }).Count -gt 0 -and $_.alternative_id -like 'A-D*' } | ForEach-Object { $_.alternative_id }) + @('A-CF24-1', 'A-CF26-1', 'A-CF27-1', 'A-SW-29')
            $candidates = @('A-SW-35', 'A-SW-36', 'A-SW-37')

            foreach ($id in $zero) {
                $row = @($script:Table.entries | Where-Object { $_.alternative_id -ceq $id })[0]
                [int]$row.git_calls | Should -Be 0 -Because "$id holds no candidate invocation"
                [int]$row.session_root_calls | Should -Be 0 -Because "$id holds no candidate invocation"

                # Act
                Initialize-DirectEntry -Id $row.id
                $null = Invoke-DirectLeg

                # Assert
                $script:GitCalls.Count | Should -Be 0 -Because "$id makes no git call"
                $script:SessionCalls | Should -Be 0 -Because "$id never reads the session root"
                $script:ReaderCalls | Should -Be 0 -Because "$id reads no checkpoint"
            }
            foreach ($id in $candidates) {
                $zero | Should -Not -Contain $id
                $row = @($script:Table.entries | Where-Object { $_.alternative_id -ceq $id })[0]
                [int]$row.git_calls | Should -Be 1 -Because "$id is a candidate under DEC-21"
                [int]$row.session_root_calls | Should -Be 1 -Because "$id is a candidate under DEC-21"
            }
        }

        It 'reports the earliest failing stage of every multi-fault entry (DEC-2)' {
            # Arrange
            $multi = @($script:Table.entries | Where-Object { @($_.faults).Count -gt 1 })
            $multi.Count | Should -BeGreaterThan 0

            foreach ($row in $multi) {
                $faults = @($row.faults)
                $positions = @($faults | ForEach-Object { [array]::IndexOf($script:StageOrder, $_) })
                ($positions -join ',') | Should -Be ((@($positions | Sort-Object) -join ',')) -Because "$($row.alternative_id) lists its faults in stage order"
                $row.expected.stage | Should -BeExactly $faults[0]

                # Act
                Initialize-DirectEntry -Id $row.id
                $result = Invoke-DirectLeg

                # Assert
                $result.Reason | Should -BeLike ($script:Prefix + "stage $($faults[0]) (*") -Because "$($row.alternative_id) denies at its first fault"
            }
        }
    }

    Context 'gate wiring' {
        BeforeEach {
            Mock Invoke-DocsOnlyGhExe { [pscustomobject]@{ ExitCode = 1; Output = '' } }
        }

        It '<AlternativeId> reaches the leg before the scope filter (AC-4, AC-18)' -ForEach @(
            @{ AlternativeId = 'A-D1-1'; Decision = 'allow' }
            @{ AlternativeId = 'A-D9-1'; Decision = 'deny' }
            @{ AlternativeId = 'A-D21-1'; Decision = 'deny' }
        ) {
            # Arrange
            $row = @($script:Table.entries | Where-Object { $_.alternative_id -ceq $AlternativeId })[0]
            Initialize-DirectEntry -Id $row.id
            $realLeg = $script:RealDirectLeg
            Mock Get-EpicMergeGateDirectMergeDecision { & $realLeg @PesterBoundParameters }
            Mock Test-EpicMergeGateCommandInScope { $true }

            # Act
            $gateResult = Invoke-DirectCodexGate

            # Assert
            if ($Decision -ceq 'allow') { $gateResult | Should -BeNullOrEmpty -Because "$AlternativeId is admitted by the leg" }
            else {
                $gateResult.hookSpecificOutput.permissionDecision | Should -BeExactly 'deny'
                $gateResult.hookSpecificOutput.permissionDecisionReason | Should -BeExactly (Get-DirectExpectedReason -Row $row)
            }
            Should -Invoke Get-EpicMergeGateDirectMergeDecision -Exactly -Times 1 -Scope It
            Should -Invoke Invoke-DocsOnlyGitExe -Exactly -Times ([int]$row.git_calls) -Scope It
            Should -Invoke Test-EpicMergeGateCommandInScope -Exactly -Times 0 -Scope It
        }

        It '<AlternativeId> keeps the decision the gate made without the leg (AC-10)' -ForEach @(
            @{ AlternativeId = 'A-D23-1' }
            @{ AlternativeId = 'A-D24-1' }
            @{ AlternativeId = 'A-D33-1' }
            @{ AlternativeId = 'A-D34-1' }
        ) {
            # Arrange
            $row = @($script:Table.entries | Where-Object { $_.alternative_id -ceq $AlternativeId })[0]
            Initialize-DirectEntry -Id $row.id

            # Act
            $wired = Invoke-DirectCodexGate | ConvertTo-Json -Depth 6 -Compress
            $without = Invoke-DirectCodexGate -WithoutReaders | ConvertTo-Json -Depth 6 -Compress

            # Assert
            $wired | Should -BeExactly $without -Because "$AlternativeId holds no candidate invocation, so the leg does not apply"
            $wired | Should -Not -BeLike '*EPIC_FAST_MERGE_NOT_VERIFIED*'
            Should -Invoke Invoke-DocsOnlyGitExe -Exactly -Times 0 -Scope It
        }

        It 'decides the integration PR merge of a fast-mode epic by its final CI gate as before (D23 deny, D24 allow)' {
            # Arrange
            Initialize-DirectEntry -Id 'E-D23-1'
            $deniedEpic = $script:EpicTexts[[string]$script:Row.session_root]

            # Act
            $denied = Invoke-DirectCodexGate -EpicCheckpointRaw $deniedEpic
            Initialize-DirectEntry -Id 'E-D24-1'
            $allowed = Invoke-DirectCodexGate -EpicCheckpointRaw $script:EpicTexts[[string]$script:Row.session_root]

            # Assert
            $deniedEpic | Should -Match '"fast_mode"\s*:\s*true'
            $denied.hookSpecificOutput.permissionDecision | Should -BeExactly 'deny'
            $allowed | Should -BeNullOrEmpty -Because 'a successful final epic CI gate with a matching PR number still admits the integration PR merge'
        }
    }

    Context 'row set data integrity (PD-9)' {
        It 'gives every index alternative exactly one entry and every entry an index alternative' {
            # Arrange
            $ids = @($script:Table.alternatives | ForEach-Object { $_.id })
            $used = @($script:Table.entries | ForEach-Object { $_.alternative_id })

            # Act
            $missing = @(foreach ($id in $ids) { if (@($used | Where-Object { $_ -ceq $id }).Count -ne 1) { $id } })
            $unknown = @(foreach ($id in $used) { if ($ids -cnotcontains $id) { $id } })

            # Assert
            $missing | Should -BeNullOrEmpty
            $unknown | Should -BeNullOrEmpty
            @($ids | Select-Object -Unique).Count | Should -Be $ids.Count
        }

        It 'holds exactly 236 alternatives with the per-source counts of the derivation rule' {
            # Arrange
            $sources = @($script:Table.alternatives | ForEach-Object { [string]$_.source })

            # Act
            $count = { param($Prefix) @($sources | Where-Object { $_.StartsWith($Prefix, [System.StringComparison]::Ordinal) }).Count }

            # Assert
            $sources.Count | Should -Be 236
            (& $count 'table:') | Should -Be 81
            (& $count 'enum:command-forms:') | Should -Be 55
            (& $count 'enum:config-field-values:') | Should -Be 33
            (& $count 'denial:') | Should -Be 28
            (& $count 'sweep:') | Should -Be 39
        }

        It 'covers every decision-table row and every stage label' {
            # Arrange
            $rows = @($script:Table.entries | ForEach-Object { @($_.row_ids) })
            $stages = @($script:Table.entries | ForEach-Object { [string]$_.expected.stage })

            # Act
            $missingRows = @(foreach ($n in 1..36) { if ($rows -cnotcontains "D$n") { "D$n" } })
            $missingStages = @(foreach ($s in 'T', 'X', 'F', 'S', 'O', 'M', 'P', 'C', 'R', 'L1', 'L2', 'L3', 'error') { if ($stages -cnotcontains $s) { $s } })

            # Assert
            $missingRows | Should -BeNullOrEmpty
            $missingStages | Should -BeNullOrEmpty
        }

        It 'uses each denial literal of the spec as the reason template of at least one entry' {
            # Arrange
            $prefix = 'EPIC_MERGE_GATE_BLOCKED: EPIC_FAST_MERGE_NOT_VERIFIED: '
            $literals = @(
                'stage T (target): the merge target worktree could not be resolved from the command text.'
                'stage T (target): the target worktree is on <branch>, which matches the integration branch pattern, but no epic checkpoint resolves for it.'
                'stage X (main push): a fast-mode epic never pushes to main; the integration pull request is the only route to main.'
                'stage F (fast mode): the epic checkpoint does not record fast_mode true and child_ci integration_only; a child reaches the integration branch through a child pull request.'
                'stage S (shape): a fast-mode child merge is one command of the form git [-C <path>] merge --no-ff [--no-edit] [-m <message> | -F <file>] <head_sha>.'
                'stage O (operand): <operand> is not the direct_merge.head_sha of exactly one features[] entry that is not merged.'
                'stage M (merge state): a merge is in progress in the target worktree.'
                'stage P (pushed head): refs/remotes/origin/<branch_name> does not equal the merge operand <operand>.'
                'stage C (child checkpoint): the checkpoint of branch <branch_name> could not be read as a JSON object.'
                'stage C (child checkpoint): the checkpoint of branch <branch_name> does not record epic_mode true, child_ci integration_only, fast_mode true, and a valid epic_context.integration_branch.'
                'stage C (child checkpoint): epic_context.integration_branch <recorded> differs from the target branch <target>.'
                'stage C (child checkpoint): step9_status of branch <branch_name> is not "passed".'
                'stage R (review): fast mode requires review_mode "concurrent".'
                'stage R (review): the last review_outcomes entry is not a PASS with an object-id head_sha.'
                'stage R (review): the review at <reviewed head> is stale against the merge operand <operand>.'
                'stage R (review): the review head state against the merge operand <operand> could not be resolved.'
                'stage L1 (record): the checkpoint records no local_qc_gate object.'
                'stage L1 (record): local_qc_gate.conclusion is not "success".'
                'stage L1 (record): local_qc_gate.head_sha is not a lowercase 40- or 64-character object id.'
                'stage L1 (record): the checkpoint feature-folder is absent or not a clean development-docs path.'
                'stage L1 (record): local_qc_gate.evidence_path is not a clean relative path under <feature-folder>/evidence/qa-gates/ that ends in .md.'
                'stage L2 (binding): local_qc_gate.head_sha <recorded head> differs from the head_sha of the last review_outcomes entry.'
                'stage L3 (evidence): <path> could not be read at the live head <operand>.'
                'stage L3 (evidence): <path> has no EXIT_CODE: line.'
                'stage L3 (evidence): the first EXIT_CODE: line of <path> is not 0.'
                'stage L3 (evidence): <path> has no Timestamp: line.'
                'stage L3 (evidence): <path> has no line Head: <recorded head>.'
                'verification failed with an error: <message>'
            )
            $templates = @($script:Table.entries | ForEach-Object { [string]$_.expected.reason_template })

            # Act
            $unused = @(foreach ($literal in $literals) { if ($templates -cnotcontains ($prefix + $literal)) { $literal } })

            # Assert
            $literals.Count | Should -Be 28
            $unused | Should -BeNullOrEmpty
        }
    }
}
