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

Describe 'QuickHashGUIv1 diff-friendliness' {
    It '<PairName>: no lines deleted from earlier script' -ForEach $scriptPairs {
        $earlierRaw = Get-Content -Path $EarlierPath -Raw
        $laterRaw = Get-Content -Path $LaterPath -Raw

        # Strip the header comment block (<# ... #>) from each script.
        $earlierBody = $earlierRaw -replace '(?s)^\uFEFF?\s*<#.*?#>', ''
        $laterBody = $laterRaw -replace '(?s)^\uFEFF?\s*<#.*?#>', ''

        # Strip the SHOW AND WAIT section (everything from the marker comment
        # to end of file). New controls are inserted before this section, so
        # it must be excluded from comparison.
        $showAndWaitPattern = '(?s)# -{75}\r?\n# SHOW AND WAIT.*$'
        $earlierBody = $earlierBody -replace $showAndWaitPattern, ''
        $laterBody = $laterBody -replace $showAndWaitPattern, ''

        # Split into lines and trim trailing whitespace from each line.
        $earlierLines = $earlierBody -split '\r?\n' | ForEach-Object { $_.TrimEnd() } | Where-Object { $_ -ne '' }
        $laterLines = $laterBody -split '\r?\n' | ForEach-Object { $_.TrimEnd() } | Where-Object { $_ -ne '' }

        # Every non-empty line in the earlier script must exist in the later script.
        # This verifies diff-friendliness: new code is added, old code is never deleted.
        $missingLines = $earlierLines | Where-Object { $_ -notin $laterLines }
        $missingLines | Should -BeNullOrEmpty -Because "script '$EarlierPath' lines should all exist in '$LaterPath' (no deletions)"
    }
}
