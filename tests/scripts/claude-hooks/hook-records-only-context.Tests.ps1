#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }
<#
.SYNOPSIS
    Function-level rows for the shared records-only classifier (issue #1296).

.DESCRIPTION
    Runs every row against both root copies of hook-records-only-context.ps1 (.claude/hooks/ and
    .codex/hooks/). The file is pure, so the rows pass entries, folder sets, checkpoint texts, and
    git outputs as arguments; Get-RecordsOnlyFolderDecision rows inject scriptblock readers. No row
    creates a file, reads a worktree, or starts a process.
#>

Describe 'hook-records-only-context.ps1 (<Copy>)' -ForEach @(
    @{ Copy = '.claude/hooks/hook-records-only-context.ps1' }
    @{ Copy = '.codex/hooks/hook-records-only-context.ps1' }
) {
    BeforeAll {
        $script:RepoRoot = (Resolve-Path "$PSScriptRoot/../../..").Path
        Import-Module (Join-Path $script:RepoRoot '.claude/lib/development-docs/DevelopmentDocsRoot.psm1') -Force
        . (Join-Path $script:RepoRoot $Copy)
        $script:F = '.dev/active/1296-records-only-changes-blocked-by-gates'
        $script:Done = '.dev/completed/2026-11-01-closed-item-1200'

        function ConvertTo-RecordsEntry {
            param([string] $Status, [string] $Path)
            return [pscustomobject]@{ Status = $Status; Path = $Path }
        }

        function Get-RecordsDecision {
            param([object[]] $Entry, [string[]] $Main = @(), [string[]] $Open = @())
            return Get-RecordsOnlyChangeDecision -Entry $Entry -MainFolderSet $Main -OpenFolderSet $Open
        }
    }

    AfterAll {
        Remove-Module DevelopmentDocsRoot -ErrorAction SilentlyContinue
    }

    Context 'path classes' {
        It 'admits <Path> as <Class>' -ForEach @(
            @{ Path = '.dev/potential/2026-12-10-intake.md'; Class = 'Intake' }
            @{ Path = 'docs/features/potential/promoted/2026-12-09-intake.md'; Class = 'Intake' }
            @{ Path = '.dev/active/1296-records-only-changes-blocked-by-gates/issue.md'; Class = 'NewFolderCandidate' }
            @{ Path = '.dev/active/1296-records-only-changes-blocked-by-gates/evidence/other/note.log'; Class = 'FolderFollowUpCandidate' }
            @{ Path = 'docs/features/completed/2026-11-01-closed-item-1200/notes.txt'; Class = 'FolderFollowUpCandidate' }
            @{ Path = '.claude/agent-memory/atomic-executor/note.md'; Class = 'Memory' }
            @{ Path = 'docs/research/2026-12-10-survey.md'; Class = 'Research' }
            @{ Path = '.dev/research/topic/survey.md'; Class = 'Research' }
        ) {
            # Act
            $class = Get-RecordsOnlyPathClass -Path $Path

            # Assert
            $class | Should -BeExactly $Class
        }

        It 'refuses <Path> with PATH_NOT_RECORD' -ForEach @(
            @{ Path = '.dev/templates/spec.md' }
            @{ Path = '.dev/potential/template.md' }
            @{ Path = 'docs/features/potential/template.md' }
            @{ Path = '.dev/epics/2026-12-01-epic/epic-kickoff.md' }
            @{ Path = '.dev/parallel/2026-12-01-run/manifest.md' }
            @{ Path = '.dev/archive/2026-01-01-old-1/spec.md' }
            @{ Path = '.claude/hooks/hook-records-only-context.ps1' }
            @{ Path = 'tests/scripts/claude-hooks/a.Tests.ps1' }
            @{ Path = 'config/test-execution-policy.json' }
            @{ Path = '.github/workflows/ci.yml' }
            @{ Path = 'scripts/powershell/Tool.ps1' }
            @{ Path = '.dev/backlog.md' }
        ) {
            # Act
            $decision = Get-RecordsDecision -Entry @(ConvertTo-RecordsEntry -Status 'A' -Path $Path)

            # Assert
            $decision.Allowed | Should -BeFalse
            $decision.Code | Should -BeExactly 'PATH_NOT_RECORD'
        }

        It 'refuses a mixed set of an intake record and a code path' {
            # Arrange
            $entries = @((ConvertTo-RecordsEntry -Status 'A' -Path '.dev/potential/a.md'), (ConvertTo-RecordsEntry -Status 'M' -Path 'src/app.py'))

            # Act
            $decision = Get-RecordsDecision -Entry $entries

            # Assert
            $decision.Code | Should -BeExactly 'PATH_NOT_RECORD'
            $decision.Detail | Should -BeLike '*src/app.py*'
        }
    }

    Context 'plain-path rule' {
        It 'refuses the non-plain path <Path> (<CaseLabel>)' -ForEach @(
            @{ Path = '.dev\potential\a.md'; CaseLabel = 'backslash separators' }
            @{ Path = '.dev/potential/*.md'; CaseLabel = 'star wildcard' }
            @{ Path = '.dev/potential/a?.md'; CaseLabel = 'question-mark wildcard' }
            @{ Path = '.dev/potential/[a].md'; CaseLabel = 'bracket wildcard' }
            @{ Path = '.dev/potential/./a.md'; CaseLabel = 'dot segment' }
            @{ Path = '.dev/potential/../active/a.md'; CaseLabel = 'parent segment' }
            @{ Path = '/.dev/potential/a.md'; CaseLabel = 'rooted path' }
            @{ Path = '.DEV/potential/a.md'; CaseLabel = 'case-variant root' }
            @{ Path = '.dev/Potential/a.md'; CaseLabel = 'case-variant area' }
        ) {
            # Act
            $class = Get-RecordsOnlyPathClass -Path $Path
            $decision = Get-RecordsDecision -Entry @(ConvertTo-RecordsEntry -Status 'A' -Path $Path)

            # Assert
            $class | Should -BeNullOrEmpty
            $decision.Code | Should -BeExactly 'PATH_NOT_RECORD'
        }

        It 'Test-RecordsOnlyPlainPath separates plain from non-plain paths' {
            # Act / Assert
            Test-RecordsOnlyPlainPath -Path '.dev/potential/a.md' | Should -BeTrue
            Test-RecordsOnlyPlainPath -Path 'C:/repo/.dev/potential/a.md' | Should -BeFalse
            Test-RecordsOnlyPlainPath -Path '.dev//potential/a.md' | Should -BeFalse
            Test-RecordsOnlyPlainPath -Path '' | Should -BeFalse
        }
    }

    Context 'extensions' {
        It 'refuses the extension of <Path>' -ForEach @(
            @{ Path = '.dev/potential/a.txt' }
            @{ Path = '.dev/research/a.json' }
            @{ Path = '.dev/completed/2026-11-01-closed-item-1200/evidence/run.ps1' }
            @{ Path = '.dev/completed/2026-11-01-closed-item-1200/notes.yaml' }
        ) {
            # Act
            $decision = Get-RecordsDecision -Entry @(ConvertTo-RecordsEntry -Status 'A' -Path $Path)

            # Assert
            $decision.Code | Should -BeExactly 'PATH_NOT_RECORD'
        }

        It 'admits the follow-up extension <Extension> in a finished folder' -ForEach @(
            @{ Extension = '.md' }; @{ Extension = '.txt' }; @{ Extension = '.log' }; @{ Extension = '.json' }; @{ Extension = '.xml' }
        ) {
            # Act
            $decision = Get-RecordsDecision -Entry @(ConvertTo-RecordsEntry -Status 'A' -Path "$($script:Done)/evidence/other/note$Extension")

            # Assert
            $decision.Allowed | Should -BeTrue
        }
    }

    Context 'R2 new folders' {
        It 'admits a new issue-numbered folder absent from origin/main' {
            # Act
            $decision = Get-RecordsDecision -Entry @(ConvertTo-RecordsEntry -Status 'A' -Path "$($script:F)/issue.md")

            # Assert
            $decision.Allowed | Should -BeTrue
        }

        It 'refuses <Name>' -ForEach @(
            @{ Name = 'a file nested below a new folder'; Status = 'A'; Path = '.dev/active/1296-records-only-changes-blocked-by-gates/evidence/note.md' }
            @{ Name = 'an M entry of an R2 file'; Status = 'M'; Path = '.dev/active/1296-records-only-changes-blocked-by-gates/issue.md' }
            @{ Name = 'a new folder without an issue number'; Status = 'A'; Path = '.dev/active/notes/issue.md' }
        ) {
            # Act
            $decision = Get-RecordsDecision -Entry @(ConvertTo-RecordsEntry -Status $Status -Path $Path)

            # Assert
            $decision.Allowed | Should -BeFalse
            $decision.Code | Should -BeExactly 'PATH_NOT_RECORD'
        }

        It 'resolves the <Format> folder name <Folder>' -ForEach @(
            @{ Format = 'issue-first'; Folder = '.dev/active/1296-records-only-changes-blocked-by-gates' }
            @{ Format = 'date-first'; Folder = 'docs/features/active/2026-12-10-records-only-gates-1296' }
        ) {
            # Act
            $decision = Get-RecordsDecision -Entry @(ConvertTo-RecordsEntry -Status 'A' -Path "$Folder/spec.md")

            # Assert
            $decision.Allowed | Should -BeTrue
        }

        It 'judges an R2-shaped add into a folder already on origin/main as a follow-up, so an open checkpoint declines it' {
            # Act
            $decision = Get-RecordsDecision -Entry @(ConvertTo-RecordsEntry -Status 'A' -Path "$($script:F)/issue.md") -Main @($script:F) -Open @($script:F)

            # Assert
            $decision.Allowed | Should -BeFalse
            $decision.Code | Should -BeExactly 'FOLDER_OPEN'
        }
    }

    Context 'R4 agent memory' {
        It 'gives the bare memory root a $null class' {
            # Act / Assert
            Get-RecordsOnlyPathClass -Path '.claude/agent-memory/' | Should -BeNullOrEmpty
            Get-RecordsOnlyPathClass -Path '.claude/agent-memory' | Should -BeNullOrEmpty
        }

        It 'admits add, modify, and delete of a memory file' {
            # Arrange
            $entries = @('A', 'M', 'D') | ForEach-Object { ConvertTo-RecordsEntry -Status $_ -Path ".claude/agent-memory/x/$_.md" }

            # Act / Assert
            (Get-RecordsDecision -Entry $entries).Allowed | Should -BeTrue
        }
    }

    Context 'statuses' {
        It 'gives <Expected> for <Name>' -ForEach @(
            @{ Name = 'an R3 delete outside evidence/'; Status = 'D'; Rest = 'notes.md'; Expected = 'PATH_NOT_RECORD' }
            @{ Name = 'an R3 spec.md edit'; Status = 'M'; Rest = 'spec.md'; Expected = 'PATH_NOT_RECORD' }
            @{ Name = 'an R3 plan edit'; Status = 'M'; Rest = 'plan.2026-12-10T10-42.md'; Expected = 'PATH_NOT_RECORD' }
            @{ Name = 'an R3 remediation plan add'; Status = 'A'; Rest = 'remediation-plan.2026-12-10T10-42.md'; Expected = 'PATH_NOT_RECORD' }
            @{ Name = 'an evidence modify'; Status = 'M'; Rest = 'evidence/baseline/a.md'; Expected = 'EVIDENCE_NOT_APPEND' }
            @{ Name = 'an evidence delete'; Status = 'D'; Rest = 'evidence/baseline/a.md'; Expected = 'EVIDENCE_NOT_APPEND' }
        ) {
            # Act
            $decision = Get-RecordsDecision -Entry @(ConvertTo-RecordsEntry -Status $Status -Path "$($script:F)/$Rest") -Main @($script:F)

            # Assert
            $decision.Allowed | Should -BeFalse
            $decision.Code | Should -BeExactly $Expected
        }

        It 'refuses an R5 delete' {
            # Act / Assert
            (Get-RecordsDecision -Entry @(ConvertTo-RecordsEntry -Status 'D' -Path '.dev/research/a.md')).Code | Should -BeExactly 'PATH_NOT_RECORD'
        }

        It 'refuses a status letter outside A, M, and D' {
            # Act / Assert
            (Get-RecordsDecision -Entry @(ConvertTo-RecordsEntry -Status 'T' -Path '.dev/potential/a.md')).Code | Should -BeExactly 'PATH_NOT_RECORD'
        }

        It 'admits an R3 notes modify in a finished folder on origin/main' {
            # Act / Assert
            (Get-RecordsDecision -Entry @(ConvertTo-RecordsEntry -Status 'M' -Path "$($script:F)/notes.md") -Main @($script:F)).Allowed | Should -BeTrue
        }

        It 'gives STAGED_INDEX_EMPTY for an empty change' {
            # Act / Assert
            (Get-RecordsDecision -Entry @()).Code | Should -BeExactly 'STAGED_INDEX_EMPTY'
        }
    }

    Context 'folders' {
        It 'declines an R3 follow-up under active/ whose folder is absent from origin/main' {
            # Act
            $decision = Get-RecordsDecision -Entry @(ConvertTo-RecordsEntry -Status 'A' -Path "$($script:F)/evidence/other/a.md")

            # Assert
            $decision.Allowed | Should -BeFalse
            $decision.Code | Should -BeExactly 'PATH_NOT_RECORD'
        }

        It 'admits a completed/ follow-up absent from origin/main and held by no open checkpoint' {
            # Act / Assert
            (Get-RecordsDecision -Entry @(ConvertTo-RecordsEntry -Status 'A' -Path "$($script:Done)/evidence/other/a.md")).Allowed | Should -BeTrue
        }

        It 'gives FOLDER_OPEN for a follow-up in an open folder' {
            # Act / Assert
            (Get-RecordsDecision -Entry @(ConvertTo-RecordsEntry -Status 'A' -Path "$($script:Done)/notes.md") -Open @($script:Done)).Code | Should -BeExactly 'FOLDER_OPEN'
        }

        It 'allows <Count> folders and gives <Expected> above the limit' -ForEach @(
            @{ Count = 16; Expected = $true }
            @{ Count = 17; Expected = $false }
        ) {
            # Arrange
            $entries = 1..$Count | ForEach-Object { ConvertTo-RecordsEntry -Status 'A' -Path ('.dev/active/{0:D4}-batch-item/issue.md' -f ($_ + 1000)) }

            # Act
            $decision = Get-RecordsDecision -Entry $entries

            # Assert
            $decision.Allowed | Should -Be $Expected
            if (-not $Expected) { $decision.Code | Should -BeExactly 'FOLDER_LIMIT' }
        }
    }

    Context 'Test-RecordsOnlyFolderOpen' {
        It 'returns open for <Name>' -ForEach @(
            @{ Name = 'an open item checkpoint'; Text = '{"feature-folder":".dev/active/1296-records-only-changes-blocked-by-gates","next_step":"S5_atomic_execution","completed_steps":["S4_preflight"]}' }
            @{ Name = 'an item checkpoint in the other root form'; Text = '{"feature-folder":"docs/features/active/1296-records-only-changes-blocked-by-gates","next_step":"S5_atomic_execution"}' }
            @{ Name = 'an open epic checkpoint'; Text = '{"features":[{"feature_folder":"docs/features/active/1296-records-only-changes-blocked-by-gates","merge_status":"pending"}]}' }
            @{ Name = 'an open parallel checkpoint'; Text = '{"items":[{"feature_folder":".dev/active/1296-records-only-changes-blocked-by-gates","merge_status":"pr_open"}]}' }
            @{ Name = 'unparseable text'; Text = '{"feature-folder":' }
            @{ Name = 'a JSON array'; Text = '[1,2]' }
        ) {
            # Act / Assert
            Test-RecordsOnlyFolderOpen -CheckpointText $Text -FeatureFolder $script:F | Should -BeTrue
        }

        It 'returns open for a docs/features folder named by a .dev item checkpoint' {
            # Act / Assert
            Test-RecordsOnlyFolderOpen -CheckpointText '{"feature-folder":".dev/active/1296-records-only-changes-blocked-by-gates","next_step":"S6"}' -FeatureFolder 'docs/features/active/1296-records-only-changes-blocked-by-gates' | Should -BeTrue
        }

        It 'returns closed for <Name>' -ForEach @(
            @{ Name = 'next_step complete'; Text = '{"feature-folder":".dev/active/1296-records-only-changes-blocked-by-gates","next_step":"complete"}' }
            @{ Name = 'S12_complete in completed_steps'; Text = '{"feature-folder":".dev/active/1296-records-only-changes-blocked-by-gates","next_step":"S12","completed_steps":["S11","S12_complete"]}' }
            @{ Name = 'a 40-character merge commit'; Text = '{"feature-folder":".dev/active/1296-records-only-changes-blocked-by-gates","next_step":"S12","pr_merge":{"merge_commit_sha":"0123456789abcdef0123456789abcdef01234567"}}' }
            @{ Name = 'a 64-character merge commit'; Text = '{"feature-folder":".dev/active/1296-records-only-changes-blocked-by-gates","next_step":"S12","pr_merge":{"merge_commit_sha":"0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef"}}' }
            @{ Name = 'an epic entry merged'; Text = '{"features":[{"feature_folder":".dev/active/1296-records-only-changes-blocked-by-gates","merge_status":"merged"}]}' }
            @{ Name = 'an epic entry worktree_removed'; Text = '{"features":[{"feature_folder":".dev/active/1296-records-only-changes-blocked-by-gates","merge_status":"worktree_removed"}]}' }
            @{ Name = 'a parallel entry merged'; Text = '{"items":[{"feature_folder":".dev/active/1296-records-only-changes-blocked-by-gates","merge_status":"merged"}]}' }
            @{ Name = 'a parallel entry worktree_removed'; Text = '{"items":[{"feature_folder":".dev/active/1296-records-only-changes-blocked-by-gates","merge_status":"worktree_removed"}]}' }
            @{ Name = 'an item checkpoint for another folder'; Text = '{"feature-folder":".dev/active/1300-other","next_step":"S5"}' }
        ) {
            # Act / Assert
            Test-RecordsOnlyFolderOpen -CheckpointText $Text -FeatureFolder $script:F | Should -BeFalse
        }

        It 'keeps an uppercase merge commit open' {
            # Act / Assert
            Test-RecordsOnlyFolderOpen -CheckpointText '{"feature-folder":".dev/active/1296-records-only-changes-blocked-by-gates","pr_merge":{"merge_commit_sha":"0123456789ABCDEF0123456789ABCDEF01234567"}}' -FeatureFolder $script:F | Should -BeTrue
        }
    }

    Context 'parsers' {
        It 'parses NUL-separated name-status output' {
            # Act
            $entries = ConvertFrom-RecordsOnlyNameStatus -Text "A`0.dev/potential/a.md`0M`0.dev/research/b.md`0"

            # Assert
            @($entries).Count | Should -Be 2
            $entries[1].Status | Should -BeExactly 'M'
            $entries[1].Path | Should -BeExactly '.dev/research/b.md'
        }

        It 'returns an empty list for empty name-status output and $null for <Name>' -ForEach @(
            @{ Name = 'a missing terminator'; Text = "A`0.dev/potential/a.md" }
            @{ Name = 'an odd token count'; Text = "A`0" }
            @{ Name = 'a two-letter status'; Text = "AM`0.dev/potential/a.md`0" }
        ) {
            # Act
            $empty = ConvertFrom-RecordsOnlyNameStatus -Text ''
            $invalid = ConvertFrom-RecordsOnlyNameStatus -Text $Text

            # Assert
            $null -eq $empty | Should -BeFalse
            $empty.Count | Should -Be 0
            $null -eq $invalid | Should -BeTrue
        }

        It 'maps the ls-files tags ? to A, C to M, and R to D' {
            # Act
            $entries = ConvertFrom-RecordsOnlyTaggedFileList -Text "? .dev/potential/a.md`0C .dev/potential/b.md`0R .dev/potential/c.md`0"

            # Assert
            ($entries | ForEach-Object { "$($_.Status) $($_.Path)" }) -join '|' | Should -BeExactly 'A .dev/potential/a.md|M .dev/potential/b.md|D .dev/potential/c.md'
        }

        It 'yields one D entry for a path reported both modified and deleted' {
            # Act
            $entries = @(ConvertFrom-RecordsOnlyTaggedFileList -Text "C .dev/potential/b.md`0R .dev/potential/b.md`0")

            # Assert
            $entries.Count | Should -Be 1
            $entries[0].Status | Should -BeExactly 'D'
        }

        It 'returns $null for an unknown ls-files tag or a missing terminator' {
            # Act
            $unknownTag = ConvertFrom-RecordsOnlyTaggedFileList -Text "H .dev/potential/a.md`0"
            $unterminated = ConvertFrom-RecordsOnlyTaggedFileList -Text '? .dev/potential/a.md'
            $empty = ConvertFrom-RecordsOnlyTaggedFileList -Text ''

            # Assert
            $null -eq $unknownTag | Should -BeTrue
            $null -eq $unterminated | Should -BeTrue
            $null -eq $empty | Should -BeFalse
            $empty.Count | Should -Be 0
        }

        It 'drops a prunable worktree registration' {
            # Arrange
            $listing = "worktree /w/main`nHEAD 1`nbranch refs/heads/main`n`nworktree /w/gone`nHEAD 2`nprunable gitdir file points to non-existent location`n`nworktree /w/live`nHEAD 3`ndetached`n"

            # Act
            $roots = ConvertFrom-RecordsOnlyWorktreeList -Text $listing

            # Assert
            $roots -join '|' | Should -BeExactly '/w/main|/w/live'
        }
    }

    Context 'Get-RecordsOnlyFolderDecision' {
        BeforeAll {
            $script:Calls = [System.Collections.Generic.List[string]]::new()
            $script:Listing = { param([string] $Root) [void]$Root; [pscustomobject]@{ ExitCode = 0; Output = "worktree /w/item`nHEAD 1`n`nworktree /w/other`nHEAD 2`n" } }
        }

        BeforeEach {
            $script:Calls.Clear()
        }

        It 'reads origin/main once and allows a follow-up held by no open checkpoint' {
            # Arrange
            $calls = $script:Calls
            $git = { param([string] $Root, [string[]] $GitArgs) [void]$Root; $calls.Add($GitArgs -join ' '); [pscustomobject]@{ ExitCode = 0; Output = ".dev/active/1296-records-only-changes-blocked-by-gates`n" } }.GetNewClosure()

            # Act
            $decision = Get-RecordsOnlyFolderDecision -Entry @(ConvertTo-RecordsEntry -Status 'A' -Path "$($script:F)/notes.md") -WorktreeRoot '/w/item' -GitInvoker $git -WorktreeListReader $script:Listing -CheckpointTextReader { param([string] $Path) [void]$Path; $null }

            # Assert
            $decision.Allowed | Should -BeTrue
            $calls -join '|' | Should -BeExactly "ls-tree -d --name-only refs/remotes/origin/main -- $($script:F)"
        }

        It 'gives FOLDER_OPEN when a live checkpoint holds the folder' {
            # Arrange
            $git = { param([string] $Root, [string[]] $GitArgs) [void]$Root; [void]$GitArgs; [pscustomobject]@{ ExitCode = 0; Output = '.dev/active/1296-records-only-changes-blocked-by-gates' } }
            $text = { param([string] $Path) if ($Path -ceq '/w/other/artifacts/orchestration/orchestrator-state.json') { '{"feature-folder":".dev/active/1296-records-only-changes-blocked-by-gates","next_step":"S5"}' } }

            # Act
            $decision = Get-RecordsOnlyFolderDecision -Entry @(ConvertTo-RecordsEntry -Status 'A' -Path "$($script:F)/notes.md") -WorktreeRoot '/w/item' -GitInvoker $git -WorktreeListReader $script:Listing -CheckpointTextReader $text

            # Assert
            $decision.Code | Should -BeExactly 'FOLDER_OPEN'
        }

        It 'gives FOLDER_UNRESOLVED for <Name>' -ForEach @(
            @{ Name = 'a failed ls-tree read'; GitExit = 128; ListThrows = $false; ListExit = 0 }
            @{ Name = 'a timed-out ls-tree read'; GitExit = 124; ListThrows = $false; ListExit = 0 }
            @{ Name = 'a failed listing read'; GitExit = 0; ListThrows = $false; ListExit = 1 }
            @{ Name = 'a throwing listing reader'; GitExit = 0; ListThrows = $true; ListExit = 0 }
        ) {
            # Arrange
            $git = { param([string] $Root, [string[]] $GitArgs) [void]$Root; [void]$GitArgs; [pscustomobject]@{ ExitCode = $GitExit; Output = '.dev/active/1296-records-only-changes-blocked-by-gates' } }.GetNewClosure()
            $list = { param([string] $Root) [void]$Root; if ($ListThrows) { throw 'listing failed' }; [pscustomobject]@{ ExitCode = $ListExit; Output = '' } }.GetNewClosure()

            # Act
            $decision = Get-RecordsOnlyFolderDecision -Entry @(ConvertTo-RecordsEntry -Status 'A' -Path "$($script:F)/notes.md") -WorktreeRoot '/w/item' -GitInvoker $git -WorktreeListReader $list -CheckpointTextReader { param([string] $Path) [void]$Path; $null }

            # Assert
            $decision.Allowed | Should -BeFalse
            $decision.Code | Should -BeExactly 'FOLDER_UNRESOLVED'
        }

        It 'reads no folder fact for an intake-only change' {
            # Arrange
            $git = { throw 'no git read expected' }

            # Act
            $decision = Get-RecordsOnlyFolderDecision -Entry @(ConvertTo-RecordsEntry -Status 'A' -Path '.dev/potential/a.md') -WorktreeRoot '/w/item' -GitInvoker $git -WorktreeListReader $git -CheckpointTextReader $git

            # Assert
            $decision.Allowed | Should -BeTrue
        }

        It 'reads no listing for an R2-only change' {
            # Arrange
            $git = { param([string] $Root, [string[]] $GitArgs) [void]$Root; [void]$GitArgs; [pscustomobject]@{ ExitCode = 0; Output = '' } }

            # Act
            $decision = Get-RecordsOnlyFolderDecision -Entry @(ConvertTo-RecordsEntry -Status 'A' -Path "$($script:F)/issue.md") -WorktreeRoot '/w/item' -GitInvoker $git -WorktreeListReader { throw 'no listing expected' } -CheckpointTextReader { throw 'no checkpoint expected' }

            # Assert
            $decision.Allowed | Should -BeTrue
        }
    }
}
