#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Tests of the pure Bash write-target extraction of the UX write boundary, over both copies (issue #1327).

.DESCRIPTION
    Every command, working directory, and profile path is a synthetic fixture. Each command text is
    passed to the function under test, which reads it with the scan file and the command scanner of
    the same hook folder and is pure: no command is run, and no file is created or read apart from
    the file under test and its words file, which are parsed for the two text checks.
#>

Describe 'ux-write-boundary-command.ps1 in <Copy>' -ForEach @(
    @{ Copy = '.claude/hooks' }
    @{ Copy = '.codex/hooks' }
) {
    BeforeAll {
        $script:RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot '../../..')).Path
        $script:CommandPath = Join-Path $script:RepoRoot "$Copy/ux-write-boundary-command.ps1"
        $script:WordsPath = Join-Path $script:RepoRoot "$Copy/ux-write-boundary-command-words.ps1"
        . (Join-Path $script:RepoRoot "$Copy/hook-command-scanner.ps1")
        . (Join-Path $script:RepoRoot "$Copy/ux-write-boundary-command-scan.ps1")
        . (Join-Path $script:RepoRoot "$Copy/ux-write-boundary-command-structure.ps1")
        . $script:WordsPath
        . $script:CommandPath

        $script:FixtureCwd = '/synthetic-worktrees/fixture-app'
        $script:FixtureProfile = '/synthetic-profiles/fixture-user'

        function Get-FixtureWriteTarget {
            <# .SYNOPSIS Scan a fixture command text and return the result of the function under test. #>
            param([string] $Command, [string] $Cwd = $script:FixtureCwd, [string] $ProfilePath = $script:FixtureProfile)
            return Get-UxWriteBoundaryCommandTarget -CommandText $Command -Cwd $Cwd -ProfilePath $ProfilePath
        }

        function Get-FixtureCode {
            <# .SYNOPSIS Return the comment-stripped token text of the file under test, or of another file. #>
            param([string] $Path = $script:CommandPath)
            $token = $null
            $null = [System.Management.Automation.Language.Parser]::ParseFile($Path, [ref] $token, [ref] $null)
            return (@($token | Where-Object { $_.Kind -ne [System.Management.Automation.Language.TokenKind]::Comment }) | ForEach-Object { $_.Text }) -join ' '
        }
    }

    Context 'modelled write commands' {
        It 'returns the literal target of <Command>' -ForEach @(
            @{ Command = 'the > redirection'; Text = 'echo fixture > out/fixture.txt'; Expected = @('out/fixture.txt') }
            @{ Command = 'the >> redirection'; Text = 'echo fixture >> out/fixture.log'; Expected = @('out/fixture.log') }
            @{ Command = 'cp'; Text = 'cp fixture-a.txt out/fixture-b.txt'; Expected = @('out/fixture-b.txt') }
            @{ Command = 'mv'; Text = 'mv fixture-a.txt out/fixture-b.txt'; Expected = @('fixture-a.txt', 'out/fixture-b.txt') }
            @{ Command = 'tee'; Text = 'echo fixture | tee -a out/fixture.log'; Expected = @('out/fixture.log') }
            @{ Command = 'sed -i'; Text = 'sed -i s/fixture-a/fixture-b/ src/fixture.ts'; Expected = @('src/fixture.ts') }
            @{ Command = 'touch'; Text = 'touch src/fixture.ts'; Expected = @('src/fixture.ts') }
            @{ Command = 'mkdir'; Text = 'mkdir -p src/fixture-folder'; Expected = @('src/fixture-folder') }
            @{ Command = 'rm'; Text = 'rm -rf src/fixture-folder'; Expected = @('src/fixture-folder') }
        ) {
            $result = Get-FixtureWriteTarget -Command $Text

            @($result.Target.Path) | Should -Be @($Expected | ForEach-Object { "$($script:FixtureCwd)/$_" })
            @($result.Target.Operand) | Should -Be $Expected
            @($result.Unresolvable).Count | Should -Be 0
            @($result.Uncovered).Count | Should -Be 0
        }

        It 'returns the destination of cp and not its source' {
            $result = Get-FixtureWriteTarget -Command 'cp -r fixture-source-a fixture-source-b out/fixture-destination'
            $byOption = Get-FixtureWriteTarget -Command 'cp -t out/fixture-destination fixture-source-a'

            @($result.Target.Operand) | Should -Be @('out/fixture-destination')
            @($byOption.Target.Operand) | Should -Be @('out/fixture-destination')
            @((Get-FixtureWriteTarget -Command 'cp fixture-source-a').Target).Count | Should -Be 0 -Because 'a cp with one operand names no destination'
        }

        It 'returns both operands of mv' {
            $result = Get-FixtureWriteTarget -Command 'mv src/fixture-a.ts previews/fixture-a.ts'

            @($result.Target.Operand) | Should -Be @('src/fixture-a.ts', 'previews/fixture-a.ts')
            @($result.Target.Command | Sort-Object -Unique) | Should -Be @('mv')
        }

        It 'returns two operands of one command in call order' {
            $result = Get-FixtureWriteTarget -Command 'touch src/fixture-b.ts src/fixture-a.ts && rm out/fixture-c.txt > out/fixture.log'

            @($result.Target.Operand) | Should -Be @('src/fixture-b.ts', 'src/fixture-a.ts', 'out/fixture.log', 'out/fixture-c.txt')
        }

        It 'returns no target for <Command>' -ForEach @(
            @{ Command = 'sed without -i'; Text = 'sed s/fixture-a/fixture-b/ src/fixture.ts' }
            @{ Command = 'cat of a governed path'; Text = 'cat src/fixture-app/fixture.ts' }
            @{ Command = 'grep with a file operand'; Text = 'grep -n fixture src/fixture-app/fixture.ts' }
            @{ Command = 'a file descriptor duplication'; Text = 'echo fixture 2>&1' }
            @{ Command = 'an input redirection'; Text = 'sort < src/fixture.txt' }
            @{ Command = 'an empty command'; Text = '' }
        ) {
            $result = Get-FixtureWriteTarget -Command $Text

            @($result.Target).Count | Should -Be 0
            @($result.Unresolvable).Count | Should -Be 0
            @($result.Uncovered).Count | Should -Be 0
        }

        It 'reads the sed script from an option and every operand as a file' {
            $result = Get-FixtureWriteTarget -Command 'sed -i.bak -e s/fixture-a/fixture-b/ src/fixture-a.ts src/fixture-b.ts'
            $cluster = Get-FixtureWriteTarget -Command 'sed -ni s/fixture-a/fixture-b/p src/fixture-c.ts'

            @($result.Target.Operand) | Should -Be @('src/fixture-a.ts', 'src/fixture-b.ts')
            @($cluster.Target.Operand) | Should -Be @('src/fixture-c.ts')
        }

        It 'skips option values and honors the end-of-options marker' {
            @((Get-FixtureWriteTarget -Command 'touch -r fixture-reference.txt src/fixture.ts').Target.Operand) | Should -Be @('src/fixture.ts')
            @((Get-FixtureWriteTarget -Command 'mkdir -m 755 src/fixture-folder').Target.Operand) | Should -Be @('src/fixture-folder')
            @((Get-FixtureWriteTarget -Command 'rm -- -fixture-file').Target.Operand) | Should -Be @('-fixture-file')
        }

        It 'reads a command behind a prefix word, an assignment, or a path' {
            foreach ($text in 'sudo rm src/fixture.ts', 'FIXTURE=1 rm src/fixture.ts', 'env FIXTURE=1 rm src/fixture.ts', '/bin/rm src/fixture.ts') {
                @((Get-FixtureWriteTarget -Command $text).Target.Operand) | Should -Be @('src/fixture.ts') -Because "'$text' runs rm"
            }
        }

        It 'reads a redirection with a file descriptor, an attached operand, and a quoted operand' {
            @((Get-FixtureWriteTarget -Command 'echo fixture 2> out/fixture-err.log').Target.Operand) | Should -Be @('out/fixture-err.log')
            @((Get-FixtureWriteTarget -Command 'echo fixture >out/fixture.txt').Target.Operand) | Should -Be @('out/fixture.txt')
            @((Get-FixtureWriteTarget -Command 'echo fixture > "out/fixture file.txt"').Target.Operand) | Should -Be @('out/fixture file.txt')
            @((Get-FixtureWriteTarget -Command 'echo "fixture > text" > out/fixture.txt').Target.Operand) | Should -Be @('out/fixture.txt')
        }

        It 'returns the target of an attached redirection: <Form>' -ForEach @(
            @{ Form = 'the > operator after a word'; Text = 'echo fixture>out/fixture.txt'; Expected = @('out/fixture.txt') }
            @{ Form = 'the >> operator after a word'; Text = 'echo fixture>>out/fixture.log'; Expected = @('out/fixture.log') }
            @{ Form = 'a word that ends in a digit'; Text = 'echo fixture2>out/fixture.txt'; Expected = @('out/fixture.txt') }
            @{ Form = 'two operators in one word'; Text = 'echo fixture>out/fixture-a.txt>out/fixture-b.txt'; Expected = @('out/fixture-a.txt', 'out/fixture-b.txt') }
            @{ Form = 'a quoted word before the operator'; Text = 'echo "fixture text">out/fixture.txt'; Expected = @('out/fixture.txt') }
            @{ Form = 'a quoted operand after the operator'; Text = 'echo fixture>"out/fixture file.txt"'; Expected = @('out/fixture file.txt') }
        ) {
            $result = Get-FixtureWriteTarget -Command $Text

            @($result.Target.Operand) | Should -Be $Expected
            @($result.Target.Command | Sort-Object -Unique) | Should -Be @('redirection')
            @($result.Unresolvable).Count | Should -Be 0
        }

        It 'keeps a descriptor prefix at the start of a word' {
            $result = Get-FixtureWriteTarget -Command 'rm src/fixture-a.ts 2>out/fixture-err.log'

            @($result.Target.Operand) | Should -Be @('out/fixture-err.log', 'src/fixture-a.ts')
            @($result.Unresolvable).Count | Should -Be 0
        }

        It 'keeps the operand of rm beside an attached redirection' {
            $result = Get-FixtureWriteTarget -Command 'rm src/fixture-a.ts>out/fixture.log'

            @($result.Target.Operand) | Should -Be @('out/fixture.log', 'src/fixture-a.ts')
            @($result.Target.Command) | Should -Be @('redirection', 'rm')
        }

        It 'returns no target for a > that is not an operator: <Form>' -ForEach @(
            @{ Form = 'a double-quoted argument'; Text = 'echo "fixture>out/fixture.txt"' }
            @{ Form = 'a single-quoted argument'; Text = 'echo ''fixture>>out/fixture.txt''' }
            @{ Form = 'a quoted arrow in a message'; Text = 'git commit -m "fixture -> text"' }
            @{ Form = 'an escaped operator'; Text = 'echo fixture\>out/fixture.txt' }
            @{ Form = 'an attached descriptor duplication'; Text = 'echo fixture>&2' }
            @{ Form = 'a closed descriptor'; Text = 'echo fixture >&-' }
        ) {
            $result = Get-FixtureWriteTarget -Command $Text

            @($result.Target).Count | Should -Be 0
            @($result.Unresolvable).Count | Should -Be 0
            @($result.Uncovered).Count | Should -Be 0
        }

        It 'returns exactly the targets of <Form>' -ForEach @(
            @{ Form = 'a leading redirection'; Text = '>out/fixture.log rm src/fixture.ts'; Expected = @('out/fixture.log', 'src/fixture.ts') }
            @{ Form = 'a redirection between env and the command'; Text = 'env >out/fixture.log rm src/fixture.ts'; Expected = @('out/fixture.log', 'src/fixture.ts') }
            @{ Form = 'a heredoc operator after a redirection operand'; Text = "cat >src/fixture.ts<<FIXTURE`nfixture text`nFIXTURE"; Expected = @('src/fixture.ts') }
            @{ Form = 'an attached input redirection'; Text = 'cat >src/fixture.ts<fixture-in.txt'; Expected = @('src/fixture.ts') }
            @{ Form = 'an attached here-string beside tee'; Text = 'tee src/fixture.ts<<<fixture'; Expected = @('src/fixture.ts') }
            @{ Form = 'a spaced here-string beside tee'; Text = 'tee src/fixture.ts <<<fixture'; Expected = @('src/fixture.ts') }
            @{ Form = 'a spaced input redirection beside tee'; Text = 'tee src/fixture.ts < fixture-in.txt'; Expected = @('src/fixture.ts') }
            @{ Form = 'a quoted input character before a redirection'; Text = 'echo "<" >out/fixture.txt'; Expected = @('out/fixture.txt') }
            @{ Form = 'the descriptor-join operator before a file name'; Text = 'echo fixture >&out/fixture.log'; Expected = @('out/fixture.log') }
            @{ Form = 'the attached descriptor-join operator before a file name'; Text = 'echo fixture>&out/fixture.log'; Expected = @('out/fixture.log') }
            @{ Form = 'an operand after a descriptor duplication'; Text = 'rm 2>&1 src/fixture.ts'; Expected = @('src/fixture.ts') }
            @{ Form = 'an operand after the appending both-streams operator'; Text = 'rm &>>out/fixture.log src/fixture.ts'; Expected = @('out/fixture.log', 'src/fixture.ts') }
            @{ Form = 'a modelled command name after the both-streams operator'; Text = 'echo fixture &>out/fixture.log rm src/fixture.ts'; Expected = @('out/fixture.log', 'src/fixture.ts') }
            @{ Form = 'the read-write operator with a descriptor'; Text = 'touch src/fixture.ts 3<>out/fixture.lock'; Expected = @('out/fixture.lock', 'src/fixture.ts') }
        ) {
            $result = Get-FixtureWriteTarget -Command $Text

            @($result.Target.Operand) | Should -Be $Expected
            @($result.Unresolvable).Count | Should -Be 0
        }
    }

    Context 'operand resolution' {
        It 'resolves a relative operand against the fixture cwd' {
            $result = Get-FixtureWriteTarget -Command 'touch src/fixture.ts' -Cwd '/synthetic-worktrees/fixture-app/packages/fixture-web/'

            @($result.Target.Path) | Should -Be @('/synthetic-worktrees/fixture-app/packages/fixture-web/src/fixture.ts')
        }

        It 'keeps an absolute operand' {
            $result = Get-FixtureWriteTarget -Command 'touch /synthetic-elsewhere/fixture.ts'

            @($result.Target.Path) | Should -Be @('/synthetic-elsewhere/fixture.ts')
            @($result.Target.Operand) | Should -Be @('/synthetic-elsewhere/fixture.ts')
        }

        It 'marks <Kind> as unresolvable' -ForEach @(
            @{ Kind = 'a variable'; Text = 'rm $FIXTURE_DIR/fixture.ts'; Expected = 'variable'; Operand = '$FIXTURE_DIR/fixture.ts' }
            @{ Kind = 'a command substitution'; Text = 'rm $(cat fixture-list.txt)'; Expected = 'substitution'; Operand = '' }
            @{ Kind = 'a glob'; Text = 'rm src/*.ts'; Expected = 'glob'; Operand = 'src/*.ts' }
            @{ Kind = 'a relative operand after a cd in the same command'; Text = 'cd src && rm fixture.ts'; Expected = 'relative-after-cd'; Operand = 'fixture.ts' }
            @{ Kind = 'a redirection to a variable'; Text = 'echo fixture > $FIXTURE_OUT'; Expected = 'variable'; Operand = '$FIXTURE_OUT' }
            @{ Kind = 'a backtick substitution in a quoted operand'; Text = 'touch "fixture-`date`.txt"'; Expected = 'substitution'; Operand = '' }
            @{ Kind = 'a brace expansion'; Text = 'rm src/{fixture-a,fixture-b}.ts'; Expected = 'substitution'; Operand = '' }
            @{ Kind = 'another user''s home directory'; Text = 'touch ~fixture-user/fixture.txt'; Expected = 'variable'; Operand = '~fixture-user/fixture.txt' }
        ) {
            $result = Get-FixtureWriteTarget -Command $Text

            @($result.Target).Count | Should -Be 0
            @($result.Unresolvable).Count | Should -BeGreaterThan 0
            $result.Unresolvable[0].Kind | Should -BeExactly $Expected
            $result.Unresolvable[0].Operand | Should -BeExactly $Operand
        }

        It 'marks a redirection as unresolvable when its operand is <Form>' -ForEach @(
            @{ Form = 'a command substitution'; Text = 'echo fixture > $(echo fixture-name)' }
            @{ Form = 'a backtick substitution'; Text = 'echo fixture > `echo fixture-name`' }
            @{ Form = 'behind the >| operator'; Text = 'echo fixture >| out/fixture.txt' }
            @{ Form = 'absent'; Text = 'echo fixture >' }
        ) {
            $result = Get-FixtureWriteTarget -Command $Text

            @($result.Target).Count | Should -Be 0
            @($result.Unresolvable | Where-Object { $_.Command -ceq 'redirection' -and $_.Kind -ceq 'substitution' -and $_.Operand -ceq '' }).Count | Should -Be 1 -Because 'the operand is not in the segment, so the target is not derivable'
        }

        It 'marks an attached redirection as unresolvable when its operand is <Form>' -ForEach @(
            @{ Form = 'a variable'; Text = 'echo fixture>$FIXTURE_OUT'; Kind = 'variable'; Operand = '$FIXTURE_OUT' }
            @{ Form = 'a glob'; Text = 'echo fixture>out/*.txt'; Kind = 'glob'; Operand = 'out/*.txt' }
            @{ Form = 'absent'; Text = 'echo fixture>'; Kind = 'substitution'; Operand = '' }
            @{ Form = 'a variable after the descriptor-join operator'; Text = 'echo fixture>&$FIXTURE_FD'; Kind = 'variable'; Operand = '$FIXTURE_FD' }
        ) {
            $result = Get-FixtureWriteTarget -Command $Text

            @($result.Target).Count | Should -Be 0
            @($result.Unresolvable | Where-Object { $_.Command -ceq 'redirection' -and $_.Kind -ceq $Kind -and $_.Operand -ceq $Operand }).Count | Should -Be 1 -Because 'the attached operator is read as the spaced one is'
        }

        It 'fails closed for a record without scan text' {
            $attached = Get-UxWriteBoundaryCommandTarget -Segment @([pscustomobject]@{ Tokens = @('echo', 'fixture>out/fixture.txt'); Fixture = $true }) -Cwd $script:FixtureCwd -ProfilePath $script:FixtureProfile
            $plain = Get-UxWriteBoundaryCommandTarget -Segment @([pscustomobject]@{ Tokens = @('touch', 'src/fixture.ts'); Fixture = $true }) -Cwd $script:FixtureCwd -ProfilePath $script:FixtureProfile

            @($attached.Target).Count | Should -Be 0
            @($attached.Unresolvable | Where-Object { $_.Command -ceq 'redirection' -and $_.Kind -ceq 'substitution' -and $_.Operand -ceq '' }).Count | Should -Be 1 -Because 'the quote state of the token is not known'
            @($attached.Unresolvable).Count | Should -Be 1
            @($plain.Target.Operand) | Should -Be @('src/fixture.ts')
            @($plain.Unresolvable).Count | Should -Be 0
        }

        It 'resolves an absolute operand after cd' {
            $result = Get-FixtureWriteTarget -Command 'cd src && rm /synthetic-worktrees/fixture-app/src/fixture.ts'

            @($result.Target.Path) | Should -Be @('/synthetic-worktrees/fixture-app/src/fixture.ts')
            @($result.Unresolvable).Count | Should -Be 0
        }

        It 'expands a tilde operand through the fixture profile path' {
            $result = Get-FixtureWriteTarget -Command 'touch ~/.drm-harness/ux-approval/fixture.json && rm -r ~'

            @($result.Target.Path) | Should -Be @('/synthetic-profiles/fixture-user/.drm-harness/ux-approval/fixture.json', '/synthetic-profiles/fixture-user')
        }

        It 'marks an operand as unresolvable when its base is unknown' {
            $tilde = Get-FixtureWriteTarget -Command 'touch ~/fixture.txt' -ProfilePath ''
            $relative = Get-FixtureWriteTarget -Command 'touch fixture.txt' -Cwd ''

            $tilde.Unresolvable[0].Kind | Should -BeExactly 'unknown-base'
            $relative.Unresolvable[0].Kind | Should -BeExactly 'unknown-base'
            @($tilde.Target).Count + @($relative.Target).Count | Should -Be 0
        }

        It 'marks the targets of mkdir, rm, cp, and mv as directory candidates' {
            foreach ($text in 'mkdir src/fixture-folder', 'rm -r src/fixture-folder', 'cp -r fixture-a src/fixture-folder', 'mv src/fixture-folder out/fixture-folder') {
                $result = Get-FixtureWriteTarget -Command $text

                @($result.Target).Count | Should -BeGreaterThan 0
                @($result.Target.DirectoryCandidate | Sort-Object -Unique) | Should -Be @($true) -Because "'$text' can act on a folder"
            }
            foreach ($text in 'echo fixture > src/fixture.txt', 'touch src/fixture.txt', 'echo fixture | tee src/fixture.txt', 'sed -i s/a/b/ src/fixture.txt') {
                @((Get-FixtureWriteTarget -Command $text).Target.DirectoryCandidate) | Should -Be @($false) -Because "'$text' writes a file"
            }
        }
    }

    Context 'prefix word options' {
        It 'reads the command behind <Prefix>' -ForEach @(
            @{ Prefix = 'env with the unset option'; Text = 'env -u FIXTURE_NAME rm src/fixture.ts' }
            @{ Prefix = 'env with the long unset option'; Text = 'env --unset FIXTURE_NAME rm src/fixture.ts' }
            @{ Prefix = 'env with an inline long value'; Text = 'env --unset=FIXTURE_NAME rm src/fixture.ts' }
            @{ Prefix = 'env with an attached short value'; Text = 'env -uFIXTURE_NAME rm src/fixture.ts' }
            @{ Prefix = 'env with the ignore option and an assignment'; Text = 'env -i FIXTURE=1 rm src/fixture.ts' }
            @{ Prefix = 'nohup without an option'; Text = 'nohup rm src/fixture.ts' }
            @{ Prefix = 'sudo with the user option'; Text = 'sudo -u fixture-user rm src/fixture.ts' }
            @{ Prefix = 'sudo with a flag and the group option'; Text = 'sudo -n -g fixture-group rm src/fixture.ts' }
            @{ Prefix = 'sudo with a flag cluster'; Text = 'sudo -En rm src/fixture.ts' }
            @{ Prefix = 'sudo with the end-of-options marker'; Text = 'sudo -- rm src/fixture.ts' }
            @{ Prefix = 'time with the portability option'; Text = 'time -p rm src/fixture.ts' }
            @{ Prefix = 'time with the format option'; Text = 'time -f fixture-format rm src/fixture.ts' }
            @{ Prefix = 'command with the default-path option'; Text = 'command -p rm src/fixture.ts' }
            @{ Prefix = 'two prefix words with options'; Text = 'sudo -u fixture-user env -u FIXTURE_NAME rm src/fixture.ts' }
            @{ Prefix = 'the reserved word then'; Text = 'if true; then rm src/fixture.ts; fi' }
            @{ Prefix = 'the reserved word do'; Text = 'for fixture in a; do rm src/fixture.ts; done' }
            @{ Prefix = 'the reserved word else'; Text = 'if false; then true; else rm src/fixture.ts; fi' }
            @{ Prefix = 'the reserved word elif'; Text = 'if false; then true; elif rm src/fixture.ts; then true; fi' }
            @{ Prefix = 'the reserved word while'; Text = 'while rm src/fixture.ts; do true; done' }
            @{ Prefix = 'the reserved word until'; Text = 'until rm src/fixture.ts; do true; done' }
            @{ Prefix = 'the negation word'; Text = '! rm src/fixture.ts' }
            @{ Prefix = 'the reserved word if and the negation word'; Text = 'if ! rm src/fixture.ts; then true; fi' }
            @{ Prefix = 'the reserved word coproc'; Text = 'coproc rm src/fixture.ts' }
            @{ Prefix = 'a reserved word before env with the unset option'; Text = 'if true; then env -u FIXTURE_NAME rm src/fixture.ts; fi' }
        ) {
            $result = Get-FixtureWriteTarget -Command $Text

            @($result.Target.Operand) | Should -Be @('src/fixture.ts')
            @($result.Target.Command) | Should -Be @('rm')
            @($result.Unresolvable).Count | Should -Be 0
        }

        It 'marks a relative operand behind a directory option of <Prefix> as unresolvable' -ForEach @(
            @{ Prefix = 'env in the short form'; Text = 'env -C src rm fixture.ts' }
            @{ Prefix = 'env in the long inline form'; Text = 'env --chdir=src rm fixture.ts' }
            @{ Prefix = 'env in the attached short form'; Text = 'env -Csrc rm fixture.ts' }
            @{ Prefix = 'sudo in the short form'; Text = 'sudo -D src rm fixture.ts' }
            @{ Prefix = 'sudo in the long form'; Text = 'sudo --chdir src rm fixture.ts' }
        ) {
            $result = Get-FixtureWriteTarget -Command $Text

            @($result.Target).Count | Should -Be 0
            @($result.Unresolvable | Where-Object { $_.Command -ceq 'rm' -and $_.Kind -ceq 'relative-after-cd' -and $_.Operand -ceq 'fixture.ts' }).Count | Should -Be 1
            @($result.Unresolvable).Count | Should -Be 1
        }

        It 'resolves an absolute operand behind a directory option' {
            $result = Get-FixtureWriteTarget -Command 'env -C src rm /synthetic-worktrees/fixture-app/src/fixture.ts'

            @($result.Target.Path) | Should -Be @('/synthetic-worktrees/fixture-app/src/fixture.ts')
            @($result.Unresolvable).Count | Should -Be 0
        }

        It 'limits a directory option to its own segment' {
            $result = Get-FixtureWriteTarget -Command 'env -C src true && rm fixture.ts'

            @($result.Target.Path) | Should -Be @("$($script:FixtureCwd)/fixture.ts")
            @($result.Unresolvable).Count | Should -Be 0
        }

        It 'keeps a redirection target beside an unmodelled prefix option' {
            $result = Get-FixtureWriteTarget -Command 'sudo -s ls > out/fixture.txt'

            @($result.Target.Operand) | Should -Be @('out/fixture.txt')
            @($result.Unresolvable).Count | Should -Be 0
        }

        It 'marks <Form> behind a prefix word as unresolvable' -ForEach @(
            @{ Form = 'an unmodelled option'; Text = 'sudo -s rm src/fixture.ts'; Word = 'sudo'; Operand = '-s' }
            @{ Form = 'a cluster with an unmodelled letter'; Text = 'sudo -Es rm src/fixture.ts'; Word = 'sudo'; Operand = '-Es' }
            @{ Form = 'an option of nohup'; Text = 'nohup --fixture-option rm src/fixture.ts'; Word = 'nohup'; Operand = '--fixture-option' }
            @{ Form = 'the chroot option'; Text = 'sudo -R /synthetic-root rm src/fixture.ts'; Word = 'sudo'; Operand = '-R' }
            @{ Form = 'the split-string option'; Text = 'env -S "rm src/fixture.ts"'; Word = 'env'; Operand = '-S' }
            @{ Form = 'the long split-string option'; Text = 'env --split-string="rm src/fixture.ts"'; Word = 'env'; Operand = '--split-string=rm src/fixture.ts' }
        ) {
            $result = Get-FixtureWriteTarget -Command $Text

            @($result.Target).Count | Should -Be 0
            @($result.Unresolvable).Count | Should -Be 1
            $result.Unresolvable[0].Command | Should -BeExactly $Word
            $result.Unresolvable[0].Kind | Should -BeExactly 'substitution'
            $result.Unresolvable[0].Operand | Should -BeExactly $Operand
        }

        It 'reports an uncovered form behind a prefix option' {
            $result = Get-FixtureWriteTarget -Command 'env -u FIXTURE_NAME npm run fixture-build'

            @($result.Uncovered.Form) | Should -Be @('package-script')
            @($result.Target).Count + @($result.Unresolvable).Count | Should -Be 0
        }

        It 'returns no record for <Form>' -ForEach @(
            @{ Form = 'cat behind env with the unset option'; Text = 'env -u FIXTURE_NAME cat src/fixture.ts' }
            @{ Form = 'ls behind sudo with the user option'; Text = 'sudo -u fixture-user ls src' }
            @{ Form = 'ls behind time with the portability option'; Text = 'time -p ls src' }
            @{ Form = 'sleep behind nohup'; Text = 'nohup sleep 1' }
            @{ Form = 'env with the ignore option and no command'; Text = 'env -i' }
            @{ Form = 'a value option at the end of the segment'; Text = 'env -u' }
            @{ Form = 'the lookup option of command'; Text = 'command -v rm' }
            @{ Form = 'the verbose lookup option of command'; Text = 'command -V rm' }
            @{ Form = 'the list option of sudo'; Text = 'sudo -l' }
            @{ Form = 'ls behind an unmodelled sudo option'; Text = 'sudo -s ls src' }
            @{ Form = 'cat after the reserved word then'; Text = 'if true; then cat src/fixture.ts; fi' }
        ) {
            $result = Get-FixtureWriteTarget -Command $Text

            @($result.Target).Count + @($result.Unresolvable).Count + @($result.Uncovered).Count | Should -Be 0
        }
    }

    Context 'uncovered forms' {
        It 'returns an uncovered-form record for <Form>' -ForEach @(
            @{ Form = 'a script file run by a shell or an interpreter'; Text = 'bash scripts/fixture-build.sh'; Expected = 'script-file' }
            @{ Form = 'an interpreter with an inline program'; Text = 'python3 -c "open(''src/fixture.ts'', ''w'')"'; Expected = 'inline-program' }
            @{ Form = 'xargs'; Text = 'cat fixture-list.txt | xargs rm'; Expected = 'xargs' }
            @{ Form = 'find -exec'; Text = 'find src -name fixture.ts -exec rm {} ;'; Expected = 'find-exec' }
            @{ Form = 'git checkout'; Text = 'git checkout -- src/fixture.ts'; Expected = 'git-checkout' }
            @{ Form = 'git apply'; Text = 'git -C /synthetic-worktrees/fixture-app apply fixture.patch'; Expected = 'git-apply' }
            @{ Form = 'a package script'; Text = 'npm run fixture-build'; Expected = 'package-script' }
            @{ Form = 'a formatter with a write option'; Text = 'prettier --write src/fixture.ts'; Expected = 'formatter-write' }
            @{ Form = 'a heredoc fed to a shell'; Text = "bash <<FIXTURE`ntouch src/fixture.ts`nFIXTURE"; Expected = 'script-file' }
        ) {
            $result = Get-FixtureWriteTarget -Command $Text

            @($result.Uncovered.Form) | Should -Contain $Expected
            @($result.Target).Count | Should -Be 0
            $result.Uncovered[0].Text | Should -Not -BeNullOrEmpty
        }

        It 'recognizes further spellings of the uncovered forms' {
            $expected = [ordered]@{
                'source scripts/fixture-env.sh'       = 'script-file'
                './scripts/fixture-build.sh'          = 'script-file'
                'node scripts/fixture-build.js'       = 'script-file'
                'pwsh -Command "Set-Content fixture"' = 'inline-program'
                'node -e "fixture()"'                 = 'inline-program'
                'find src -execdir rm {} ;'           = 'find-exec'
                'yarn test'                           = 'package-script'
                'npx fixture-tool'                    = 'package-script'
                'make fixture-target'                 = 'package-script'
                'eslint --fix src'                    = 'formatter-write'
                'black src'                           = 'formatter-write'
                'ruff format src'                     = 'formatter-write'
                'ruff check --fix src'                = 'formatter-write'
                'gofmt -w fixture.go'                 = 'formatter-write'
            }
            foreach ($text in $expected.Keys) {
                @((Get-FixtureWriteTarget -Command $text).Uncovered.Form) | Should -Contain $expected[$text] -Because "'$text' is an uncovered form"
            }
        }

        It 'returns no uncovered-form record for a read-only spelling' {
            foreach ($text in 'git status', 'git -C /synthetic-worktrees/fixture-app log', 'git --no-pager', 'npm install', 'prettier --check src', 'black --check src', 'ruff check src', 'ruff format --diff src', 'find src -name fixture.ts', 'node --version', 'eslint src') {
                $result = Get-FixtureWriteTarget -Command $text

                @($result.Uncovered).Count | Should -Be 0 -Because "'$text' is not a recognized uncovered form"
                @($result.Target).Count | Should -Be 0
            }
        }
    }

    Context 'purity' {
        It 'tolerates a null segment list and a null record' {
            $result = Get-UxWriteBoundaryCommandTarget -Segment @($null) -Cwd $script:FixtureCwd -ProfilePath $script:FixtureProfile

            @($result.Target).Count + @($result.Unresolvable).Count + @($result.Uncovered).Count | Should -Be 0
            @((Get-UxWriteBoundaryCommandTarget -Cwd $script:FixtureCwd).Target).Count | Should -Be 0
        }

        It 'imports nothing and performs no I/O in <Leaf>' -ForEach @(
            @{ Leaf = 'ux-write-boundary-command.ps1' }
            @{ Leaf = 'ux-write-boundary-command-words.ps1' }
        ) {
            $path = Join-Path $script:RepoRoot "$Copy/$Leaf"
            $code = Get-FixtureCode -Path $path
            foreach ($forbidden in 'Set-Content', 'Add-Content', 'Out-File', 'New-Item', 'WriteAllText', 'WriteAllBytes', 'Import-Module', 'Get-Content', 'ReadAllText') {
                $code.Contains($forbidden) | Should -BeFalse -Because "$Leaf must not use $forbidden"
            }
            $ast = [System.Management.Automation.Language.Parser]::ParseFile($path, [ref] $null, [ref] $null)
            $dotSource = @($ast.FindAll({
                        param($node)
                        $node -is [System.Management.Automation.Language.CommandAst] -and $node.InvocationOperator -eq [System.Management.Automation.Language.TokenKind]::Dot
                    }, $true))

            $dotSource.Count | Should -Be 0 -Because "$Leaf dot-sources nothing"
        }

        It 'reads no environment variable for the store location in <Leaf>' -ForEach @(
            @{ Leaf = 'ux-write-boundary-command.ps1' }
            @{ Leaf = 'ux-write-boundary-command-words.ps1' }
        ) {
            $code = Get-FixtureCode -Path (Join-Path $script:RepoRoot "$Copy/$Leaf")

            foreach ($forbidden in '$env:', 'Env:', 'GetEnvironmentVariable') {
                $code.Contains($forbidden) | Should -BeFalse -Because "$Leaf must not read the environment ($forbidden)"
            }
        }
    }
}
