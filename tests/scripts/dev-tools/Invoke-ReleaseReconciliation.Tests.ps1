Set-StrictMode -Version Latest

Describe "Invoke-ReleaseReconciliation.ps1 - tag-versus-registry reconciliation" {
    BeforeAll {
        $script:scriptPath = (Resolve-Path -Path (Join-Path -Path $PSScriptRoot -ChildPath "../../../scripts/dev-tools/Invoke-ReleaseReconciliation.ps1")).Path
        # Dot-source (never execute) the production module so its on-disk lines run
        # under Pester coverage instrumentation, which attributes coverage only to
        # the file that is actually dot-sourced. The entry-point block is skipped
        # because $MyInvocation.InvocationName -eq '.' when dot-sourced, so loading
        # the file starts no process and performs no network call.
        . $script:scriptPath

        # Every input below is an in-memory string collection. Get-UnpublishedTagVersion
        # is a pure set difference, so these tests need no seam, no mock, no network,
        # no temporary file, and no wall-clock wait.
        $script:publishedSet = @('1.0.25', '1.1.0', '1.1.1')
    }

    It "returns an empty result when every tag version is published" {
        $result = @(Get-UnpublishedTagVersion -TagVersion @('1.1.0', '1.1.1') -PublishedVersion $script:publishedSet)

        $result.Count | Should -Be 0
    }

    It "returns the single unpublished version when one tag version is missing from the registry set" {
        # This is the 1.0.25 shape of the defect: a release tag exists for the version
        # but the registry never received it, so a retroactive sweep is the only layer
        # that can surface it.
        $result = @(Get-UnpublishedTagVersion -TagVersion @('1.1.0', '1.1.2', '1.1.1') -PublishedVersion $script:publishedSet)

        $result.Count | Should -Be 1
        $result[0] | Should -Be '1.1.2'
    }

    It "returns an empty result for an empty tag set" {
        # An empty tag set must yield an empty array rather than $null, so the caller
        # can count and index the result without a null guard.
        $result = @(Get-UnpublishedTagVersion -TagVersion @() -PublishedVersion $script:publishedSet)

        $result.Count | Should -Be 0
    }

    It "returns every tag version when the published set is empty" {
        # A registry query that legitimately reports no published versions must not be
        # read as "everything is published"; the whole tag set is the divergence.
        $result = @(Get-UnpublishedTagVersion -TagVersion @('1.1.0', '1.1.1') -PublishedVersion @())

        $result.Count | Should -Be 2
    }

    It "ignores blank entries and trims surrounding whitespace before comparing" {
        # A version list parsed out of command output carries stray blank lines and
        # padding. Treating a padded '1.1.0' as unpublished would raise a false alarm.
        $result = @(Get-UnpublishedTagVersion -TagVersion @(' 1.1.0 ', '', '   ', '1.1.2') -PublishedVersion @('1.1.0', ' '))

        $result.Count | Should -Be 1
        $result[0] | Should -Be '1.1.2'
    }

    It "collapses a duplicated tag version to a single result entry in tag-set order" {
        # Deterministic output: a duplicate tag must not be reported twice, and the
        # tag set's ordering is preserved so the reported divergence is stable.
        $result = @(Get-UnpublishedTagVersion -TagVersion @('1.1.3', '1.1.2', '1.1.3') -PublishedVersion $script:publishedSet)

        $result.Count | Should -Be 2
        $result[0] | Should -Be '1.1.3'
        $result[1] | Should -Be '1.1.2'
    }

    It "reports a zero exit code and a none message when no tag version is unpublished" {
        # The scheduled sweep must be silent when there is nothing to report; a sweep
        # that signalled on every run would be ignored by the time it mattered.
        $report = Get-ReconciliationReport -TagVersion @('1.1.0') -PublishedVersion $script:publishedSet

        $report.ExitCode | Should -Be 0
        $report.Message | Should -Be 'UNPUBLISHED_TAG_VERSIONS: none'
        @($report.UnpublishedVersion).Count | Should -Be 0
    }

    It "reports a non-zero exit code and names every unpublished version when the sets diverge" {
        # The exit code is what the scheduled workflow turns into a visible failure, and
        # the message is what names the versions an operator has to act on.
        $report = Get-ReconciliationReport -TagVersion @('1.1.2', '1.1.3') -PublishedVersion $script:publishedSet

        $report.ExitCode | Should -Be 1
        $report.Message | Should -Be 'UNPUBLISHED_TAG_VERSIONS: 1.1.2, 1.1.3'
        @($report.UnpublishedVersion).Count | Should -Be 2
    }
}

# Issue #1254: the reconciliation gains an exclusive version floor so that the tags of
# the pre-rename package are not compared with the registry of the renamed package. The
# floor is always an in-memory input here; no file or manifest is read.
Describe "Invoke-ReleaseReconciliation.ps1 - exclusive version floor" {
    BeforeAll {
        $script:scriptPath = (Resolve-Path -Path (Join-Path -Path $PSScriptRoot -ChildPath "../../../scripts/dev-tools/Invoke-ReleaseReconciliation.ps1")).Path
        . $script:scriptPath
    }

    It "drops a tag whose version equals the floor because the floor is exclusive" {
        $result = @(Select-TagVersionAboveFloor -TagVersion @('1.1.0', '1.1.1') -VersionFloor '1.1.0')

        $result.Count | Should -Be 1
        $result[0] | Should -Be '1.1.1'
    }

    It "returns an empty result when the floor is above every tag version" {
        $result = @(Select-TagVersionAboveFloor -TagVersion @('1.0.25', '1.1.0') -VersionFloor '9.0.0')

        $result.Count | Should -Be 0
    }

    It "returns an empty result for an empty tag list" {
        $result = @(Select-TagVersionAboveFloor -TagVersion @() -VersionFloor '1.0.0')

        $result.Count | Should -Be 0
    }

    It "throws INVALID_VERSION_FLOOR for a floor that is not a version" {
        { Select-TagVersionAboveFloor -TagVersion @('1.1.0') -VersionFloor 'not-a-version' } | Should -Throw -ExpectedMessage 'INVALID_VERSION_FLOOR:*'
    }

    It "throws INVALID_VERSION_FLOOR for a blank floor instead of disabling the filter" {
        { Select-TagVersionAboveFloor -TagVersion @('1.1.0') -VersionFloor '   ' } | Should -Throw -ExpectedMessage 'INVALID_VERSION_FLOOR:*'
        { Select-TagVersionAboveFloor -TagVersion @('1.1.0') -VersionFloor '' } | Should -Throw -ExpectedMessage 'INVALID_VERSION_FLOOR:*'
    }

    It "keeps only the tags above the floor from a mix and compares versions numerically" {
        # '1.10.0' is greater than '1.9.0' numerically but smaller as a string.
        $result = @(Select-TagVersionAboveFloor -TagVersion @('1.0.25', '1.9.0', '1.10.0', '2.0.0') -VersionFloor '1.9.0')

        $result.Count | Should -Be 2
        $result[0] | Should -Be '1.10.0'
        $result[1] | Should -Be '2.0.0'
    }

    It "keeps a tag that does not parse as a version" {
        $result = @(Select-TagVersionAboveFloor -TagVersion @('1.0.0', 'weird-tag', '3.0.0') -VersionFloor '2.0.0')

        $result.Count | Should -Be 2
        $result[0] | Should -Be 'weird-tag'
        $result[1] | Should -Be '3.0.0'
    }

    It "excludes tags at or below the floor from the report when a floor is supplied" {
        $report = Get-ReconciliationReport -TagVersion @('1.1.0', '2.0.1', '2.0.2') -PublishedVersion @('2.0.1') -VersionFloor '2.0.0'

        $report.ExitCode | Should -Be 1
        $report.Message | Should -Be 'UNPUBLISHED_TAG_VERSIONS: 2.0.2'
    }

    It "reports a floor-only comparison as clean when every tag above the floor is published" {
        $report = Get-ReconciliationReport -TagVersion @('1.1.0', '2.0.1') -PublishedVersion @('2.0.1') -VersionFloor '2.0.0'

        $report.ExitCode | Should -Be 0
        $report.Message | Should -Be 'UNPUBLISHED_TAG_VERSIONS: none'
    }

    It "compares every tag version when no floor is supplied" {
        $report = Get-ReconciliationReport -TagVersion @('1.1.0', '2.0.1') -PublishedVersion @('2.0.1')

        $report.ExitCode | Should -Be 1
        $report.Message | Should -Be 'UNPUBLISHED_TAG_VERSIONS: 1.1.0'
    }

    It "throws INVALID_VERSION_FLOOR from the report when a blank floor is supplied" {
        { Get-ReconciliationReport -TagVersion @('1.1.0') -PublishedVersion @() -VersionFloor '' } | Should -Throw -ExpectedMessage 'INVALID_VERSION_FLOOR:*'
    }
}
