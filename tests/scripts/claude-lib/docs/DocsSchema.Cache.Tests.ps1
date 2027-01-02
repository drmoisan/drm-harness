#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Cache tests of Get-DocsComposedSchemaSet in .claude/lib/docs/DocsSchema.psm1 (issue #1307).

.DESCRIPTION
    Proves that equal schema texts are composed once per module instance, that a changed text, name,
    or order is composed again, that a throw is not cached, and that a -Force import starts with an
    empty cache. Composition is observed through a module-scoped mock of Join-DocsSchemaText. Every
    schema text is in memory; no file is written.
#>

BeforeAll {
    $script:ModulePath = Join-Path -Path $PSScriptRoot -ChildPath '../../../../.claude/lib/docs/DocsSchema.psm1'
    Import-Module -Name $script:ModulePath -Force -ErrorAction Stop

    function Get-CacheSchemaSet {
        # A new ordered map on every call, so a hit can come only from equal content. Case makes the texts of
        # one test differ from the texts of every other test.
        param([Parameter(Mandatory)] [string] $Case)
        return [ordered]@{
            common = '{"$id":"urn:drm-copilot:docs:1.0.0:common","$defs":{"leaf":{"type":"string"}}}'
            first  = '{"type":"object","title":"' + $Case + '"}'
            second = '{"type":"array"}'
        }
    }
}

AfterAll {
    Remove-Module -Name DocsSchema, DocsSchemaWalk, DocsFinding, DocsJson, DiscoveryEncoding -Force -ErrorAction SilentlyContinue
}

Describe 'Get-DocsComposedSchemaSet cache (issue #1307)' {
    BeforeEach {
        Mock -CommandName Join-DocsSchemaText -ModuleName DocsSchema -MockWith { return @{ Text = $SchemaText; Value = @{ text = $SchemaText }; Findings = [object[]]@() } }
    }

    It 'DSC-SAME-TEXT returns the cached set for equal texts without a second composition' {
        # Act
        $first = Get-DocsComposedSchemaSet -SchemaSet (Get-CacheSchemaSet -Case 'same')
        $second = Get-DocsComposedSchemaSet -SchemaSet (Get-CacheSchemaSet -Case 'same')

        # Assert: one composition for each of the two non-common schemas.
        Should -Invoke -CommandName Join-DocsSchemaText -ModuleName DocsSchema -Times 2 -Exactly
        [object]::ReferenceEquals($first.Schemas, $second.Schemas) | Should -BeTrue
        @($second.Schemas.Keys) | Should -Be @('first', 'second')
    }

    It 'DSC-CHANGED-TEXT composes again when the text of <Name> changes' -ForEach @(@{ Name = 'common' }, @{ Name = 'first' }) {
        # Arrange
        $changed = Get-CacheSchemaSet -Case "text $Name"
        $changed[$Name] = $changed[$Name] + ' '

        # Act
        $before = Get-DocsComposedSchemaSet -SchemaSet (Get-CacheSchemaSet -Case "text $Name")
        $after = Get-DocsComposedSchemaSet -SchemaSet $changed

        # Assert
        Should -Invoke -CommandName Join-DocsSchemaText -ModuleName DocsSchema -Times 4 -Exactly
        $before.Schemas['first'].Text | Should -Not -BeNullOrEmpty
        $after.Schemas['first'].Text | Should -BeExactly $changed['first']
    }

    It 'DSC-CHANGED-NAME composes again when a name changes and the texts stay equal' {
        # Arrange
        $source = Get-CacheSchemaSet -Case 'name'
        $renamed = [ordered]@{ common = $source['common']; other = $source['first']; second = $source['second'] }

        # Act
        $null = Get-DocsComposedSchemaSet -SchemaSet $source
        $after = Get-DocsComposedSchemaSet -SchemaSet $renamed

        # Assert
        Should -Invoke -CommandName Join-DocsSchemaText -ModuleName DocsSchema -Times 4 -Exactly
        @($after.Schemas.Keys) | Should -Be @('other', 'second')
    }

    It 'DSC-CHANGED-ORDER composes again when the order changes' {
        # Arrange
        $source = Get-CacheSchemaSet -Case 'order'
        $reordered = [ordered]@{ common = $source['common']; second = $source['second']; first = $source['first'] }

        # Act
        $null = Get-DocsComposedSchemaSet -SchemaSet $source
        $after = Get-DocsComposedSchemaSet -SchemaSet $reordered

        # Assert
        Should -Invoke -CommandName Join-DocsSchemaText -ModuleName DocsSchema -Times 4 -Exactly
        @($after.Schemas.Keys) | Should -Be @('second', 'first')
    }

    It 'DSC-THROW-NOT-CACHED throws for a set with no common schema on every call' {
        # Arrange
        $set = [ordered]@{ first = '{"type":"object"}' }

        # Act and assert
        foreach ($call in 1..2) {
            { Get-DocsComposedSchemaSet -SchemaSet $set } | Should -Throw -ExpectedMessage '*DOCS_SCHEMA_UNKNOWN_KIND*' -Because "call $call has no common schema"
        }
        Should -Invoke -CommandName Join-DocsSchemaText -ModuleName DocsSchema -Times 0 -Exactly
    }
}

Describe 'DocsSchema cache lifetime (issue #1307)' {
    It 'DSC-FORCE-RESET starts with an empty cache after a -Force import' {
        # Arrange: the set is composed by the first module instance, and a new instance is then imported.
        $null = Get-DocsComposedSchemaSet -SchemaSet (Get-CacheSchemaSet -Case 'force')
        Import-Module -Name $script:ModulePath -Force -ErrorAction Stop
        Mock -CommandName Join-DocsSchemaText -ModuleName DocsSchema -MockWith { return @{ Text = $SchemaText; Value = @{}; Findings = [object[]]@() } }

        # Act
        $null = Get-DocsComposedSchemaSet -SchemaSet (Get-CacheSchemaSet -Case 'force')

        # Assert
        Should -Invoke -CommandName Join-DocsSchemaText -ModuleName DocsSchema -Times 2 -Exactly
    }
}
