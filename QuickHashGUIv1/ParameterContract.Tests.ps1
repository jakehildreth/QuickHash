BeforeAll {
    $scriptPath = Join-Path $PSScriptRoot '09-add-status-bar.ps1'
    $scriptContent = Get-Content -Path $scriptPath -Raw
}

Describe '09-add-status-bar.ps1 parameter contract' {
    It 'Uses the call operator (&) not dot-source (.)' {
        $scriptContent | Should -Match '&\s+\$quickHashScript'
        $scriptContent | Should -Not -Match '(?m)^\s*\.\s+\$quickHashScript'
    }

    It 'Passes -Path parameter' {
        $scriptContent | Should -Match '&\s+\$quickHashScript.*-Path'
    }

    It 'Passes -Algorithm parameter' {
        $scriptContent | Should -Match '&\s+\$quickHashScript.*-Algorithm'
    }

    It 'Passes -PassThru parameter' {
        $scriptContent | Should -Match '&\s+\$quickHashScript.*-PassThru'
    }
}
