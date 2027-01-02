#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Tests of the pure UX write-boundary policy, run over the Claude and the Codex copy (issue #1327).

.DESCRIPTION
    Every state, profile pattern, store root, and target is a synthetic fixture and carries the word
    fixture in its data. The policy takes its inputs as parameters, so no file is created or read
    apart from the policy file under test, which is parsed for the two text checks.
#>

Describe 'ux-write-boundary-policy.ps1 in <Copy>' -ForEach @(
    @{ Copy = '.claude/hooks' }
    @{ Copy = '.codex/hooks' }
) {
    BeforeAll {
        $script:RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot '../../..')).Path
        $script:PolicyPath = Join-Path $script:RepoRoot "$Copy/ux-write-boundary-policy.ps1"
        . $script:PolicyPath

        $script:FixtureRoot = '/synthetic-worktrees/fixture-app'
        $script:FixtureStore = '/synthetic-profiles/fixture-user/.drm-harness/ux-approval'
        $script:FixtureProduction = @('src/fixture-app/**', 'shared/fixture-both/**')
        $script:FixturePreview = @('previews/fixture/**', 'shared/fixture-both/**')
        $script:StateFile = 'artifacts/orchestration/ux-state.json'
        $script:ClassPath = @{ preview = 'previews/fixture/a.html'; production = 'src/fixture-app/a.ts'; other = 'docs/fixture-notes.md' }
        # The seven rows of the DD-8 state table, as the entry file passes them to the policy.
        $script:StateRow = @{
            'no state'                             = @{ StateStatus = 'none'; PermittedScope = 'none' }
            'run active with G3 not approved'      = @{ StateStatus = 'active'; PermittedScope = 'none' }
            'G3 approved with G4 not approved'     = @{ StateStatus = 'active'; PermittedScope = 'preview' }
            'G4 approved'                          = @{ StateStatus = 'active'; PermittedScope = 'production' }
            'state unreadable'                     = @{ StateStatus = 'unreadable'; PermittedScope = 'none' }
            'state invalid'                        = @{ StateStatus = 'invalid'; PermittedScope = 'none' }
            'internal error while a run is active' = @{ StateStatus = 'internal-error'; PermittedScope = 'none' }
        }

        function Get-FixtureTarget {
            <# .SYNOPSIS Return one fixture target for a worktree-relative path; Extra sets further keys. #>
            param([string] $RelativePath, [hashtable] $Extra = @{})
            $target = @{ Path = $RelativePath; RelativePath = $RelativePath; AbsolutePath = "$($script:FixtureRoot)/$RelativePath"; OutsideRoot = $false; DirectoryCandidate = $false }
            foreach ($name in $Extra.Keys) { $target[$name] = $Extra[$name] }
            return $target
        }

        function Get-FixtureDecision {
            <# .SYNOPSIS Run the policy on fixture targets at a named state row; Extra overrides policy arguments. #>
            param([object[]] $Target, [string] $State = 'no state', [hashtable] $Extra = @{})
            $argument = @{
                Target = $Target; StateStatus = $script:StateRow[$State].StateStatus; PermittedScope = $script:StateRow[$State].PermittedScope
                ProductionPattern = $script:FixtureProduction; PreviewPattern = $script:FixturePreview; StoreRoot = $script:FixtureStore
            }
            foreach ($name in $Extra.Keys) { $argument[$name] = $Extra[$name] }
            return Get-UxWriteBoundaryDecision @argument
        }

        function Get-FixtureCode {
            <# .SYNOPSIS Return the comment-stripped token text of the policy file under test. #>
            $token = $null
            $null = [System.Management.Automation.Language.Parser]::ParseFile($script:PolicyPath, [ref] $token, [ref] $null)
            return (@($token | Where-Object { $_.Kind -ne [System.Management.Automation.Language.TokenKind]::Comment }) | ForEach-Object { $_.Text }) -join ' '
        }
    }

    Context 'DD-8 state table' {
        It 'truth table: <State> with a <Class> path' -ForEach @(
            @{ State = 'no state'; Class = 'preview'; Code = $null }
            @{ State = 'no state'; Class = 'production'; Code = $null }
            @{ State = 'no state'; Class = 'other'; Code = $null }
            @{ State = 'run active with G3 not approved'; Class = 'preview'; Code = 'UX_BOUNDARY_PREVIEW_BEFORE_G3' }
            @{ State = 'run active with G3 not approved'; Class = 'production'; Code = 'UX_BOUNDARY_PRODUCTION_BEFORE_G4' }
            @{ State = 'run active with G3 not approved'; Class = 'other'; Code = $null }
            @{ State = 'G3 approved with G4 not approved'; Class = 'preview'; Code = $null }
            @{ State = 'G3 approved with G4 not approved'; Class = 'production'; Code = 'UX_BOUNDARY_PRODUCTION_BEFORE_G4' }
            @{ State = 'G3 approved with G4 not approved'; Class = 'other'; Code = $null }
            @{ State = 'G4 approved'; Class = 'preview'; Code = $null }
            @{ State = 'G4 approved'; Class = 'production'; Code = $null }
            @{ State = 'G4 approved'; Class = 'other'; Code = $null }
            @{ State = 'state unreadable'; Class = 'preview'; Code = 'UX_BOUNDARY_STATE_UNREADABLE' }
            @{ State = 'state unreadable'; Class = 'production'; Code = 'UX_BOUNDARY_STATE_UNREADABLE' }
            @{ State = 'state unreadable'; Class = 'other'; Code = $null }
            @{ State = 'state invalid'; Class = 'preview'; Code = 'UX_BOUNDARY_STATE_UNREADABLE' }
            @{ State = 'state invalid'; Class = 'production'; Code = 'UX_BOUNDARY_STATE_UNREADABLE' }
            @{ State = 'state invalid'; Class = 'other'; Code = $null }
            @{ State = 'internal error while a run is active'; Class = 'preview'; Code = 'UX_BOUNDARY_INTERNAL_ERROR' }
            @{ State = 'internal error while a run is active'; Class = 'production'; Code = 'UX_BOUNDARY_INTERNAL_ERROR' }
            @{ State = 'internal error while a run is active'; Class = 'other'; Code = $null }
        ) {
            $decision = Get-FixtureDecision -Target @(Get-FixtureTarget -RelativePath $script:ClassPath[$Class]) -State $State

            if ($null -eq $Code) {
                $decision.Decision | Should -BeExactly 'none'
                $decision.Reason | Should -BeNullOrEmpty
                @($decision.Denied).Count | Should -Be 0
            } else {
                $decision.Decision | Should -BeExactly 'deny'
                @($decision.Denied).Count | Should -Be 1
                $decision.Denied[0].Code | Should -BeExactly $Code
                $decision.Denied[0].Path | Should -BeExactly $script:ClassPath[$Class]
                $decision.Reason.StartsWith("UX_WRITE_BOUNDARY_BLOCKED: $($Code):", [System.StringComparison]::Ordinal) | Should -BeTrue
            }
        }

        It 'defines the seven DD-8 reason codes' {
            $expected = @(
                'UX_BOUNDARY_PREVIEW_BEFORE_G3', 'UX_BOUNDARY_PRODUCTION_BEFORE_G4', 'UX_BOUNDARY_STATE_UNREADABLE', 'UX_BOUNDARY_INTERNAL_ERROR'
                'UX_BOUNDARY_PATH_FIELD_MISSING', 'UX_BOUNDARY_TARGET_NOT_DERIVABLE', 'UX_BOUNDARY_RECEIPT_STORE_WRITE'
            )

            @($script:UxWriteBoundaryReasonCode.Values) | Should -Be $expected
            $script:UxWriteBoundaryDenyPrefix | Should -BeExactly 'UX_WRITE_BOUNDARY_BLOCKED:'
        }

        It 'denies a target with a forced code only while a run is active' {
            foreach ($forced in 'UX_BOUNDARY_PATH_FIELD_MISSING', 'UX_BOUNDARY_TARGET_NOT_DERIVABLE') {
                $target = @{ Path = 'fixture operand'; RelativePath = ''; AbsolutePath = ''; ForcedCode = $forced }

                (Get-FixtureDecision -Target @($target) -State 'no state').Decision | Should -BeExactly 'none'
                foreach ($state in 'run active with G3 not approved', 'G4 approved', 'state unreadable') {
                    $decision = Get-FixtureDecision -Target @($target) -State $state

                    $decision.Denied[0].Code | Should -BeExactly $forced -Because "the forced code applies at '$state'"
                    $decision.Reason.StartsWith("UX_WRITE_BOUNDARY_BLOCKED: $($forced):", [System.StringComparison]::Ordinal) | Should -BeTrue
                }
            }
        }

        It 'returns no decision for a call with no target' {
            foreach ($state in $script:StateRow.Keys) {
                (Get-FixtureDecision -Target @() -State $state).Decision | Should -BeExactly 'none'
            }
        }

        It 'reads a target given as an object' {
            $target = [pscustomobject] (Get-FixtureTarget -RelativePath $script:ClassPath.production)

            $decision = Get-FixtureDecision -Target @($target, $null) -State 'run active with G3 not approved'

            @($decision.Denied).Count | Should -Be 1
            $decision.Denied[0].Code | Should -BeExactly 'UX_BOUNDARY_PRODUCTION_BEFORE_G4'
        }
    }

    Context 'path classes' {
        It 'AC-28 classifies an overlapping path as production' {
            $path = 'shared/fixture-both/a.ts'

            Get-UxWriteBoundaryPathClass -Path $path -ProductionPattern $script:FixtureProduction -PreviewPattern $script:FixturePreview | Should -BeExactly 'production'
            $decision = Get-FixtureDecision -Target @(Get-FixtureTarget -RelativePath $path) -State 'G3 approved with G4 not approved'
            $decision.Denied[0].Code | Should -BeExactly 'UX_BOUNDARY_PRODUCTION_BEFORE_G4'
        }

        It 'AC-33 classifies a backslash path as <Class>' -ForEach @(
            @{ Class = 'preview'; Path = 'previews\fixture\a.html'; Absolute = '\synthetic-worktrees\fixture-app\previews\fixture\a.html' }
            @{ Class = 'production'; Path = 'src\fixture-app\a.ts'; Absolute = '\synthetic-worktrees\fixture-app\src\fixture-app\a.ts' }
            @{ Class = 'other'; Path = 'docs\fixture-notes.md'; Absolute = '\synthetic-worktrees\fixture-app\docs\fixture-notes.md' }
            @{ Class = 'receipt-store'; Path = ''; Absolute = '\synthetic-profiles\fixture-user\.drm-harness\ux-approval\fixture-key\fixture-flow\G2.json' }
        ) {
            $argument = @{ Path = $Path; AbsolutePath = $Absolute; ProductionPattern = $script:FixtureProduction; PreviewPattern = $script:FixturePreview; StoreRoot = $script:FixtureStore }

            Get-UxWriteBoundaryPathClass @argument | Should -BeExactly $Class
        }

        It "classifies a directory candidate that is a prefix of a pattern as that pattern's class" {
            $argument = @{ ProductionPattern = $script:FixtureProduction; PreviewPattern = $script:FixturePreview; DirectoryCandidate = $true }

            Get-UxWriteBoundaryPathClass -Path 'src' @argument | Should -BeExactly 'production'
            Get-UxWriteBoundaryPathClass -Path 'previews' @argument | Should -BeExactly 'preview'
            Get-UxWriteBoundaryPathClass -Path 'shared' @argument | Should -BeExactly 'production'
            Get-UxWriteBoundaryPathClass -Path 'docs' @argument | Should -BeExactly 'other'
            Get-UxWriteBoundaryPathClass -Path 'sr' @argument | Should -BeExactly 'other' -Because 'a prefix is compared by whole segments'
            $target = Get-FixtureTarget -RelativePath 'src' -Extra @{ DirectoryCandidate = $true }
            (Get-FixtureDecision -Target @($target) -State 'G3 approved with G4 not approved').Denied[0].Code | Should -BeExactly 'UX_BOUNDARY_PRODUCTION_BEFORE_G4'
        }

        It 'does not apply the prefix rule to a file-tool target' {
            $argument = @{ ProductionPattern = $script:FixtureProduction; PreviewPattern = $script:FixturePreview }

            Get-UxWriteBoundaryPathClass -Path 'src' @argument | Should -BeExactly 'other'
            Get-UxWriteBoundaryPathClass -Path 'previews' @argument | Should -BeExactly 'other'
            (Get-FixtureDecision -Target @(Get-FixtureTarget -RelativePath 'src') -State 'run active with G3 not approved').Decision | Should -BeExactly 'none'
        }

        It 'classifies a target with the outside-root marker as an other path at <State>' -ForEach @(
            @{ State = 'run active with G3 not approved' }
            @{ State = 'G3 approved with G4 not approved' }
            @{ State = 'G4 approved' }
        ) {
            # The fixture text would match a production pattern; the marker says it lies outside the worktree.
            $target = @{ Path = '/synthetic-elsewhere/src/fixture-app/a.ts'; RelativePath = 'src/fixture-app/a.ts'; AbsolutePath = '/synthetic-elsewhere/src/fixture-app/a.ts'; OutsideRoot = $true }

            (Get-FixtureDecision -Target @($target) -State $State).Decision | Should -BeExactly 'none'
            Get-UxWriteBoundaryPathClass -Path $target.RelativePath -AbsolutePath $target.AbsolutePath -OutsideRoot -ProductionPattern $script:FixtureProduction | Should -BeExactly 'other'
        }
    }

    Context 'unreadable state and profile' {
        It 'AC-30 names ux-state.json for <Case>' -ForEach @(
            @{ Case = 'an unreadable fixture state'; State = 'state unreadable' }
            @{ Case = 'an invalid fixture state'; State = 'state invalid' }
        ) {
            $target = @((Get-FixtureTarget -RelativePath $script:ClassPath.preview), (Get-FixtureTarget -RelativePath $script:ClassPath.other))

            $decision = Get-FixtureDecision -Target $target -State $State

            $decision.Reason.Contains($script:StateFile) | Should -BeTrue
            @($decision.Denied.Path) | Should -Be @($script:ClassPath.preview) -Because 'an other-class path is not denied'
            $decision.Reason.Contains($script:ClassPath.other) | Should -BeFalse
        }

        It 'denies every in-worktree target with UX_BOUNDARY_STATE_UNREADABLE when the fixture profile is unreadable and a run is active' {
            $inside = @('preview', 'production', 'other' | ForEach-Object { Get-FixtureTarget -RelativePath $script:ClassPath[$_] })
            $outside = @{ Path = '/synthetic-elsewhere/fixture.txt'; RelativePath = ''; AbsolutePath = '/synthetic-elsewhere/fixture.txt'; OutsideRoot = $true }

            foreach ($state in 'run active with G3 not approved', 'G3 approved with G4 not approved', 'G4 approved') {
                $decision = Get-FixtureDecision -Target ($inside + $outside) -State $state -Extra @{ ProfileUnreadable = $true }

                @($decision.Denied.Path) | Should -Be @($script:ClassPath.preview, $script:ClassPath.production, $script:ClassPath.other) -Because "every in-worktree target is denied at '$state'"
                @($decision.Denied.Code | Sort-Object -Unique) | Should -Be @('UX_BOUNDARY_STATE_UNREADABLE')
                $decision.Reason.StartsWith('UX_WRITE_BOUNDARY_BLOCKED: UX_BOUNDARY_STATE_UNREADABLE:', [System.StringComparison]::Ordinal) | Should -BeTrue
            }
            (Get-FixtureDecision -Target ($inside + $outside) -State 'no state' -Extra @{ ProfileUnreadable = $true }).Decision | Should -BeExactly 'none'
        }

        It 'keeps the internal-error code when the fixture profile is also unreadable' {
            $decision = Get-FixtureDecision -Target @(Get-FixtureTarget -RelativePath $script:ClassPath.other) -State 'internal error while a run is active' -Extra @{ ProfileUnreadable = $true }

            $decision.Denied[0].Code | Should -BeExactly 'UX_BOUNDARY_INTERNAL_ERROR'
        }

        It 'treats a fixture profile with <MalformedPattern> as unreadable' -ForEach @(
            @{ MalformedPattern = 'an empty pattern'; Pattern = '' }
            @{ MalformedPattern = 'a leading slash'; Pattern = '/src/fixture-app/**' }
            @{ MalformedPattern = 'a dot-dot segment'; Pattern = 'src/../fixture-app/**' }
            @{ MalformedPattern = 'an empty segment'; Pattern = 'src//fixture-app/**' }
        ) {
            $extra = @{ ProductionPattern = @('src/fixture-app/**', $Pattern) }

            $decision = Get-FixtureDecision -Target @(Get-FixtureTarget -RelativePath $script:ClassPath.other) -State 'G4 approved' -Extra $extra

            $decision.Decision | Should -BeExactly 'deny'
            $decision.Denied[0].Code | Should -BeExactly 'UX_BOUNDARY_STATE_UNREADABLE'
            Test-UxWriteBoundaryPatternMalformed -Pattern $Pattern | Should -BeTrue
            (Get-FixtureDecision -Target @(Get-FixtureTarget -RelativePath $script:ClassPath.other) -State 'no state' -Extra $extra).Decision | Should -BeExactly 'none'
        }
    }

    Context 'receipt store' {
        It 'AC-38 <Outcome> <Case>' -ForEach @(
            @{ Outcome = 'denies'; Case = 'the store root itself'; Absolute = '/synthetic-profiles/fixture-user/.drm-harness/ux-approval' }
            @{ Outcome = 'denies'; Case = 'a path below the store root'; Absolute = '/synthetic-profiles/fixture-user/.drm-harness/ux-approval/fixture-key/fixture-flow/G2.fixture.json' }
            @{ Outcome = 'denies'; Case = 'a path that reaches the store through a dot-dot segment'; Absolute = '/synthetic-profiles/fixture-user/fixture-folder/../.drm-harness/ux-approval/fixture-key' }
            @{ Outcome = 'does not deny'; Case = 'a sibling with a shared name prefix'; Absolute = '/synthetic-profiles/fixture-user/.drm-harness/ux-approval-fixture-sibling/a.json' }
            @{ Outcome = 'does not deny'; Case = 'the parent of the store root'; Absolute = '/synthetic-profiles/fixture-user/.drm-harness/fixture.txt' }
        ) {
            $target = @{ Path = $Absolute; RelativePath = ''; AbsolutePath = $Absolute; OutsideRoot = $true }

            foreach ($state in $script:StateRow.Keys) {
                $decision = Get-FixtureDecision -Target @($target) -State $state

                if ($Outcome -ceq 'denies') {
                    $decision.Denied[0].Code | Should -BeExactly 'UX_BOUNDARY_RECEIPT_STORE_WRITE' -Because "the store is protected at '$state'"
                    $decision.Reason.StartsWith('UX_WRITE_BOUNDARY_BLOCKED: UX_BOUNDARY_RECEIPT_STORE_WRITE:', [System.StringComparison]::Ordinal) | Should -BeTrue
                } else {
                    $decision.Decision | Should -BeExactly 'none' -Because "the path is outside the store at '$state'"
                }
            }
        }

        It 'has no receipt-store class when the store root is unknown' {
            Get-UxWriteBoundaryPathClass -Path '' -AbsolutePath $script:FixtureStore -StoreRoot '' | Should -BeExactly 'other'
        }
    }

    Context 'four approved gates' {
        It 'drops only the hidden-target code when every gate is approved: <Case>' -ForEach @(
            @{ Case = 'a hidden target is dropped'; Forced = 'UX_BOUNDARY_TARGET_NOT_DERIVABLE'; State = 'G4 approved'; Expected = $null }
            @{ Case = 'a missing path field is kept'; Forced = 'UX_BOUNDARY_PATH_FIELD_MISSING'; State = 'G4 approved'; Expected = 'UX_BOUNDARY_PATH_FIELD_MISSING' }
            @{ Case = 'an internal error is kept'; Forced = 'UX_BOUNDARY_INTERNAL_ERROR'; State = 'G4 approved'; Expected = 'UX_BOUNDARY_INTERNAL_ERROR' }
            @{ Case = 'a hidden target is kept with an unreadable profile'; Forced = 'UX_BOUNDARY_TARGET_NOT_DERIVABLE'; State = 'G4 approved'; Unreadable = $true; Expected = 'UX_BOUNDARY_TARGET_NOT_DERIVABLE' }
            @{ Case = 'a hidden target is kept with an unreadable state'; Forced = 'UX_BOUNDARY_TARGET_NOT_DERIVABLE'; State = 'state unreadable'; Expected = 'UX_BOUNDARY_TARGET_NOT_DERIVABLE' }
            @{ Case = 'a hidden target is kept with an invalid state'; Forced = 'UX_BOUNDARY_TARGET_NOT_DERIVABLE'; State = 'state invalid'; Expected = 'UX_BOUNDARY_TARGET_NOT_DERIVABLE' }
            @{ Case = 'a hidden target is kept after an internal error'; Forced = 'UX_BOUNDARY_TARGET_NOT_DERIVABLE'; State = 'internal error while a run is active'; Expected = 'UX_BOUNDARY_TARGET_NOT_DERIVABLE' }
            @{ Case = 'a hidden target in the store is kept'; Forced = 'UX_BOUNDARY_TARGET_NOT_DERIVABLE'; State = 'G4 approved'; InStore = $true; Expected = 'UX_BOUNDARY_RECEIPT_STORE_WRITE' }
        ) {
            $target = @{ Path = 'fixture operand'; AbsolutePath = if ($_['InStore']) { $script:FixtureStore } else { '' }; ForcedCode = $Forced }

            $decision = Get-FixtureDecision -Target @($target) -State $State -Extra @{ EveryGateApproved = $true; ProfileUnreadable = [bool] $_['Unreadable'] }

            if ($null -eq $Expected) { $decision.Decision | Should -BeExactly 'none' } else { @($decision.Denied.Code) | Should -Be @($Expected) }
        }
    }

    Context 'deny text' {
        It 'AC-27 lists the production path and omits the preview path' {
            $target = @((Get-FixtureTarget -RelativePath $script:ClassPath.preview), (Get-FixtureTarget -RelativePath $script:ClassPath.production))

            $decision = Get-FixtureDecision -Target $target -State 'G3 approved with G4 not approved'

            $decision.Decision | Should -BeExactly 'deny'
            @($decision.Denied.Path) | Should -Be @($script:ClassPath.production)
            $decision.Reason.Contains("$($script:ClassPath.production) (UX_BOUNDARY_PRODUCTION_BEFORE_G4)") | Should -BeTrue
            $decision.Reason.Contains($script:ClassPath.preview) | Should -BeFalse
        }

        It 'lists two denied targets each with its own code' {
            $target = @((Get-FixtureTarget -RelativePath $script:ClassPath.preview), (Get-FixtureTarget -RelativePath $script:ClassPath.production))

            $decision = Get-FixtureDecision -Target $target -State 'run active with G3 not approved'

            $decision.Reason.Contains("$($script:ClassPath.preview) (UX_BOUNDARY_PREVIEW_BEFORE_G3)") | Should -BeTrue
            $decision.Reason.Contains("$($script:ClassPath.production) (UX_BOUNDARY_PRODUCTION_BEFORE_G4)") | Should -BeTrue
            @($decision.Denied.Code) | Should -Be @('UX_BOUNDARY_PREVIEW_BEFORE_G3', 'UX_BOUNDARY_PRODUCTION_BEFORE_G4')
        }

        It 'AC-39 starts with the prefix and the first denied code in <Order>' -ForEach @(
            @{ Order = 'preview then production order'; First = 'preview'; Second = 'production'; Code = 'UX_BOUNDARY_PREVIEW_BEFORE_G3' }
            @{ Order = 'production then preview order'; First = 'production'; Second = 'preview'; Code = 'UX_BOUNDARY_PRODUCTION_BEFORE_G4' }
        ) {
            $target = @((Get-FixtureTarget -RelativePath $script:ClassPath[$First]), (Get-FixtureTarget -RelativePath $script:ClassPath[$Second]))

            $decision = Get-FixtureDecision -Target $target -State 'run active with G3 not approved'

            $decision.Reason.StartsWith("UX_WRITE_BOUNDARY_BLOCKED: $($Code):", [System.StringComparison]::Ordinal) | Should -BeTrue
            @($decision.Denied.Path) | Should -Be @($script:ClassPath[$First], $script:ClassPath[$Second])
        }
    }

    Context 'merged decision' {
        It 'merges the decisions of several fixture worktrees in call order' {
            $first = Get-FixtureDecision -Target @(Get-FixtureTarget -RelativePath $script:ClassPath.preview) -State 'G4 approved'
            $second = Get-FixtureDecision -Target @(Get-FixtureTarget -RelativePath $script:ClassPath.production) -State 'G3 approved with G4 not approved'
            $third = Get-FixtureDecision -Target @(Get-FixtureTarget -RelativePath $script:ClassPath.preview) -State 'state invalid'

            $merged = Join-UxWriteBoundaryDecision -Decision @($first, $second, $null, $third)

            $merged.Decision | Should -BeExactly 'deny'
            @($merged.Denied.Code) | Should -Be @('UX_BOUNDARY_PRODUCTION_BEFORE_G4', 'UX_BOUNDARY_STATE_UNREADABLE')
            $merged.Reason.StartsWith('UX_WRITE_BOUNDARY_BLOCKED: UX_BOUNDARY_PRODUCTION_BEFORE_G4:', [System.StringComparison]::Ordinal) | Should -BeTrue
            $merged.Reason.Contains("$($script:ClassPath.production) (UX_BOUNDARY_PRODUCTION_BEFORE_G4); $($script:ClassPath.preview) (UX_BOUNDARY_STATE_UNREADABLE)") | Should -BeTrue
        }

        It 'merges decisions with no denial into no decision' {
            $none = Get-FixtureDecision -Target @(Get-FixtureTarget -RelativePath $script:ClassPath.other) -State 'G4 approved'

            (Join-UxWriteBoundaryDecision -Decision @($none, $none)).Decision | Should -BeExactly 'none'
            (Join-UxWriteBoundaryDecision).Decision | Should -BeExactly 'none'
        }

        It 'classifies the fixture worktree root as a directory candidate above every pattern' {
            $argument = @{ Path = ''; AbsolutePath = $script:FixtureRoot; DirectoryCandidate = $true }

            Get-UxWriteBoundaryPathClass @argument -ProductionPattern $script:FixtureProduction -PreviewPattern $script:FixturePreview | Should -BeExactly 'production'
            Get-UxWriteBoundaryPathClass @argument -PreviewPattern $script:FixturePreview | Should -BeExactly 'preview'
            Get-UxWriteBoundaryPathClass @argument | Should -BeExactly 'other'
            Get-UxWriteBoundaryPathClass -Path '' -AbsolutePath $script:FixtureRoot -ProductionPattern $script:FixtureProduction | Should -BeExactly 'other' -Because 'a file-tool target is no directory candidate'
        }
    }

    Context 'purity' {
        It 'imports nothing and performs no I/O' {
            $code = Get-FixtureCode
            foreach ($forbidden in 'Set-Content', 'Add-Content', 'Out-File', 'New-Item', 'WriteAllText', 'WriteAllBytes', 'Import-Module', 'Get-Content', 'ReadAllText') {
                $code.Contains($forbidden) | Should -BeFalse -Because "the policy file must not use $forbidden"
            }
            $ast = [System.Management.Automation.Language.Parser]::ParseFile($script:PolicyPath, [ref] $null, [ref] $null)
            $dotSource = @($ast.FindAll({
                        param($node)
                        $node -is [System.Management.Automation.Language.CommandAst] -and $node.InvocationOperator -eq [System.Management.Automation.Language.TokenKind]::Dot
                    }, $true))

            $dotSource.Count | Should -Be 0 -Because 'the policy file dot-sources nothing'
        }

        It 'reads no environment variable for the store location' {
            $code = Get-FixtureCode

            foreach ($forbidden in '$env:', 'Env:', 'GetEnvironmentVariable') {
                $code.Contains($forbidden) | Should -BeFalse -Because "the policy file must not read the environment ($forbidden)"
            }
        }
    }
}
