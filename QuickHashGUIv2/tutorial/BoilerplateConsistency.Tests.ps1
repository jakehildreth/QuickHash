BeforeDiscovery {
    $scriptFiles = Get-ChildItem -Path $PSScriptRoot -Filter '*.ps1' -File |
        Where-Object { $_.Name -match '^0[2-9]-' } |
        Sort-Object Name |
        ForEach-Object { @{ Name = $_.Name; FullName = $_.FullName } }
}

BeforeAll {
    function Get-Boilerplate {
        param([string]$Path)

        $content = Get-Content -Path $Path -Raw
        $start = $content.IndexOf('#region GliderUI setup')
        $end = $content.IndexOf('#region Designer generated code')
        if ($start -lt 0 -or $end -le $start) { throw "Could not find generated setup in $Path" }
        $content.Substring($start, $end - $start)
    }

    $referenceScript = Join-Path $PSScriptRoot '02-add-heading.ps1'
    $referenceBoilerplate = Get-Boilerplate -Path $referenceScript
}

Describe 'Boilerplate consistency across XAML tutorial scripts 02-09' {
    It '<Name> generated setup matches 02-add-heading.ps1' -ForEach $scriptFiles {
        $boilerplate = Get-Boilerplate -Path $FullName
        $boilerplate | Should -BeExactly $referenceBoilerplate
    }
}
