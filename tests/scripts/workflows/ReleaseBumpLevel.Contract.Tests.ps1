Set-StrictMode -Version Latest

# Bump level of the release tasks and the release documents (issue #1387).
Describe 'Release bump level contract' {
    BeforeAll {
        $repoRoot = (Resolve-Path -Path (Join-Path -Path $PSScriptRoot -ChildPath '../../..')).Path

        # .vscode/tasks.json carries full-line // comments, which are removed before the JSON is parsed.
        $tasksPath = Join-Path -Path $repoRoot -ChildPath '.vscode/tasks.json'
        $jsonLines = @(Get-Content -LiteralPath $tasksPath | Where-Object { $_ -notmatch '^\s*//' })
        $tasksFile = ($jsonLines -join "`n") | ConvertFrom-Json
        $script:TaskInputs = @($tasksFile.inputs)
        $script:TaskByLabel = @{}
        foreach ($task in $tasksFile.tasks) {
            $script:TaskByLabel[[string]$task.label] = $task
        }

        function Get-FlowSectionText {
            # Returns the whitespace-collapsed text of '### Full release flow', or '' when it is absent.
            param([string[]]$Line)
            $inSection = $false
            $inFence = $false
            $section = foreach ($text in $Line) {
                if ($text -match '^\s*```') { $inFence = -not $inFence }
                if (-not $inFence -and $text -match '^#{1,3} ') { $inSection = $text -ceq '### Full release flow' }
                if ($inSection) { $text }
            }
            return ((@($section) -join ' ') -replace '\s+', ' ')
        }

        $script:SectionByDocument = @{}
        foreach ($document in 'README.md', 'extensions/drm-harness/PUBLISHING.md') {
            $documentLines = Get-Content -LiteralPath (Join-Path -Path $repoRoot -ChildPath $document)
            $script:SectionByDocument[$document] = Get-FlowSectionText -Line $documentLines
        }
        $publishingPath = Join-Path -Path $repoRoot -ChildPath 'extensions/drm-harness/PUBLISHING.md'
        $script:PublishingText = (Get-Content -LiteralPath $publishingPath -Raw) -replace '\s+', ' '
    }

    Context 'VS Code tasks' {
        It 'ReleaseBumpLevel input offers patch minor and major with patch as default' {
            $levelInput = @($script:TaskInputs | Where-Object { $_.id -ceq 'ReleaseBumpLevel' })

            $levelInput.Count | Should -Be 1
            $levelInput[0].type | Should -BeExactly 'pickString'
            $levelInput[0].options | Should -BeExactly @('patch', 'minor', 'major')
            $levelInput[0].default | Should -BeExactly 'patch'
        }

        It '<Label> passes the ReleaseBumpLevel input' -ForEach @(
            @{ Label = 'Release: Open Full Version-Bump PR' }
            @{ Label = 'Release: Automate Full Release Flow' }
        ) {
            $arguments = @($script:TaskByLabel[$Label].args)

            @($arguments | Where-Object { $_ -ceq '-BumpLevel' }).Count | Should -Be 1
            $arguments[$arguments.IndexOf('-BumpLevel') + 1] | Should -BeExactly '${input:ReleaseBumpLevel}'
        }

        It '<Label> detail describes the selected level' -ForEach @(
            @{ Label = 'Release: Open Full Version-Bump PR' }
            @{ Label = 'Release: Automate Full Release Flow' }
        ) {
            $detail = [string]$script:TaskByLabel[$Label].detail

            $detail | Should -Match 'selected level \(patch, minor, or major\)'
            $detail | Should -Not -Match 'patch-bump'
        }

        It '<Label> takes no bump level' -ForEach @(
            @{ Label = 'Release: Push Release Tags (post-merge)' }
            @{ Label = 'Release: Open Extension Version-Bump PR' }
        ) {
            $script:TaskByLabel.ContainsKey($Label) | Should -BeTrue
            $commandText = @($script:TaskByLabel[$Label].args) -join ' '

            $commandText | Should -Not -Match 'BumpLevel'
        }
    }

    Context 'release documents' {
        It '<Document> describes the bump level' -ForEach @(
            @{ Document = 'README.md' }
            @{ Document = 'extensions/drm-harness/PUBLISHING.md' }
        ) {
            $section = $script:SectionByDocument[$Document]

            $section | Should -Match '`-BumpLevel` is `patch`, `minor`, or `major`'
            $section | Should -Match 'default is `patch`'
            $section | Should -Match 'Invoke-FullReleaseFlow\.ps1 -ConfirmToken yes -BumpLevel major'
        }

        It '<Document> states both recovery cases' -ForEach @(
            @{ Document = 'README.md' }
            @{ Document = 'extensions/drm-harness/PUBLISHING.md' }
        ) {
            $section = $script:SectionByDocument[$Document]

            $section | Should -Match 'After the release PR has merged, recover with `[^`]*Invoke-ReleaseTagPush\.ps1`'
            $section | Should -Match 'never repeat the flow'
            $section | Should -Match 'stopped before the merge, close the open release PR'
        }

        It '<Document> states the consumed version exception' -ForEach @(
            @{ Document = 'README.md' }
            @{ Document = 'extensions/drm-harness/PUBLISHING.md' }
        ) {
            $section = $script:SectionByDocument[$Document]

            $section | Should -Match 'Invoke-ReleaseTagPush\.ps1` reports `VERSION_CONSUMED_ELSEWHERE`, a new bump is needed, normally at `patch`'
        }

        It 'PUBLISHING.md names no removed publish option' {
            # Case-sensitive whole tokens: the retained text contains "re-publish".
            $script:PublishingText | Should -Not -MatchExactly '(?<![\w-])-(Publish|VersionBump|Tag)(?![\w-])'
        }

        It 'PUBLISHING.md drops the manual tag steps and keeps the immutable version note' {
            $script:PublishingText | Should -Not -Match 'git push origin v'
            $script:PublishingText | Should -Not -Match 'push the tag manually'
            $script:PublishingText | Should -Match 'Marketplace versions are immutable'
        }
    }
}
