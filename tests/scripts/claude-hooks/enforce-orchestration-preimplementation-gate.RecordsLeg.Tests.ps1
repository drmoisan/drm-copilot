#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }
<#
.SYNOPSIS
    Records-only leg of the Claude preimplementation gate (issue #1296).

.DESCRIPTION
    Gate-level rows drive Invoke-OrchestrationPreimplementationGateDecision of
    .claude/hooks/enforce-orchestration-preimplementation-gate.ps1 for a checkpoint-free worktree
    whose changes are records (spec AC-1, AC-2, AC-4, AC-19).

    Isolation: the issue #737 baseline isolation form. Read-OrchestrationGateCheckpoint is mocked to
    the synthetic worktree /synthetic-worktrees/records-item with empty checkpoint text, the
    bookkeeping configuration and the staged-index reader are mocked, and every git fact comes from
    a mock of Invoke-DocsOnlyGitExe filtered on its git arguments. No row reads a real worktree
    listing, checkpoint, configuration file, or git index, and no row creates a file.
#>

Describe 'enforce-orchestration-preimplementation-gate.ps1 records-only leg (issue #1296)' {
    BeforeAll {
        $script:UnderTest = (Resolve-Path "$PSScriptRoot/../../../.claude/hooks/enforce-orchestration-preimplementation-gate.ps1").Path
        . $script:UnderTest
        . (Resolve-Path "$PSScriptRoot/../../../.claude/hooks/enforce-orchestration-preimplementation-gate-records.ps1").Path
        . (Join-Path $PSScriptRoot 'EpicStateIsolation.Baseline.Helpers.ps1')
        if (Get-Command Get-WorktreeResolutionGitFileText -ErrorAction SilentlyContinue) { Mock Get-WorktreeResolutionGitFileText { $null } }
        Register-EpicStateBaselineMock -Seam 'Get-WorktreeItemCheckpointText', 'Get-WorktreeItemLiveRoot', 'Get-EpicScopeCheckpointText' -Surface 'Claude'
        Register-EpicStateBaselineMock -Seam 'Get-CheckpointContent', 'Get-EpicCheckpointContent', 'Get-ParallelCheckpointContent' -Surface 'Codex'
        Import-Module (Resolve-Path "$PSScriptRoot/../../../.claude/lib/worktree-resolution/EpicScopeResolution.psm1").Path
        Mock Get-EpicScopeCheckpointText -ModuleName EpicScopeResolution { $null }
        Mock Resolve-OrchestrationGateTarget { [pscustomobject]@{ Status = 'OtherWorktree'; WorktreeRoot = '/synthetic-worktrees/records-item'; ReasonCode = $null; Detail = 'synthetic records worktree (issue #1296)' } }
        Import-Module (Resolve-Path "$PSScriptRoot/../../../.claude/lib/worktree-resolution/WorktreeRunResolution.psm1").Path
        Mock Get-WorktreeRunCheckpointText -ModuleName WorktreeRunResolution { $null }
        Mock Get-WorktreeItemLiveRoot -ModuleName WorktreeRunResolution { , [string[]] @() }

        $script:Root = '/synthetic-worktrees/records-item'
        $script:Nul = [string][char]0
        $script:GenericDenyText = 'PREIMPLEMENTATION_GATE_BLOCKED: Implementation operations require artifacts/orchestration/orchestrator-state.json to contain issue number, feature folder, route metadata, lifecycle readiness, and checkpoint state before implementation begins.'
        $script:Listing = "worktree /synthetic-worktrees/records-item`nHEAD 1111111111111111111111111111111111111111`nbranch refs/heads/records/2026-12-10-intake`n"

        function Set-RecordsLegGitFact {
            <#
            .SYNOPSIS
                Mock the git facts of the synthetic records worktree by their git arguments.
            #>
            [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSUseShouldProcessForStateChangingFunctions', '', Justification = 'Registers Pester mocks for one test only; it changes no system state.')]
            param(
                [string] $Expansion = '',
                [string] $StagedNameStatus = '',
                [string] $BranchDiff = '',
                [string] $MainFolder = ''
            )

            $expansionResult = [pscustomobject]@{ ExitCode = 0; Output = $Expansion }
            $stagedResult = [pscustomobject]@{ ExitCode = 0; Output = $StagedNameStatus }
            $branchResult = [pscustomobject]@{ ExitCode = 0; Output = $BranchDiff }
            $treeResult = [pscustomobject]@{ ExitCode = 0; Output = $MainFolder }
            $listingResult = [pscustomobject]@{ ExitCode = 0; Output = $script:Listing }
            Mock Invoke-DocsOnlyGitExe { [pscustomobject]@{ ExitCode = 128; Output = '' } }
            Mock Invoke-DocsOnlyGitExe -ParameterFilter { $GitArgs[0] -ceq 'ls-files' } -MockWith ({ $expansionResult }.GetNewClosure())
            Mock Invoke-DocsOnlyGitExe -ParameterFilter { $GitArgs[0] -ceq 'diff' -and $GitArgs -ccontains '--cached' } -MockWith ({ $stagedResult }.GetNewClosure())
            Mock Invoke-DocsOnlyGitExe -ParameterFilter { $GitArgs[0] -ceq 'diff' -and $GitArgs -cnotcontains '--cached' } -MockWith ({ $branchResult }.GetNewClosure())
            Mock Invoke-DocsOnlyGitExe -ParameterFilter { $GitArgs[0] -ceq 'ls-tree' } -MockWith ({ $treeResult }.GetNewClosure())
            Mock Invoke-DocsOnlyGitExe -ParameterFilter { $GitArgs[0] -ceq 'worktree' } -MockWith ({ $listingResult }.GetNewClosure())
        }

        function Get-RecordsLegGateDecision {
            <#
            .SYNOPSIS
                Run the gate decision for one Bash command or one Write path at the synthetic root.
            #>
            param([string] $Command, [string] $FilePath)

            $toolInput = if ($FilePath) { @{ file_path = $FilePath; content = '{}' } } else { @{ command = $Command } }
            $toolName = if ($FilePath) { 'Write' } else { 'Bash' }
            $toolInputRaw = @{ tool_name = $toolName; tool_input = $toolInput } | ConvertTo-Json -Compress -Depth 5
            return Invoke-OrchestrationPreimplementationGateDecision -ToolInputRaw $toolInputRaw
        }
    }

    BeforeEach {
        Mock Read-OrchestrationGateCheckpoint { [pscustomobject]@{ Resolved = $true; Raw = ''; Path = '/synthetic-worktrees/records-item/artifacts/orchestration/orchestrator-state.json'; DenyReason = $null } }
        Mock Get-OrchestrationGateBookkeepingConfigText { $null }
        Mock Get-OrchestrationGateStagedIndex { [pscustomobject]@{ ExitCode = 0; Output = '' } }
        Mock Get-OrchestrationGateReleaseAllowanceConfigText { $null }
        Mock Get-CheckpointContent { '' }
        Set-RecordsLegGitFact
    }

    It 'baseline mock interception probe' { Invoke-EpicStateInterceptionProbe -Surface 'Claude' -Seam 'Get-EpicScopeCheckpointText', 'Get-WorktreeItemCheckpointText', 'Get-WorktreeItemLiveRoot', 'Get-WorktreeRunCheckpointText' }

    Context 'fail-before rows (spec AC-19)' {
        It 'admits a directory operand add of .dev/potential' {
            # Arrange: the expansion of the directory operand is two new intake records.
            Set-RecordsLegGitFact -Expansion ("? .dev/potential/2026-12-10-intake-a.md$($script:Nul)? .dev/potential/promoted/2026-12-09-intake-b.md$($script:Nul)")

            # Act
            $decision = Get-RecordsLegGateDecision -Command 'git -C /synthetic-worktrees/records-item add -- .dev/potential'

            # Assert
            $decision.hookSpecificOutput.permissionDecision | Should -Be 'allow' -Because "reason: $($decision.hookSpecificOutput.permissionDecisionReason)"
        }

        It 'admits a pathless commit -F over a records-only staged index' {
            # Arrange: the staged index holds one intake record and one new promoted-folder file.
            $folderFile = '.dev/active/1296-records-only-changes-blocked-by-gates/issue.md'
            $names = ".dev/potential/2026-12-10-intake-a.md$($script:Nul)$folderFile$($script:Nul)"
            Mock Get-OrchestrationGateStagedIndex -MockWith ({ [pscustomobject]@{ ExitCode = 0; Output = $names } }.GetNewClosure())
            Set-RecordsLegGitFact -StagedNameStatus ("A$($script:Nul).dev/potential/2026-12-10-intake-a.md$($script:Nul)A$($script:Nul)$folderFile$($script:Nul)")

            # Act
            $decision = Get-RecordsLegGateDecision -Command 'git -C /synthetic-worktrees/records-item commit -F commit-message.txt'

            # Assert
            $decision.hookSpecificOutput.permissionDecision | Should -Be 'allow' -Because "reason: $($decision.hookSpecificOutput.permissionDecisionReason)"
        }

        It 'admits the receipt Write beneath a checkpoint-free root with a records-only diff' {
            # Arrange: the branch diff against origin/main is intake records only.
            Set-RecordsLegGitFact -BranchDiff ("A$($script:Nul).dev/potential/2026-12-10-intake-a.md$($script:Nul)D$($script:Nul).dev/potential/2026-12-09-intake-b.md$($script:Nul)")

            # Act
            $decision = Get-RecordsLegGateDecision -FilePath '/synthetic-worktrees/records-item/artifacts/pr_body_1295.receipt.json'

            # Assert
            $decision.hookSpecificOutput.permissionDecision | Should -Be 'allow' -Because "reason: $($decision.hookSpecificOutput.permissionDecisionReason)"
        }
    }

    Context 'Get-OrchestrationRecordsOnlyResult function rows (issue #1296)' {
        BeforeAll {
            $script:CheckpointPath = '/synthetic-worktrees/records-item/artifacts/orchestration/orchestrator-state.json'
            $script:F = '.dev/active/1296-records-only-changes-blocked-by-gates'

            function Invoke-RecordsLegFunction {
                <#
                .SYNOPSIS
                    Call the leg with injected readers; every git fact is an argument.
                #>
                param(
                    [string] $Command = '',
                    [string] $FilePath = '',
                    [string] $Staged = '',
                    [int] $StagedExit = 0,
                    [switch] $StagedThrows,
                    [string] $Expansion = '',
                    [int] $ExpansionExit = 0,
                    [string] $Tree = '',
                    [int] $TreeExit = 0,
                    [string] $BranchDiff = '',
                    [switch] $ListingThrows,
                    [AllowNull()][object] $CheckpointText = $null,
                    [AllowNull()][object] $LiveCheckpointText = $null
                )

                $checkpointPath = $script:CheckpointPath
                $fact = @{ Staged = $Staged; StagedExit = $StagedExit; StagedThrows = [bool]$StagedThrows; Expansion = $Expansion; ExpansionExit = $ExpansionExit; Tree = $Tree; TreeExit = $TreeExit; BranchDiff = $BranchDiff; ListingThrows = [bool]$ListingThrows; CheckpointText = $CheckpointText; LiveCheckpointText = $LiveCheckpointText }
                $stagedReader = { param([string] $Root) [void]$Root; if ($fact.StagedThrows) { throw 'staged index failed' }; [pscustomobject]@{ ExitCode = $fact.StagedExit; Output = $fact.Staged } }.GetNewClosure()
                $gitInvoker = {
                    param([string] $Root, [string[]] $GitArgs)
                    [void]$Root
                    if ($GitArgs[0] -ceq 'ls-files') { return [pscustomobject]@{ ExitCode = $fact.ExpansionExit; Output = $fact.Expansion } }
                    if ($GitArgs[0] -ceq 'ls-tree') { return [pscustomobject]@{ ExitCode = $fact.TreeExit; Output = $fact.Tree } }
                    if ($GitArgs[0] -ceq 'diff') { return [pscustomobject]@{ ExitCode = 0; Output = $fact.BranchDiff } }
                    throw "unexpected git call: $($GitArgs -join ' ')"
                }.GetNewClosure()
                $listingReader = { param([string] $Root) [void]$Root; if ($fact.ListingThrows) { throw 'listing failed' }; [pscustomobject]@{ ExitCode = 0; Output = "worktree /synthetic-worktrees/records-item`nHEAD 1`n`nworktree /synthetic-worktrees/other-item`nHEAD 2`n" } }.GetNewClosure()
                $checkpointReader = {
                    param([string] $Path)
                    if ($Path -ceq $checkpointPath) { return $fact.CheckpointText }
                    if ($Path -ceq '/synthetic-worktrees/other-item/artifacts/orchestration/orchestrator-state.json') { return $fact.LiveCheckpointText }
                    return $null
                }.GetNewClosure()
                return Get-OrchestrationRecordsOnlyResult -Command $Command -FilePath $FilePath -CheckpointPath $checkpointPath -StagedIndexReader $stagedReader -GitInvoker $gitInvoker -WorktreeListReader $listingReader -CheckpointTextReader $checkpointReader
            }
        }

        It 'allows the AC-1 and AC-2 form <Name>' -ForEach @(
            @{ Name = 'directory operand add'; Command = 'git add -- .dev/potential'; Expansion = "? .dev/potential/a.md`0"; Staged = '' }
            @{ Name = 'add without --'; Command = 'git add .dev/potential/a.md'; Expansion = "? .dev/potential/a.md`0"; Staged = '' }
            @{ Name = 'commit -m path-limited'; Command = "git commit -m 'records' -- .dev/potential/a.md"; Expansion = "C .dev/potential/a.md`0"; Staged = '' }
            @{ Name = 'commit --message pathless'; Command = "git commit --message 'records'"; Expansion = ''; Staged = "A`0.dev/potential/a.md`0" }
            @{ Name = 'commit -F pathless'; Command = 'git commit -F message.txt'; Expansion = ''; Staged = "A`0.dev/potential/a.md`0" }
            @{ Name = 'commit --file pathless'; Command = 'git commit --file message.txt'; Expansion = ''; Staged = "M`0.claude/agent-memory/x/a.md`0" }
            @{ Name = 'commit --trailer pathless'; Command = "git commit -m 'records' --trailer 'Refs: 1296'"; Expansion = ''; Staged = "A`0.dev/research/a.md`0" }
            @{ Name = 'add of a new promoted folder'; Command = 'git add -- .dev/active/1296-records-only-changes-blocked-by-gates'; Expansion = "? .dev/active/1296-records-only-changes-blocked-by-gates/issue.md`0"; Staged = '' }
        ) {
            # Arrange
            $parsed = ConvertFrom-RecordsOnlyNameStatus -Text $Staged
            $names = ($parsed | ForEach-Object { "$($_.Path)`0" }) -join ''
            Mock Get-OrchestrationGateStagedIndex -MockWith ({ [pscustomobject]@{ ExitCode = 0; Output = $names } }.GetNewClosure())

            # Act
            $result = Invoke-RecordsLegFunction -Command $Command -Expansion $Expansion -Staged $Staged

            # Assert
            $result.Allowed | Should -BeTrue -Because $result.DenySuffix
            $result.DenySuffix | Should -BeExactly ''
        }

        It 'gives <Code> for <Name>' -ForEach @(
            @{ Name = 'an expansion with a non-record path'; Command = 'git add -- .dev/potential'; Expansion = "? .dev/potential/a.md`0? .dev/potential/run.ps1`0"; Staged = ''; Code = 'PATH_NOT_RECORD' }
            @{ Name = 'a record add while a non-record entry is staged'; Command = 'git add -- .dev/potential/a.md'; Expansion = "? .dev/potential/a.md`0"; Staged = "M`0src/app.ps1`0"; Code = 'PATH_NOT_RECORD' }
            @{ Name = 'a path-limited commit with a non-record entry staged under its operand'; Command = 'git commit -m x -- .dev/potential'; Expansion = "C .dev/potential/a.md`0"; Staged = "A`0.dev/potential/tool.ps1`0"; Code = 'PATH_NOT_RECORD' }
            @{ Name = 'an empty expansion and staged index'; Command = 'git add -- .dev/potential'; Expansion = ''; Staged = ''; Code = 'STAGED_INDEX_EMPTY' }
            @{ Name = 'an evidence modify'; Command = 'git add -- .dev/active/1296-records-only-changes-blocked-by-gates/evidence'; Expansion = "C .dev/active/1296-records-only-changes-blocked-by-gates/evidence/a.md`0"; Staged = ''; Code = 'EVIDENCE_NOT_APPEND' }
        ) {
            # Act
            $result = Invoke-RecordsLegFunction -Command $Command -Expansion $Expansion -Staged $Staged -Tree "$($script:F)`n"

            # Assert
            $result.Allowed | Should -BeFalse
            $result.DenySuffix | Should -BeLike " Records-only leg not applied: RECORDS_ONLY_${Code}: *"
        }

        It 'allows a path-limited commit while a non-record entry is staged outside its operands' {
            # Act
            $result = Invoke-RecordsLegFunction -Command 'git commit -m x -- .dev/potential' -Expansion "C .dev/potential/a.md`0" -Staged "M`0src/app.ps1`0"

            # Assert
            $result.Allowed | Should -BeTrue -Because $result.DenySuffix
        }

        It 'gives STAGED_INDEX_UNREADABLE for <Name>' -ForEach @(
            @{ Name = 'a failed staged-index read'; StagedExit = 128; Throws = $false; ExpansionExit = 0 }
            @{ Name = 'a timed-out staged-index read'; StagedExit = 124; Throws = $false; ExpansionExit = 0 }
            @{ Name = 'a throwing staged-index seam'; StagedExit = 0; Throws = $true; ExpansionExit = 0 }
            @{ Name = 'a timed-out expansion read'; StagedExit = 0; Throws = $false; ExpansionExit = 124 }
        ) {
            # Act
            $result = Invoke-RecordsLegFunction -Command 'git add -- .dev/potential' -Expansion "? .dev/potential/a.md`0" -StagedExit $StagedExit -StagedThrows:$Throws -ExpansionExit $ExpansionExit

            # Assert
            $result.Allowed | Should -BeFalse
            $result.DenySuffix | Should -BeLike ' Records-only leg not applied: RECORDS_ONLY_STAGED_INDEX_UNREADABLE: *'
        }

        It 'gives FOLDER_UNRESOLVED for <Name> without throwing' -ForEach @(
            @{ Name = 'a failed ls-tree read'; TreeExit = 128; ListingThrows = $false }
            @{ Name = 'a throwing listing seam'; TreeExit = 0; ListingThrows = $true }
        ) {
            # Act
            $result = Invoke-RecordsLegFunction -Command "git add -- $($script:F)/notes.md" -Expansion "C $($script:F)/notes.md`0" -Tree "$($script:F)`n" -TreeExit $TreeExit -ListingThrows:$ListingThrows

            # Assert
            $result.Allowed | Should -BeFalse
            $result.DenySuffix | Should -BeLike ' Records-only leg not applied: RECORDS_ONLY_FOLDER_UNRESOLVED: *'
        }

        It 'gives FOLDER_OPEN for a follow-up in a folder a live checkpoint holds' {
            # Act
            $result = Invoke-RecordsLegFunction -Command "git add -- $($script:F)/notes.md" -Expansion "C $($script:F)/notes.md`0" -Tree "$($script:F)`n" -LiveCheckpointText ('{"feature-folder":"' + $script:F + '","next_step":"S5_atomic_execution"}')

            # Assert
            $result.DenySuffix | Should -BeLike ' Records-only leg not applied: RECORDS_ONLY_FOLDER_OPEN: *'
        }

        It 'gives COMMAND_NOT_MODELLED for <Command>' -ForEach @(
            @{ Command = 'git commit -a -m x -- .dev/potential/a.md' }
            @{ Command = 'git commit --all -m x -- .dev/potential/a.md' }
            @{ Command = 'git commit --amend -m x -- .dev/potential/a.md' }
            @{ Command = 'git add -A .dev/potential' }
            @{ Command = 'git add . .dev/potential/a.md' }
        ) {
            # Act
            $result = Invoke-RecordsLegFunction -Command $Command -Expansion "? .dev/potential/a.md`0"

            # Assert
            $result.Allowed | Should -BeFalse
            $result.DenySuffix | Should -BeLike ' Records-only leg not applied: RECORDS_ONLY_COMMAND_NOT_MODELLED: *'
        }

        It 'is not applicable when a checkpoint exists at the root' {
            # Act
            $result = Invoke-RecordsLegFunction -Command 'git add -- .dev/potential' -Expansion "? .dev/potential/a.md`0" -CheckpointText '{}'

            # Assert
            $result.Allowed | Should -BeFalse
            $result.DenySuffix | Should -BeExactly ''
        }

        It 'is not applicable for a code path, with no suffix' {
            # Act
            $result = Invoke-RecordsLegFunction -Command 'git add -- src/app.ps1'

            # Assert
            $result.Allowed | Should -BeFalse
            $result.DenySuffix | Should -BeExactly ''
        }

        It '<Outcome> the receipt Write with a <Kind> diff' -ForEach @(
            @{ Kind = 'records-only'; Outcome = 'allows'; Diff = "A`0.dev/potential/a.md`0"; Allowed = $true }
            @{ Kind = 'mixed'; Outcome = 'denies'; Diff = "A`0.dev/potential/a.md`0M`0src/app.ps1`0"; Allowed = $false }
            @{ Kind = 'empty'; Outcome = 'denies'; Diff = ''; Allowed = $false }
        ) {
            # Act
            $result = Invoke-RecordsLegFunction -FilePath '/synthetic-worktrees/records-item/artifacts/pr_body_1296.receipt.json' -BranchDiff $Diff

            # Assert
            $result.Allowed | Should -Be $Allowed -Because $result.DenySuffix
        }

        It 'ignores a receipt path beneath another directory of the root' {
            # Act
            $result = Invoke-RecordsLegFunction -FilePath '/synthetic-worktrees/records-item/docs/artifacts/pr_body_1296.receipt.json' -BranchDiff "A`0.dev/potential/a.md`0"

            # Assert
            $result.Allowed | Should -BeFalse
            $result.DenySuffix | Should -BeExactly ''
        }
    }

    Context 'gate-level rows with the leg wired in (issue #1296)' {
        BeforeAll {
            $script:Folder = '.dev/active/1296-records-only-changes-blocked-by-gates'
            # A completed/ folder is finished by D-1296-5 condition 1, and, unlike active/, it is not an issue #539 exempt tree, so these rows reach the leg.
            $script:Done = '.dev/completed/2026-11-01-closed-item-1200'
            $script:BaseDeny = 'PREIMPLEMENTATION_GATE_BLOCKED: Implementation operations require artifacts/orchestration/orchestrator-state.json to contain issue number, feature folder, route metadata, lifecycle readiness, and checkpoint state before implementation begins.'
            $script:OtherListing = "worktree /synthetic-worktrees/records-item`nHEAD 1`n`nworktree /synthetic-worktrees/other-item`nHEAD 2`n"
        }

        It 'keeps the base deny text with no records suffix for a code-path commit' {
            # Act
            $decision = Get-RecordsLegGateDecision -Command 'git -C /synthetic-worktrees/records-item commit -m x -- src/app.ps1'

            # Assert
            $decision.hookSpecificOutput.permissionDecision | Should -Be 'deny'
            $decision.hookSpecificOutput.permissionDecisionReason | Should -BeExactly $script:BaseDeny
        }

        It 'appends the records suffix after the base text for a records-shaped non-record change' {
            # Arrange: the directory operand expands to a script under the intake root.
            Set-RecordsLegGitFact -Expansion "? .dev/potential/a.md$($script:Nul)? .dev/potential/run.ps1$($script:Nul)"

            # Act
            $reason = [string](Get-RecordsLegGateDecision -Command 'git -C /synthetic-worktrees/records-item add -- .dev/potential').hookSpecificOutput.permissionDecisionReason

            # Assert
            $reason | Should -BeLike "$($script:BaseDeny) Records-only leg not applied: RECORDS_ONLY_PATH_NOT_RECORD: *run.ps1*"
        }

        It 'keeps the decision and text when a checkpoint exists at the root' {
            # Arrange: a checkpoint that is not ready.
            Mock Read-OrchestrationGateCheckpoint { [pscustomobject]@{ Resolved = $true; Raw = '{"issue_number":1296}'; Path = '/synthetic-worktrees/records-item/artifacts/orchestration/orchestrator-state.json'; DenyReason = $null } }
            Mock Get-CheckpointContent -ParameterFilter { $Path -ceq '/synthetic-worktrees/records-item/artifacts/orchestration/orchestrator-state.json' } -MockWith { '{"issue_number":1296}' }
            Set-RecordsLegGitFact -Expansion "? .dev/potential/a.md$($script:Nul)"

            # Act
            $decision = Get-RecordsLegGateDecision -Command 'git -C /synthetic-worktrees/records-item add -- .dev/potential'

            # Assert
            $decision.hookSpecificOutput.permissionDecision | Should -Be 'deny'
            $decision.hookSpecificOutput.permissionDecisionReason | Should -BeExactly $script:BaseDeny
        }

        It 'admits an AC-6 follow-up for <Name>' -ForEach @(
            @{ Name = 'git add'; Command = 'git -C /synthetic-worktrees/records-item add -- .dev/completed/2026-11-01-closed-item-1200/evidence/other/note.md'; Staged = '' }
            @{ Name = 'git commit'; Command = 'git -C /synthetic-worktrees/records-item commit -m x -- .dev/completed/2026-11-01-closed-item-1200/notes.md'; Staged = 'M' }
        ) {
            # Arrange: the folder lies under completed/ and no live checkpoint holds it.
            $path = if ($Staged) { "$($script:Done)/notes.md" } else { "$($script:Done)/evidence/other/note.md" }
            $tag = if ($Staged) { 'C' } else { '?' }
            Set-RecordsLegGitFact -Expansion "$tag $path$($script:Nul)"

            # Act
            $decision = Get-RecordsLegGateDecision -Command $Command

            # Assert
            $decision.hookSpecificOutput.permissionDecision | Should -Be 'allow' -Because "reason: $($decision.hookSpecificOutput.permissionDecisionReason)"
        }

        It 'admits the receipt Write whose diff is a follow-up in a finished folder' {
            # Arrange
            Set-RecordsLegGitFact -BranchDiff "A$($script:Nul)$($script:Folder)/evidence/other/note.md$($script:Nul)" -MainFolder "$($script:Folder)`n"

            # Act
            $decision = Get-RecordsLegGateDecision -FilePath '/synthetic-worktrees/records-item/artifacts/pr_body_1296.receipt.json'

            # Assert
            $decision.hookSpecificOutput.permissionDecision | Should -Be 'allow' -Because "reason: $($decision.hookSpecificOutput.permissionDecisionReason)"
        }

        It 'denies an AC-7 follow-up in a folder an open live checkpoint holds' {
            # Arrange
            $listing = [pscustomobject]@{ ExitCode = 0; Output = $script:OtherListing }
            Set-RecordsLegGitFact -Expansion "? $($script:Done)/evidence/other/note.md$($script:Nul)"
            Mock Invoke-DocsOnlyGitExe -ParameterFilter { $GitArgs[0] -ceq 'worktree' } -MockWith ({ $listing }.GetNewClosure())
            $open = '{"feature-folder":"' + $script:Done + '","next_step":"S5_atomic_execution"}'
            Mock Get-CheckpointContent -ParameterFilter { $Path -ceq '/synthetic-worktrees/other-item/artifacts/orchestration/orchestrator-state.json' } -MockWith ({ $open }.GetNewClosure())

            # Act
            $reason = [string](Get-RecordsLegGateDecision -Command "git -C /synthetic-worktrees/records-item add -- $($script:Done)/evidence/other/note.md").hookSpecificOutput.permissionDecisionReason

            # Assert
            $reason | Should -BeLike "$($script:BaseDeny) Records-only leg not applied: RECORDS_ONLY_FOLDER_OPEN: *"
        }
    }

    Context 'checkpoint read adapter (issue #1296)' {
        BeforeAll {
            $script:AdapterPath = '/synthetic-worktrees/records-item/artifacts/orchestration/orchestrator-state.json'
            $script:AdapterOtherPath = '/synthetic-worktrees/other-item/artifacts/orchestration/orchestrator-state.json'
            $script:AdapterBaseDeny = 'PREIMPLEMENTATION_GATE_BLOCKED: Implementation operations require artifacts/orchestration/orchestrator-state.json to contain issue number, feature folder, route metadata, lifecycle readiness, and checkpoint state before implementation begins.'
        }

        It 'returns <Expected> from the adapter for <Name>' -ForEach @(
            @{ Name = 'a missing file'; Seam = ''; Exists = $false; Expected = $null }
            @{ Name = 'existing text'; Seam = '{"issue_number":1296}'; Exists = $true; Expected = '{"issue_number":1296}' }
            @{ Name = 'a null seam result'; Seam = $null; Exists = $false; Expected = '' }
            @{ Name = 'an empty existing file'; Seam = ''; Exists = $true; Expected = '' }
        ) {
            # Arrange
            $seam = $Seam
            $exists = $Exists
            Mock Get-CheckpointContent -MockWith ({ $seam }.GetNewClosure())
            Mock Test-Path -ParameterFilter { $LiteralPath -ceq '/synthetic-worktrees/records-item/artifacts/orchestration/orchestrator-state.json' } -MockWith ({ $exists }.GetNewClosure())

            # Act
            $text = Get-OrchestrationRecordsOnlyCheckpointText -Path $script:AdapterPath

            # Assert: an absent file is $null; every other empty result is text, which counts as a checkpoint.
            if ($null -eq $Expected) { $null -eq $text | Should -BeTrue } else { $text | Should -BeExactly $Expected }
            Should -Invoke Get-CheckpointContent -Times 1 -Exactly -ParameterFilter { $Path -ceq '/synthetic-worktrees/records-item/artifacts/orchestration/orchestrator-state.json' }
        }

        It 'propagates a throwing checkpoint seam from the adapter' {
            # Arrange
            Mock Get-CheckpointContent { throw 'synthetic read error' }

            # Act / Assert
            { Get-OrchestrationRecordsOnlyCheckpointText -Path $script:AdapterPath } | Should -Throw '*synthetic read error*'
        }

        It 'rejects a checkpoint path that is not absolute' {
            # Act / Assert: the seam validates its path, so a relative path never reads the process directory.
            { Get-OrchestrationRecordsOnlyCheckpointText -Path 'artifacts/orchestration/orchestrator-state.json' } | Should -Throw
        }

        It 'declines with the base text and no records suffix when the root checkpoint read throws' {
            # Arrange
            Mock Get-CheckpointContent { throw 'synthetic read error' }
            Set-RecordsLegGitFact -Expansion "? .dev/potential/a.md$($script:Nul)"

            # Act
            $decision = Get-RecordsLegGateDecision -Command 'git -C /synthetic-worktrees/records-item add -- .dev/potential'

            # Assert
            $decision.hookSpecificOutput.permissionDecision | Should -Be 'deny'
            $decision.hookSpecificOutput.permissionDecisionReason | Should -BeExactly $script:AdapterBaseDeny
        }

        It 'gives FOLDER_UNRESOLVED when the checkpoint read of another live worktree throws' {
            # Arrange: the touched folder is finished, and the other worktree's checkpoint cannot be read.
            $note = '.dev/completed/2026-11-01-closed-item-1200/evidence/other/note.md'
            $listing = [pscustomobject]@{ ExitCode = 0; Output = "worktree /synthetic-worktrees/records-item`nHEAD 1`n`nworktree /synthetic-worktrees/other-item`nHEAD 2`n" }
            Set-RecordsLegGitFact -Expansion "? $note$($script:Nul)"
            Mock Invoke-DocsOnlyGitExe -ParameterFilter { $GitArgs[0] -ceq 'worktree' } -MockWith ({ $listing }.GetNewClosure())
            Mock Get-CheckpointContent -ParameterFilter { $Path -ceq '/synthetic-worktrees/other-item/artifacts/orchestration/orchestrator-state.json' } -MockWith { throw 'synthetic read error' }

            # Act
            $reason = [string](Get-RecordsLegGateDecision -Command "git -C /synthetic-worktrees/records-item add -- $note").hookSpecificOutput.permissionDecisionReason

            # Assert
            $reason | Should -BeLike "$($script:AdapterBaseDeny) Records-only leg not applied: RECORDS_ONLY_FOLDER_UNRESOLVED: *"
            Should -Invoke Get-CheckpointContent -Times 1 -Exactly -ParameterFilter { $Path -ceq $script:AdapterOtherPath }
        }
    }
}
