BeforeDiscovery {
    $scriptFiles = Get-ChildItem -Path $PSScriptRoot -Filter '*.ps1' -File |
        Where-Object { $_.Name -notlike '*.Tests.ps1' } |
        Sort-Object Name

    $scriptPairs = for ($i = 0; $i -lt $scriptFiles.Count - 1; $i++) {
        $earlier = $scriptFiles[$i]
        $later = $scriptFiles[$i + 1]
        @{
            PairName    = "$($earlier.Name.Substring(0, 2))→$($later.Name.Substring(0, 2))"
            EarlierPath = $earlier.FullName
            LaterPath   = $later.FullName
        }
    }
}

Describe 'QuickHashGUIv2 diff-friendliness' {
    It '<PairName>: no lines deleted from earlier script' -ForEach $scriptPairs {
        $earlierRaw = Get-Content -Path $EarlierPath -Raw
        $laterRaw = Get-Content -Path $LaterPath -Raw

        $earlierBody = $earlierRaw -replace '(?s)^\uFEFF?\s*<#.*?#>', ''
        $laterBody = $laterRaw -replace '(?s)^\uFEFF?\s*<#.*?#>', ''

        $showAndWaitPattern = '(?s)\$formMain\.Show\(\).*$'
        $earlierBody = $earlierBody -replace $showAndWaitPattern, ''
        $laterBody = $laterBody -replace $showAndWaitPattern, ''

        $earlierLines = $earlierBody -split '\r?\n' | ForEach-Object { $_.Trim() } | Where-Object { $_ -ne '' }
        $laterLines = $laterBody -split '\r?\n' | ForEach-Object { $_.Trim() } | Where-Object { $_ -ne '' }

        # GUI Creator aligns FindControl assignments as new controls are added.
        # Compare the control name and expression, not the generated padding.
        $normalize = { param($lines) $lines | ForEach-Object { $_ -replace '^\$(\w+)\s+=\s+(\$formMain\.FindControl)', '$$$1 = $2' -replace '^<Grid\s*/>$', '<Grid>' } }
        $earlierLines = & $normalize $earlierLines
        $laterLines = & $normalize $laterLines

        $missingLines = $earlierLines | Where-Object { $_ -notin $laterLines }
        $missingLines | Should -BeNullOrEmpty -Because "script '$EarlierPath' lines should all exist in '$LaterPath' (no deletions)"
    }
}
