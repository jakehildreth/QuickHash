BeforeDiscovery {
    $scriptFiles = Get-ChildItem -Path $PSScriptRoot -Filter '*.ps1' -File |
        Where-Object { $_.Name -notlike '*.Tests.ps1' } |
        ForEach-Object { @{ Name = $_.Name; FullName = $_.FullName } }
}

Describe 'QuickHashGUIv2 tutorial scripts' {
    It '<Name> parses without syntax errors' -ForEach $scriptFiles {
        $tokens = $null
        $errors = $null
        [System.Management.Automation.Language.Parser]::ParseFile($FullName, [ref]$tokens, [ref]$errors) | Out-Null
        $errors | Should -BeNullOrEmpty
    }

    It '<Name> uses XAML Grid layout without StackPanel' -ForEach $scriptFiles {
        $content = Get-Content -Path $FullName -Raw
        $content | Should -Match 'AvaloniaRuntimeXamlLoader'
        $content | Should -Match '<Grid\s*/?>'
        $content | Should -Not -Match 'StackPanel'
    }

    It '<Name> contains a loadable GUI Creator project' -ForEach $scriptFiles {
        $content = Get-Content -Path $FullName -Raw
        $match = [regex]::Match($content, '(?s)<#\s*GUICREATOR-PROJECT\s*(.*?)#>')
        $match.Success | Should -BeTrue
        $json = [Text.Encoding]::UTF8.GetString([Convert]::FromBase64String(($match.Groups[1].Value -replace '\s', '')))
        $project = $json | ConvertFrom-Json
        $project.version | Should -Be 2
        $project.forms[0].form.name | Should -Be 'formMain'
    }
}
