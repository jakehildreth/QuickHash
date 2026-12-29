BeforeDiscovery {
    $scriptFiles = Get-ChildItem -Path $PSScriptRoot -Filter '*.ps1' -File |
        Where-Object { $_.Name -notlike '*.Tests.ps1' } |
        ForEach-Object { @{ Name = $_.Name; FullName = $_.FullName } }
}

Describe 'QuickHashGUIv1 tutorial scripts' {
    It '<Name> parses without syntax errors' -ForEach $scriptFiles {
        $tokens = $null
        $errors = $null
        [System.Management.Automation.Language.Parser]::ParseFile($FullName, [ref]$tokens, [ref]$errors) | Out-Null
        $errors | Should -BeNullOrEmpty
    }
}
