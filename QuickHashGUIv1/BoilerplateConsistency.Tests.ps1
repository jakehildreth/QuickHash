BeforeDiscovery {
    $scriptFiles = Get-ChildItem -Path $PSScriptRoot -Filter '*.ps1' -File |
        Where-Object { $_.Name -match '^(0[2-9]|10)-' } |
        Sort-Object Name |
        ForEach-Object { @{ Name = $_.Name; FullName = $_.FullName } }
}

BeforeAll {
    function Get-Boilerplate {
        param([string]$Path)

        $lines = Get-Content -Path $Path
        $startIndex = ($lines | Select-String -SimpleMatch '# BOILERPLATE - identical in every script').LineNumber - 2
        $endIndex = ($lines | Select-String -SimpleMatch '$win.Content = $panel').LineNumber - 1
        ($lines[$startIndex..$endIndex] -join "`n")
    }

    $referenceScript = Join-Path $PSScriptRoot '02-add-heading.ps1'
    $referenceBoilerplate = Get-Boilerplate -Path $referenceScript
}

Describe 'Boilerplate consistency across tutorial scripts 02-09' {
    It '<Name> boilerplate matches 02-add-heading.ps1' -ForEach $scriptFiles {
        $boilerplate = Get-Boilerplate -Path $FullName
        $boilerplate | Should -BeExactly $referenceBoilerplate
    }
}
