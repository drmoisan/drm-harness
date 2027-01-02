#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Acceptance scenarios UX-01, UX-02, UX-03, and UX-15 of the gated UX workflow (issue #1330).

.DESCRIPTION
    The run starts from the synthetic fixture application and reaches the handoff in memory.
    Every approval, receipt, and Penpot response is a fixture, and every write goes to memory.
#>

BeforeAll {
    . (Join-Path $PSScriptRoot 'UxAcceptanceFixture.ps1')

    function Get-FixtureText {
        # Returns the text of one file of a run.
        param([hashtable] $File, [string] $Path)
        return [System.Text.Encoding]::UTF8.GetString($File[$Path])
    }
    function Get-FixtureAttribute {
        # Returns the values of one data attribute of an HTML text, in order.
        param([string] $Html, [string] $Name)
        return @([regex]::Matches($Html, "data-$Name=`"([^`"]+)`"") | ForEach-Object { $_.Groups[1].Value })
    }
    function Get-SkillSection {
        # Returns the text below one level-2 heading of a skill.
        param([string] $Skill, [string] $Heading)
        $text = [System.IO.File]::ReadAllText((Join-Path $script:AcceptanceRepoRoot ".claude/skills/$Skill/SKILL.md")).Replace("`r`n", "`n")
        $start = $text.IndexOf("`n## $Heading`n", [System.StringComparison]::Ordinal)
        $start | Should -BeGreaterOrEqual 0 -Because "the skill $Skill has the section $Heading"
        $end = $text.IndexOf("`n## ", $start + 4, [System.StringComparison]::Ordinal)
        return $text.Substring($start, $(if ($end -lt 0) { $text.Length } else { $end }) - $start)
    }
}

AfterAll { Restore-UxAcceptanceModule }

Describe 'UX acceptance: discovery to handoff' {
    It 'UX-01 brief separates facts from assumptions (fixture)' {
        # Arrange
        $run = Get-UxAcceptanceRun -Through ''
        $brief = Get-FixtureText -File $run.File -Path '.dev/ux/sample/brief.md'
        $label = @([regex]::Matches((Get-SkillSection -Skill 'ux-brief' -Heading 'Fact and Assumption Labels').Split('Add these marks')[0], '(?m)^- ([^:]+):') | ForEach-Object { $_.Groups[1].Value })
        $area = @([regex]::Matches((Get-SkillSection -Skill 'ux-brief' -Heading 'Brief Content'), '(?m)^\| ([^|]+?) \| [^|]*\? \|') | ForEach-Object { $_.Groups[1].Value })

        # Act
        $statement = @([regex]::Matches($brief, '(?m)^- ([^:]+): (.+)$'))
        $resolution = @([regex]::Matches($brief, '(?m)^\| ([^|]+?) \| (Resolved|Open): ([^|]+?) \|$'))
        $question = @($resolution | Where-Object { $_.Groups[2].Value -ceq 'Open' } | ForEach-Object { $_.Groups[3].Value })

        # Assert: each statement carries a label of the skill, and facts stand apart from assumptions.
        $label.Count | Should -Be 6
        @($statement | ForEach-Object { $_.Groups[1].Value } | Select-Object -Unique) | Should -BeExactly $label
        @($statement | Where-Object { $_.Groups[1].Value -ceq 'Assumption' -and $_.Groups[2].Value -cnotmatch 'Unverified assumption' }) | Should -BeNullOrEmpty
        # Assert: each observation cites an inspected file, and together they cover the three parts of the stack.
        $source = @($statement | Where-Object { $_.Groups[1].Value -ceq 'Observation' } | ForEach-Object { [regex]::Match($_.Groups[2].Value, '\(`([^`]+)`\)\.$').Groups[1].Value })
        foreach ($path in $source) { $run.File.ContainsKey($path) | Should -BeTrue -Because "the observation cites the inspected file '$path'" }
        @($source | ForEach-Object { $_.Split('/')[0..1] -join '/' }) | Should -BeExactly @('src/main', 'src/preload', 'src/renderer', 'sidecar/server.ts')
        # Assert: every area of the skill is resolved or open, and the open ones are the unresolved questions of the run.
        $area.Count | Should -BeGreaterThan 8
        @($resolution | ForEach-Object { $_.Groups[1].Value }) | Should -BeExactly $area
        $question | Should -BeExactly $run.State.remaining_questions
        $question | Should -Match '\?$'
    }

    It 'UX-02 drives G1 to G4 and hands off the approved scope (fixture) on <_>' -ForEach 'claude', 'codex' {
        # Arrange
        $run = Get-UxAcceptanceRun -Through '' -Repository (Get-UxApprovalRepositoryKey -RepositoryRoot $script:AcceptanceRoot)
        $store = @{}
        $byteReader = { param($Path) if ($store.ContainsKey($Path.Replace('\', '/'))) { return , ([byte[]] $store[$Path.Replace('\', '/')]) } return $null }.GetNewClosure()
        $lister = { param($Path) $folder = $Path.Replace('\', '/') + '/'; return @($store.Keys | Where-Object { $_.StartsWith($folder) } | ForEach-Object { $_.Substring($folder.Length) }) }.GetNewClosure()
        $userProfile = $script:AcceptanceUserProfile
        $profileResolver = { $userProfile }.GetNewClosure()
        $lookup = Get-UxApprovalReceiptLookup -RepositoryRoot $script:AcceptanceRoot -Repository $run.State.repository -WorkflowSlug 'sample' -ByteReader $byteReader -ProfileResolver $profileResolver
        $application = (Get-UxApplicationProfile -SelectionPath '.dev/ux/application-profile.json' -ProfileRoot '.claude/lib/ux-workflow/profiles' -ByteReader (Get-UxFixtureReader -File $run.File)).Profile

        foreach ($approval in $run.Data.approvals) {
            $gate = $approval.gate
            # The gate is ready on concrete material: files and captures, and no description in place of them.
            $material = New-UxApprovalManifest -Gate $gate -WorkflowSlug 'sample' -EvidencePaths $approval.evidence -ByteReader (Get-UxFixtureReader -File $run.File)
            $run.File["review/$gate-1.manifest.json"] = $material.Text
            $ready = Test-UxGateReadiness -State $run.State -Gate $gate -ManifestPath "review/$gate-1.manifest.json" -ByteReader (Get-UxFixtureReader -File $run.File) -Profile $application
            $ready.Ready | Should -BeTrue -Because "$gate is ready: $($ready.NextAction)"

            # Act: the owner prompt is captured, and the approval refers to the stored receipt.
            $at = ($run.Data.receipts | Where-Object { $_.gate -ceq $gate }).recorded_at
            $captured = Invoke-UxAcceptanceCapture -Runtime $_ -Payload (Get-UxAcceptancePromptPayload -Runtime $_ -Argument "$gate $($approval.option)") -Run $run -Store $store -At $at
            $captured.ExitCode | Should -Be 0
            $found = Find-UxApprovalReceipt -Gate $gate -Option $approval.option -RepositoryRoot $script:AcceptanceRoot -Workflow 'sample' -Now ([datetimeoffset]::Parse($approval.approved_at, [cultureinfo]::InvariantCulture).UtcDateTime) -ByteReader $byteReader -DirectoryLister $lister -ProfileResolver $profileResolver
            $found.Status | Should -BeExactly 'Found' -Because "$gate has a stored receipt: $($found.Reason)"
            $captured.Output.Contains("receipt_sha256 $($found.Receipt.receipt_sha256)") | Should -BeTrue
            Add-UxAcceptanceApproval -Run $run -Gate $gate -Receipt @{ receipt_sha256 = $found.Receipt.receipt_sha256; session = $found.Receipt.session_id; recorded_at = $found.Receipt.created_at; expires_at = $found.Receipt.expires_at }

            # Assert: the record is valid at record time and is bound to the reviewed material.
            $check = Get-UxAcceptanceApprovalCheck -Run $run -Gate $gate -Override @{ ReceiptLookup = $lookup; Clock = (Get-UxFixtureClock -At $approval.approved_at); AtRecordTime = $true }
            $check.Valid | Should -BeTrue -Because "$gate is recorded: $($check.ReasonCode) $($check.Detail)"
            $run.Record[$gate].manifest_sha256 | Should -BeExactly $material.Sha256
        }
        $handoff = Invoke-UxAcceptanceHandoff -Run $run -ReceiptLookup $lookup

        # Assert: the entry cites each approved option, record, and manifest, and each approved artifact.
        $handoff.ErrorText | Should -BeExactly ''
        $handoff.ExitCode | Should -Be 0
        $entry = [System.Text.Encoding]::UTF8.GetString($handoff.EntryByte)
        foreach ($gate in $script:AcceptanceGate) {
            $entry.Contains("- ${gate}: option ``$($run.Record[$gate].option)``, approved at $($run.Record[$gate].approved_at)") | Should -BeTrue -Because "$gate is cited"
            $entry.Contains($run.Record[$gate].manifest_sha256) | Should -BeTrue -Because "the manifest of $gate is cited"
        }
        foreach ($path in $run.Data.approvals.evidence) {
            $sha256 = [System.Convert]::ToHexString([System.Security.Cryptography.SHA256]::HashData([byte[]] $run.File[$path])).ToLowerInvariant()
            $entry.Contains("``$path``, SHA-256 ``$sha256``") | Should -BeTrue -Because "$path is cited with its hash"
        }
        foreach ($path in '.dev/ux/sample/alternatives/structure-hub/index.html', '.dev/ux/sample/alternatives/visual-dense/index.html') { $entry.Contains($path) | Should -BeFalse -Because "$path was not approved" }
    }

    It 'UX-02 writes fixture receipts only to the in-memory seam on <_>' -ForEach 'claude', 'codex' {
        # Arrange
        $run = Get-UxAcceptanceRun -Through ''
        $store = @{}
        $root = "$($script:AcceptanceUserProfile)/.drm-harness/ux-approval/$(Get-UxApprovalRepositoryKey -RepositoryRoot $script:AcceptanceRoot)/sample/"
        $before = @($run.File.Keys)

        # Act
        foreach ($approval in $run.Data.approvals) { $null = Invoke-UxAcceptanceCapture -Runtime $_ -Payload (Get-UxAcceptancePromptPayload -Runtime $_ -Argument "$($approval.gate) $($approval.option)") -Run $run -Store $store -At $approval.approved_at }

        # Assert
        $store.Count | Should -Be 4
        foreach ($path in $store.Keys) {
            $path.StartsWith($root, [System.StringComparison]::Ordinal) | Should -BeTrue -Because "$path lies in the fixture store"
            Test-Path -LiteralPath $path | Should -BeFalse -Because "$path exists in memory only"
        }
        @($run.File.Keys) | Should -BeExactly $before
    }

    It 'UX-15 reuses a shared foundation with its own approval (fixture)' {
        # Arrange: the foundation has its own record, and the new workflow reuses it at G3.
        $run = Get-UxAcceptanceRun
        $foundation = $run.Data.shared_foundation
        Add-UxAcceptanceApproval -Run $run -Gate $foundation.gate -Approval $foundation -Receipt $foundation.receipt -Foundation
        $path = @($run.Foundation.Keys)[0]
        $visual = $run.Data.approvals | Where-Object { $_.gate -ceq 'G3' }
        $visual.reuses = @(@{ workflow_slug = $foundation.workflow_slug; gate = $foundation.gate; approval_record_path = $path; manifest_sha256 = $run.Foundation[$path].manifest_sha256 })
        Add-UxAcceptanceApproval -Run $run -Gate 'G3'
        $run.State.stage = 'complete'

        # Act
        $reused = Invoke-UxAcceptanceHandoff -Run $run
        $run.State.gates.G3.status = 'in_review'
        $unreviewed = Invoke-UxAcceptanceHandoff -Run $run
        $run.State.gates.G3.status = 'approved'
        $run.File[$foundation.evidence[0]] = 'changed after the approval'
        $changed = Get-UxAcceptanceApprovalCheck -Run $run -Gate 'G3'

        # Assert: the entry cites the foundation with its own approval beside the decision of this workflow.
        $reused.ExitCode | Should -Be 0 -Because $reused.ErrorText
        $entry = [System.Text.Encoding]::UTF8.GetString($reused.EntryByte)
        $entry.Contains("- G3 reuses the shared foundation ``$path``: workflow ``shared-foundation``, gate G3, option ``foundation-first``, approved at 2026-12-30T10:10:00Z") | Should -BeTrue
        $entry.Contains('- G3: option `visual-quiet`') | Should -BeTrue
        # Assert: the foundation does not replace the review of this workflow, and a changed foundation is not reused.
        $unreviewed.ExitCode | Should -Be 1
        $unreviewed.ErrorText.StartsWith('UX_HANDOFF_REFUSED: UPSTREAM_GATE_NOT_CURRENT: ', [System.StringComparison]::Ordinal) | Should -BeTrue -Because $unreviewed.ErrorText
        $changed.ReasonCode | Should -BeExactly 'REUSE_INVALID'
    }
}

Describe 'UX acceptance: alternatives' {
    BeforeAll {
        $script:Structure = 'structure-steps', 'structure-hub', 'structure-combined'
        $script:Visual = 'visual-quiet', 'visual-dense'
    }

    BeforeEach {
        Initialize-CaptureFixture
        $script:File = Get-UxAcceptanceFile
        foreach ($path in @($script:File.Keys | Where-Object { $_.EndsWith('.png') })) { $script:File.Remove($path) }
    }

    It 'UX-03 alternatives are inspectable outputs (fixture)' {
        # Act: each alternative is captured at both sizes, with the browser replaced by the fixture.
        $capture = @{}
        foreach ($id in $script:Structure + $script:Visual) {
            $capture[$id] = Invoke-FixtureCapture -Override @{
                WorkflowSlug = 'sample'; AlternativeId = $id; SourcePath = @(".dev/ux/sample/alternatives/$id/index.html")
                Viewport = @(@{ name = 'desktop'; width = 1440; height = 900 }, @{ name = 'narrow'; width = 390; height = 844 })
            }
        }
        $html = @{}
        foreach ($id in $capture.Keys) { $html[$id] = Get-FixtureText -File $script:File -Path ".dev/ux/sample/alternatives/$id/index.html" }

        # Assert: each alternative has one source and two captures with the content that a manifest binds.
        foreach ($id in $capture.Keys) {
            $capture[$id].Failures | Should -BeNullOrEmpty
            @($capture[$id].Entries.kind) | Should -BeExactly @('html-source', 'png-capture', 'png-capture')
            foreach ($entry in $capture[$id].Entries) { (Get-UxEvidenceSha256 -Bytes $script:File[$entry.path]) | Should -BeExactly $entry.sha256 }
            (New-UxApprovalManifest -Gate 'G2' -WorkflowSlug 'sample' -EvidencePaths @($capture[$id].Entries.path) -ByteReader (Get-UxFixtureReader -File $script:File)).Sha256 | Should -MatchExactly '^[0-9a-f]{64}$'
        }
        # Assert: structures differ in the order of the work, for the same tasks and content.
        @($script:Structure | ForEach-Object { (Get-FixtureAttribute -Html $html[$_] -Name 'step') -join ' ' } | Select-Object -Unique).Count | Should -Be $script:Structure.Count
        foreach ($name in 'task', 'content') { @($html.Values | ForEach-Object { (Get-FixtureAttribute -Html $_ -Name $name) -join ' ' } | Select-Object -Unique).Count | Should -Be 1 -Because "every alternative shows the same $name" }
        # Assert: visual alternatives keep the selected structure and differ in their style.
        foreach ($id in $script:Visual) { Get-FixtureAttribute -Html $html[$id] -Name 'step' | Should -BeExactly (Get-FixtureAttribute -Html $html['structure-combined'] -Name 'step') }
        @($script:Visual | ForEach-Object { [regex]::Match($html[$_], '(?s)<style>(.*?)</style>').Groups[1].Value } | Select-Object -Unique).Count | Should -Be 2
    }
}
