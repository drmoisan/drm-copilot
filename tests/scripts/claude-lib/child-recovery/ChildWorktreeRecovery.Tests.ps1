#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Unit rows for ChildWorktreeRecovery.psm1, the recovery-commit planner (issue #1274).

.DESCRIPTION
    Every row injects in-memory git, file, and clock seams; Resolve-AgentTargetWorktree is mocked
    inside the module. The coordinator root is /synthetic-worktrees/epic-coordinator and the child
    worktree is /synthetic-worktrees/child-4242. Host and e-mail tokens are assembled from fragments
    at run time so that this file holds none. The file creates no file and starts no process.
#>

BeforeAll {
    $script:RepoRoot = (Resolve-Path "$PSScriptRoot/../../../..").Path
    Import-Module (Join-Path $script:RepoRoot '.claude/lib/child-recovery/ChildWorktreeRecovery.psm1') -Force

    $script:SessionRoot = '/synthetic-worktrees/epic-coordinator'
    $script:ChildRoot = '/synthetic-worktrees/child-4242'
    $script:HeadSha = 'abcdef0123456789abcdef0123456789abcdef01'
    $script:Now = [datetime]::new(2026, 12, 4, 12, 0, 0, [System.DateTimeKind]::Utc)
    $script:Nul = [string] [char] 0

    function Get-RecoveryCheckpoint {
        # Pure: an epic (features) or parallel (items) checkpoint text holding the given records.
        param([object[]] $Record, [ValidateSet('features', 'items')] [string] $Key = 'features')
        return (@{ route_id = 'epic'; $Key = $Record } | ConvertTo-Json -Depth 5)
    }

    function Get-RecoveryRecord {
        # Pure: one child record.
        param([object] $Issue = 4242, [string] $Status = 'pr_open', [string] $Branch = 'feature/child-4242')
        return [ordered]@{ issue_num = $Issue; merge_status = $Status; branch_name = $Branch; worktree_path = '/synthetic-worktrees/stale-path' }
    }

    function Get-RecoverySeam {
        <#
            Pure factory of the four seams and their recorders. Files maps a path to its text; the
            git seam answers status with Porcelain and rev-parse with HeadSha.
        #>
        param(
            [hashtable] $File = @{},
            [string] $Porcelain = " M scripts/powershell/A.ps1$([char] 0)",
            [int] $StatusExit = 0,
            [switch] $WriteFails,
            [string] $HeadSha = $script:HeadSha
        )
        $state = @{ Reads = [System.Collections.Generic.List[string]]::new(); Writes = [ordered]@{}; Git = [System.Collections.Generic.List[string]]::new() }
        $files = $File
        $porcelain = $Porcelain
        $statusExit = $StatusExit
        $sha = $HeadSha
        $fails = [bool] $WriteFails
        $now = $script:Now
        return @{
            State      = $state
            GitInvoker = { param($WorktreeRoot, [string[]] $Arguments) $state.Git.Add("$WorktreeRoot|$($Arguments -join ' ')"); if ($Arguments[0] -eq 'status') { [pscustomobject]@{ ExitCode = $statusExit; Output = $porcelain } } else { [pscustomobject]@{ ExitCode = 0; Output = $sha } } }.GetNewClosure()
            ReadText   = { param($Path) $state.Reads.Add($Path); if ($files.ContainsKey($Path)) { $files[$Path] } else { $null } }.GetNewClosure()
            WriteText  = { param($Path, $Content) if ($fails) { throw 'write failed' }; $state.Writes[$Path] = $Content }.GetNewClosure()
            Clock      = { $now }.GetNewClosure()
        }
    }

    function Invoke-RecoveryPlan {
        # Single act step: plan issue 4242 with the given seams.
        param([hashtable] $Seam, [long] $Issue = 4242)
        return Invoke-ChildRecoveryPlan -IssueNumber $Issue -SessionRoot $script:SessionRoot -GitInvoker $Seam.GitInvoker -ReadText $Seam.ReadText -WriteText $Seam.WriteText -Clock $Seam.Clock
    }

    function Set-RecoveryResolver {
        # Mock the worktree resolver inside the module.
        [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSUseShouldProcessForStateChangingFunctions', '', Justification = 'Registers Pester mocks for one test only; it changes no system state.')]
        param([AllowNull()] [string] $Root = '/synthetic-worktrees/child-4242')
        $resolved = if ($null -eq $Root) { [pscustomobject]@{ WorktreeRoot = $null; Unresolved = $true; ReasonCode = 'TARGET_WORKTREE_NOT_DERIVABLE' } } else { [pscustomobject]@{ WorktreeRoot = $Root; Unresolved = $false; ReasonCode = $null } }
        Mock Resolve-AgentTargetWorktree -ModuleName ChildWorktreeRecovery { $resolved }.GetNewClosure()
    }

    function Get-EpicFile {
        # Pure: the file map holding the epic checkpoint at the session root.
        param([object[]] $Record = @((Get-RecoveryRecord)), [string] $Key = 'features', [string] $Name = 'epic-orchestrator-state.json')
        return @{ "$($script:SessionRoot)/artifacts/orchestration/$Name" = (Get-RecoveryCheckpoint -Record $Record -Key $Key) }
    }

    # Host tokens, assembled from fragments (CR-5).
    $script:HostToken = @{
        HT1 = 'C' + ':' + '\' + 'Us' + 'ers\' + 'sample' + 'person\repo'
        HT2 = '/mnt/c/' + 'us' + 'ers/' + 'sampleperson/repo'
        HT3 = '/ho' + 'me/' + 'sampleperson/repo'
        HT4 = 'C:\' + 'PROGRA' + '~1\tool'
        HT5 = 'sample.person' + '@' + 'corp' + 'mail.io'
        HT6 = '%' + 'USER' + 'PROFILE' + '%\repo'
    }
}

Describe 'Invoke-ChildRecoveryPlan record and worktree selection (CR-1 to CR-3)' {

    It 'fails with <Code> when <Label>' -ForEach @(
        @{ Label = 'no checkpoint exists'; Code = 'CHILD_RECOVERY_CHECKPOINT_MISSING'; Case = 'missing' }
        @{ Label = 'the checkpoint does not parse'; Code = 'CHILD_RECOVERY_CHECKPOINT_INVALID'; Case = 'invalid' }
        @{ Label = 'no record has the issue'; Code = 'CHILD_RECOVERY_RECORD_NOT_FOUND'; Case = 'not-found' }
        @{ Label = 'two records have the issue'; Code = 'CHILD_RECOVERY_RECORD_AMBIGUOUS'; Case = 'ambiguous' }
        @{ Label = 'merge_status is not_started'; Code = 'CHILD_RECOVERY_RECORD_TERMINAL'; Case = 'terminal'; Status = 'not_started' }
        @{ Label = 'merge_status is merged'; Code = 'CHILD_RECOVERY_RECORD_TERMINAL'; Case = 'terminal'; Status = 'merged' }
        @{ Label = 'merge_status is worktree_removed'; Code = 'CHILD_RECOVERY_RECORD_TERMINAL'; Case = 'terminal'; Status = 'worktree_removed' }
        @{ Label = 'merge_status is blocked_conflict_loop_limit'; Code = 'CHILD_RECOVERY_RECORD_TERMINAL'; Case = 'terminal'; Status = 'blocked_conflict_loop_limit' }
        @{ Label = 'branch_name is empty'; Code = 'CHILD_RECOVERY_BRANCH_MISSING'; Case = 'no-branch' }
        @{ Label = 'the worktree does not resolve'; Code = 'CHILD_RECOVERY_WORKTREE_UNRESOLVED'; Case = 'unresolved' }
        @{ Label = 'the branch is checked out at the session root'; Code = 'CHILD_RECOVERY_WORKTREE_IS_SESSION_ROOT'; Case = 'session-root' }
        @{ Label = 'a write fails'; Code = 'CHILD_RECOVERY_WRITE_FAILED'; Case = 'write' }
        @{ Label = 'the child HEAD is not a commit SHA'; Code = 'CHILD_RECOVERY_WORKTREE_UNRESOLVED'; Case = 'head' }
    ) {
        # Arrange
        $file = switch ($Case) {
            'missing' { @{} }
            'invalid' { @{ "$($script:SessionRoot)/artifacts/orchestration/epic-orchestrator-state.json" = '{not json' } }
            'not-found' { Get-EpicFile -Record @((Get-RecoveryRecord -Issue 5151)) }
            'ambiguous' { Get-EpicFile -Record @((Get-RecoveryRecord), (Get-RecoveryRecord -Branch 'feature/child-4242-b')) }
            'terminal' { Get-EpicFile -Record @((Get-RecoveryRecord -Status $Status)) }
            'no-branch' { Get-EpicFile -Record @((Get-RecoveryRecord -Branch '')) }
            default { Get-EpicFile }
        }
        $root = switch ($Case) { 'unresolved' { $null } 'session-root' { $script:SessionRoot } default { $script:ChildRoot } }
        Set-RecoveryResolver -Root $root
        $head = if ($Case -eq 'head') { 'not-a-commit-sha' } else { $script:HeadSha }
        $seam = Get-RecoverySeam -File $file -WriteFails:($Case -eq 'write') -HeadSha $head

        # Act
        $result = Invoke-RecoveryPlan -Seam $seam

        # Assert
        $result.ExitCode | Should -Be 2 -Because "$Label is an input, checkpoint, record, worktree, or write failure"
        $result.Code | Should -BeExactly $Code
        @($result.Error)[-1] | Should -BeLike "${Code}: *"
        @($result.Output).Count | Should -Be 0
    }

    It 'falls back to the parallel checkpoint items[] when no epic checkpoint exists' {
        # Arrange
        Set-RecoveryResolver
        $seam = Get-RecoverySeam -File (Get-EpicFile -Key 'items' -Name 'parallel-orchestrator-state.json')

        # Act
        $result = Invoke-RecoveryPlan -Seam $seam

        # Assert
        $result.ExitCode | Should -Be 0 -Because 'CR-1 reads the parallel checkpoint when the epic one is absent'
        $seam.State.Reads[0] | Should -BeExactly '/synthetic-worktrees/epic-coordinator/artifacts/orchestration/epic-orchestrator-state.json'
        $seam.State.Reads[1] | Should -BeExactly '/synthetic-worktrees/epic-coordinator/artifacts/orchestration/parallel-orchestrator-state.json'
    }

    It 'never reads worktree_path and resolves the worktree by branch with FailClosedOnIdentity' {
        # Arrange
        Set-RecoveryResolver
        $seam = Get-RecoverySeam -File (Get-EpicFile)

        # Act
        $result = Invoke-RecoveryPlan -Seam $seam

        # Assert
        Should -Invoke Resolve-AgentTargetWorktree -ModuleName ChildWorktreeRecovery -Times 1 -Exactly -ParameterFilter { $CommandBranch -ceq 'feature/child-4242' -and $Policy -ceq 'FailClosedOnIdentity' -and $SessionRoot -ceq '/synthetic-worktrees/epic-coordinator' }
        @($seam.State.Reads | Where-Object { $_ -like '/synthetic-worktrees/stale-path*' }).Count | Should -Be 0 -Because 'CR-3 never reads the recorded worktree_path'
        @($result.Output) -join "`n" | Should -Not -Match 'stale-path'
    }

    It 'lists the child worktree through the git seam when the resolver asks for the worktree list' {
        # Arrange
        $seam = Get-RecoverySeam -File (Get-EpicFile)
        Mock Resolve-AgentTargetWorktree -ModuleName ChildWorktreeRecovery { [pscustomobject]@{ WorktreeRoot = ([string] (& $WorktreeListInvoker $SessionRoot)); Unresolved = $false; ReasonCode = $null } }

        # Act
        $null = Invoke-RecoveryPlan -Seam $seam

        # Assert
        $seam.State.Git[0] | Should -BeExactly '/synthetic-worktrees/epic-coordinator|worktree list --porcelain'
    }
}

Describe 'Get-ChildRecoveryPathList (CR-4)' {

    It 'lists <Label>' -ForEach @(
        @{ Label = 'both paths of a rename'; Text = "R  new/B.ps1$([char] 0)old/B.ps1$([char] 0)"; Expected = @('new/B.ps1', 'old/B.ps1') }
        @{ Label = 'the copy target and not its unchanged source'; Text = "C  copy/B.ps1$([char] 0)src/B.ps1$([char] 0)"; Expected = @('copy/B.ps1') }
        @{ Label = 'a deleted path'; Text = " D gone/C.ps1$([char] 0)"; Expected = @('gone/C.ps1') }
        @{ Label = 'a staged path'; Text = "A  staged/D.ps1$([char] 0)"; Expected = @('staged/D.ps1') }
        @{ Label = 'an untracked path'; Text = "?? untracked/E.ps1$([char] 0)"; Expected = @('untracked/E.ps1') }
        @{ Label = 'no path under .claude/agent-memory/'; Text = "?? .claude/agent-memory/atomic-executor/note.md$([char] 0) M kept/F.ps1$([char] 0)"; Expected = @('kept/F.ps1') }
        @{ Label = 'each path once in ordinal order'; Text = "MM b/Z.ps1$([char] 0)?? B/a.ps1$([char] 0) M a/Y.ps1$([char] 0)R  b/Z.ps1$([char] 0)a/Y.ps1$([char] 0)"; Expected = @('B/a.ps1', 'a/Y.ps1', 'b/Z.ps1') }
    ) {
        # Act
        $result = Get-ChildRecoveryPathList -PorcelainText $Text

        # Assert
        $result.Paths | Should -Be $Expected -Because "CR-4 lists $Label"
    }

    It 'splits <Label> into the full and add sets' -ForEach @(
        @{ Label = 'a staged deletion'; Text = "D  gone/B.ps1$([char] 0)"; Full = @('gone/B.ps1'); Add = @(); Deleted = @('gone/B.ps1') }
        @{ Label = 'a staged rename'; Text = "R  new/B.ps1$([char] 0)old/B.ps1$([char] 0)"; Full = @('new/B.ps1', 'old/B.ps1'); Add = @('new/B.ps1'); Deleted = @('old/B.ps1') }
        @{ Label = 'an unstaged deletion'; Text = " D unstaged/C.ps1$([char] 0)"; Full = @('unstaged/C.ps1'); Add = @('unstaged/C.ps1'); Deleted = @('unstaged/C.ps1') }
        @{ Label = 'a modification'; Text = " M mod/D.ps1$([char] 0)"; Full = @('mod/D.ps1'); Add = @('mod/D.ps1'); Deleted = @() }
        @{ Label = 'an untracked path'; Text = "?? untracked/E.ps1$([char] 0)"; Full = @('untracked/E.ps1'); Add = @('untracked/E.ps1'); Deleted = @() }
        @{ Label = 'a staged copy'; Text = "C  copy/B.ps1$([char] 0)src/B.ps1$([char] 0)"; Full = @('copy/B.ps1'); Add = @('copy/B.ps1'); Deleted = @() }
        @{ Label = 'the five entries together'; Text = "D  gone/B.ps1$([char] 0)R  new/B.ps1$([char] 0)old/B.ps1$([char] 0) D unstaged/C.ps1$([char] 0) M mod/D.ps1$([char] 0)?? untracked/E.ps1$([char] 0)"; Full = @('gone/B.ps1', 'mod/D.ps1', 'new/B.ps1', 'old/B.ps1', 'unstaged/C.ps1', 'untracked/E.ps1'); Add = @('mod/D.ps1', 'new/B.ps1', 'unstaged/C.ps1', 'untracked/E.ps1'); Deleted = @('gone/B.ps1', 'old/B.ps1', 'unstaged/C.ps1') }
        @{ Label = 'a rename source that is also untracked'; Text = "R  new/B.ps1$([char] 0)old/B.ps1$([char] 0)?? old/B.ps1$([char] 0)"; Full = @('new/B.ps1', 'old/B.ps1'); Add = @('new/B.ps1', 'old/B.ps1'); Deleted = @() }
        @{ Label = 'a copy source that is also untracked'; Text = "C  copy/B.ps1$([char] 0)src/B.ps1$([char] 0)?? src/B.ps1$([char] 0)"; Full = @('copy/B.ps1', 'src/B.ps1'); Add = @('copy/B.ps1', 'src/B.ps1'); Deleted = @() }
        @{ Label = 'an agent-memory path beside a modification'; Text = "?? .claude/agent-memory/atomic-executor/note.md$([char] 0) M kept/F.ps1$([char] 0)"; Full = @('kept/F.ps1'); Add = @('kept/F.ps1'); Deleted = @() }
    ) {
        # Act
        $result = Get-ChildRecoveryPathList -PorcelainText $Text

        # Assert
        (@($result.Paths) -join ' ') | Should -BeExactly ($Full -join ' ') -Because "CR-4 puts every changed path of $Label in the full set"
        (@($result.AddPaths) -join ' ') | Should -BeExactly ($Add -join ' ') -Because "CR-4 omits the paths of $Label whose index status is already final"
        (@($result.Deleted) -join ' ') | Should -BeExactly ($Deleted -join ' ') -Because "CR-5 skips the paths of $Label that are absent from the worktree"
    }

    It 'reports CHILD_RECOVERY_NOTHING_TO_COMMIT with exit 4 for a clean worktree' {
        # Arrange
        Set-RecoveryResolver
        $seam = Get-RecoverySeam -File (Get-EpicFile) -Porcelain ''

        # Act
        $result = Invoke-RecoveryPlan -Seam $seam

        # Assert
        $result.ExitCode | Should -Be 4
        $result.Code | Should -BeExactly 'CHILD_RECOVERY_NOTHING_TO_COMMIT'
        $seam.State.Writes.Count | Should -Be 0
    }

    It 'calls git status with --porcelain=v1, -z, and --untracked-files=all and without --ignored' {
        # Arrange
        Set-RecoveryResolver
        $seam = Get-RecoverySeam -File (Get-EpicFile)

        # Act
        $null = Invoke-RecoveryPlan -Seam $seam

        # Assert
        $status = @($seam.State.Git | Where-Object { $_ -like '*|status*' })
        $status.Count | Should -Be 1
        $status[0] | Should -BeExactly '/synthetic-worktrees/child-4242|status --porcelain=v1 -z --untracked-files=all'
        $status[0] | Should -Not -Match '--ignored'
    }
}

Describe 'Find-ChildRecoveryPrivacyFinding and the privacy outcome (CR-5)' {

    It 'reports <Id> for its host token' -ForEach @(
        @{ Id = 'HT1' }
        @{ Id = 'HT2' }
        @{ Id = 'HT3' }
        @{ Id = 'HT4' }
        @{ Id = 'HT5' }
        @{ Id = 'HT6' }
    ) {
        # Act
        $result = @(Find-ChildRecoveryPrivacyFinding -Content ("value = '" + $script:HostToken[$Id] + "'"))

        # Assert
        $result | Should -Contain $Id -Because "the $Id pattern matches its token"
    }

    It 'allows the e-mail address <Label>' -ForEach @(
        @{ Label = 'at a reserved example domain'; Local = 'someone'; Domain = 'example.com' }
        @{ Label = 'at a reserved .test domain'; Local = 'someone'; Domain = 'mail.test' }
        @{ Label = 'with a noreply local part'; Local = 'noreply'; Domain = 'corpmail.io' }
    ) {
        # Act
        $result = @(Find-ChildRecoveryPrivacyFinding -Content ("contact " + $Local + '@' + $Domain))

        # Assert
        $result | Should -Not -Contain 'HT5' -Because 'reserved domains and noreply addresses identify no person'
    }

    It 'returns exit 3 without writing a receipt and never prints the matched text' {
        # Arrange
        Set-RecoveryResolver
        $file = Get-EpicFile
        $file["$($script:ChildRoot)/scripts/powershell/A.ps1"] = "path = '$($script:HostToken.HT3)'"
        $seam = Get-RecoverySeam -File $file

        # Act
        $result = Invoke-RecoveryPlan -Seam $seam

        # Assert
        $result.ExitCode | Should -Be 3
        @($result.Error) | Should -Contain 'CHILD_RECOVERY_PRIVACY_FINDING: scripts/powershell/A.ps1 HT3'
        $seam.State.Writes.Count | Should -Be 0 -Because 'a privacy finding writes no receipt'
        ((@($result.Error) + @($result.Output)) -join "`n").Contains('sampleperson') | Should -BeFalse -Because 'a finding names the path and pattern id only'
    }

    It 'does not scan a deleted path' {
        # Arrange
        Set-RecoveryResolver
        $seam = Get-RecoverySeam -File (Get-EpicFile) -Porcelain " D gone/C.ps1$([char] 0)"

        # Act
        $result = Invoke-RecoveryPlan -Seam $seam

        # Assert
        $result.ExitCode | Should -Be 0
        @($seam.State.Reads | Where-Object { $_ -like '*gone/C.ps1' }).Count | Should -Be 0
    }

    It 'does not scan a staged deletion or a rename source' {
        # Arrange
        Set-RecoveryResolver
        $seam = Get-RecoverySeam -File (Get-EpicFile) -Porcelain "D  gone/B.ps1$([char] 0)R  new/B.ps1$([char] 0)old/B.ps1$([char] 0)"

        # Act
        $result = Invoke-RecoveryPlan -Seam $seam

        # Assert
        $result.ExitCode | Should -Be 0
        @($seam.State.Reads | Where-Object { $_ -like '*/gone/B.ps1' -or $_ -like '*/old/B.ps1' }).Count | Should -Be 0 -Because 'CR-5 does not scan paths absent from the worktree'
        @($seam.State.Reads | Where-Object { $_ -like '*/new/B.ps1' }).Count | Should -Be 1 -Because 'the rename destination is present and is scanned'
    }

    It 'scans a rename source that is also an untracked path' {
        # Arrange
        Set-RecoveryResolver
        $seam = Get-RecoverySeam -File (Get-EpicFile) -Porcelain "R  new/B.ps1$([char] 0)old/B.ps1$([char] 0)?? old/B.ps1$([char] 0)"

        # Act
        $result = Invoke-RecoveryPlan -Seam $seam

        # Assert
        $result.ExitCode | Should -Be 0
        @($seam.State.Reads | Where-Object { $_ -like '*/old/B.ps1' }).Count | Should -Be 1 -Because 'an untracked entry shows the rename source present in the worktree'
    }

    It 'keeps the host-token pattern ids equal to preserve_scan_host_tokens' {
        # Arrange
        $text = Get-Content -Raw -LiteralPath (Join-Path $script:RepoRoot '.claude/skills/cleanup-merged-worktrees/scripts/cleanup_worktrees_preserve_lib.sh')
        $null = $text -match '(?ms)preserve_scan_host_tokens\s*\(\)\s*\{.*?local -a ids=\((?<ids>[^)]*)\)'
        $bash = @($Matches['ids'].Trim() -split '\s+')

        # Act
        $ids = @(Get-ChildRecoveryHostTokenPatternId)

        # Assert
        $ids | Should -Be $bash -Because 'the recovery baseline mirrors the cleanup host-token ids'
    }
}

Describe 'Receipt, message, and commands (CR-6 to CR-8)' {

    BeforeEach {
        Set-RecoveryResolver
        $script:Seam = Get-RecoverySeam -File (Get-EpicFile) -Porcelain " M scripts/powershell/A.ps1$([char] 0)?? tests/powershell/A.Tests.ps1$([char] 0)"
        $script:Result = Invoke-RecoveryPlan -Seam $script:Seam
        $script:ReceiptPath = '/synthetic-worktrees/epic-coordinator/artifacts/orchestration/recovery/recovery.issue-4242.json'
        $script:MessagePath = '/synthetic-worktrees/epic-coordinator/artifacts/orchestration/recovery/recovery.issue-4242.message.txt'
    }

    It 'writes a schema_version 1 receipt with no absolute path' {
        # Act
        $receipt = $script:Seam.State.Writes[$script:ReceiptPath] | ConvertFrom-Json

        # Assert
        $script:Result.ExitCode | Should -Be 0
        $receipt.schema_version | Should -Be 1
        $receipt.issue | Should -Be 4242
        $receipt.branch | Should -BeExactly 'feature/child-4242'
        $receipt.worktree_head_sha | Should -BeExactly $script:HeadSha
        $receipt.paths | Should -Be @('scripts/powershell/A.ps1', 'tests/powershell/A.Tests.ps1')
        $receipt.add_paths | Should -Be @('scripts/powershell/A.ps1', 'tests/powershell/A.Tests.ps1') -Because 'no path of this worktree is already staged as final'
        $receipt.message_file | Should -BeExactly 'artifacts/orchestration/recovery/recovery.issue-4242.message.txt'
        $receipt.scan.pattern_set | Should -BeExactly 'child-recovery-host-tokens-v1'
        $receipt.scan.result | Should -BeExactly 'clean'
        $script:Seam.State.Writes[$script:ReceiptPath] | Should -Match ([regex]::Escape('"created_at": "2026-12-04T12:00:00Z"'))
        $script:Seam.State.Writes[$script:ReceiptPath] | Should -Not -Match 'synthetic-worktrees' -Because 'CR-6 writes no absolute path'
    }

    It 'records paths_sha256 as the SHA-256 of the paths joined by a line feed' {
        # Arrange
        $bytes = [System.Text.Encoding]::UTF8.GetBytes("scripts/powershell/A.ps1`ntests/powershell/A.Tests.ps1")
        $expected = -join ([System.Security.Cryptography.SHA256]::HashData($bytes) | ForEach-Object { $_.ToString('x2') })

        # Act
        $receipt = $script:Seam.State.Writes[$script:ReceiptPath] | ConvertFrom-Json

        # Assert
        $receipt.paths_sha256 | Should -BeExactly $expected
    }

    It 'overwrites an earlier receipt for the same issue' {
        # Arrange
        $file = Get-EpicFile
        $file[$script:ReceiptPath] = '{"schema_version":1,"issue":4242,"paths":["old.ps1"]}'
        $seam = Get-RecoverySeam -File $file

        # Act
        $result = Invoke-RecoveryPlan -Seam $seam

        # Assert
        $result.ExitCode | Should -Be 0
        ($seam.State.Writes[$script:ReceiptPath] | ConvertFrom-Json).paths | Should -Be @('scripts/powershell/A.ps1')
    }

    It 'writes a wip( subject naming the issue' {
        # Act
        $subject = ($script:Seam.State.Writes[$script:MessagePath] -split "`n")[0]

        # Assert
        $subject | Should -BeLike 'wip(*'
        $subject | Should -Match '#4242'
    }

    It 'writes a message body naming the branch, the HEAD SHA, and the relative receipt path' {
        # Act
        $message = $script:Seam.State.Writes[$script:MessagePath]

        # Assert
        $message | Should -Match ([regex]::Escape('feature/child-4242'))
        $message | Should -Match $script:HeadSha
        $message | Should -Match ([regex]::Escape('artifacts/orchestration/recovery/recovery.issue-4242.json'))
        $message | Should -Not -Match 'synthetic-worktrees' -Because 'CR-7 writes no absolute path'
    }

    It 'prints the add, commit, and push commands in order' {
        # Assert
        @($script:Result.Output) | Should -Be @(
            "git -C '/synthetic-worktrees/child-4242' add -- 'scripts/powershell/A.ps1' 'tests/powershell/A.Tests.ps1'"
            "git -C '/synthetic-worktrees/child-4242' commit -F '/synthetic-worktrees/epic-coordinator/artifacts/orchestration/recovery/recovery.issue-4242.message.txt'"
            "git -C '/synthetic-worktrees/child-4242' push -u origin feature/child-4242"
        )
        @($script:Result.Error).Count | Should -Be 0
    }

    It 'quotes the -C value and the -F path for <Label>' -ForEach @(
        @{
            Label    = 'roots containing a space'
            Child    = '/synthetic-worktrees/child 4242'
            Session  = '/synthetic-worktrees/epic coordinator'
            Expected = @(
                "git -C '/synthetic-worktrees/child 4242' add -- 'scripts/powershell/A.ps1'"
                "git -C '/synthetic-worktrees/child 4242' commit -F '/synthetic-worktrees/epic coordinator/artifacts/orchestration/recovery/recovery.issue-4242.message.txt'"
                "git -C '/synthetic-worktrees/child 4242' push -u origin feature/child-4242"
            )
        }
        @{
            Label    = 'a child root containing an apostrophe'
            Child    = "/synthetic-worktrees/child's-4242"
            Session  = '/synthetic-worktrees/epic-coordinator'
            Expected = @(
                "git -C '/synthetic-worktrees/child'\''s-4242' add -- 'scripts/powershell/A.ps1'"
                "git -C '/synthetic-worktrees/child'\''s-4242' commit -F '/synthetic-worktrees/epic-coordinator/artifacts/orchestration/recovery/recovery.issue-4242.message.txt'"
                "git -C '/synthetic-worktrees/child'\''s-4242' push -u origin feature/child-4242"
            )
        }
    ) {
        # Act
        $lines = Format-ChildRecoveryCommand -WorktreeRoot $Child -SessionRoot $Session -IssueNumber 4242 -Branch 'feature/child-4242' -Path @('scripts/powershell/A.ps1')

        # Assert
        @($lines) | Should -Be $Expected -Because "CR-8 single-quotes the -C value and the -F path for $Label"
    }

    It 'writes add_paths and prints the add line with the add operands only' {
        # Arrange
        $seam = Get-RecoverySeam -File (Get-EpicFile) -Porcelain "D  gone/B.ps1$([char] 0)R  new/B.ps1$([char] 0)old/B.ps1$([char] 0) D unstaged/C.ps1$([char] 0) M mod/D.ps1$([char] 0)?? untracked/E.ps1$([char] 0)"

        # Act
        $result = Invoke-RecoveryPlan -Seam $seam
        $receipt = $seam.State.Writes[$script:ReceiptPath] | ConvertFrom-Json

        # Assert
        $result.ExitCode | Should -Be 0
        @($receipt.paths).Count | Should -Be 6 -Because 'the full path set holds the staged deletion and both rename paths'
        @($receipt.add_paths) | Should -Be @('mod/D.ps1', 'new/B.ps1', 'unstaged/C.ps1', 'untracked/E.ps1')
        $lines = @($result.Output)
        $lines.Count | Should -Be 3
        $lines[0] | Should -Match ' add -- '
        $lines[0] | Should -BeLike "* -- 'mod/D.ps1' 'new/B.ps1' 'unstaged/C.ps1' 'untracked/E.ps1'"
        $lines[0] | Should -Not -Match 'gone/B\.ps1|old/B\.ps1' -Because 'git rejects an add of a path in neither the index nor the worktree'
        $lines[1] | Should -Match ' commit -F '
        $lines[2] | Should -Match ' push -u origin '
    }

    It 'prints no add line when every path is already staged as final' {
        # Arrange
        $seam = Get-RecoverySeam -File (Get-EpicFile) -Porcelain "D  gone/B.ps1$([char] 0)"

        # Act
        $result = Invoke-RecoveryPlan -Seam $seam

        # Assert
        $result.ExitCode | Should -Be 0
        $lines = @($result.Output)
        $lines.Count | Should -Be 2 -Because 'an empty add operand set prints the commit and push lines only'
        $lines[0] | Should -Match ' commit -F '
        $lines[1] | Should -Match ' push -u origin '
        $seam.State.Writes[$script:ReceiptPath] | Should -Match ([regex]::Escape('"add_paths": []'))
    }
}
