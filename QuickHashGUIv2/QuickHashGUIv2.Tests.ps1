BeforeDiscovery {
    $scriptFiles = Get-ChildItem -Path $PSScriptRoot -Filter '*.ps1' -File |
        Where-Object { $_.Name -match '^0[1-9]-' } |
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

Describe 'QuickHashGUIv2 status bar sizing' {
    BeforeDiscovery {
        $sizingFiles = @(
            @{ Name = 'QuickHashGUIv2.ps1'; FullName = Join-Path $PSScriptRoot 'QuickHashGUIv2.ps1' }
            @{ Name = '09-add-status-bar.ps1'; FullName = Join-Path $PSScriptRoot '09-add-status-bar.ps1' }
        )
    }

    It '<Name> reserves space for the window title bar and status bar' -ForEach $sizingFiles {
        $content = Get-Content -Path $FullName -Raw
        $windowHeight = [int][regex]::Match($content, '(?s)<Window.*?Height="(\d+)"').Groups[1].Value
        $statusBar = [regex]::Match($content, '<TextBlock x:Name="statusBar".*?Margin="\d+,(\d+),\d+,\d+".*?Height="(\d+)"')
        $statusBar.Success | Should -BeTrue
        $statusBarBottom = [int]$statusBar.Groups[1].Value + [int]$statusBar.Groups[2].Value
        $titleBarAllowance = 28
        $statusBarBottom | Should -BeLessOrEqual ($windowHeight - $titleBarAllowance)
    }
}
