[CmdletBinding()]
param(
    [Parameter(ValueFromPipeline, Mandatory)]
    [ValidateScript({ ($_ | ForEach-Object { Test-Path $_ }) -notcontains $false })]
    [string[]]$Path,
    [ValidateSet('MD5', 'SHA1', 'SHA256', 'SHA384', 'SHA512')]
    [string[]]$Algorithm = 'SHA256',
    [ValidateSet('CSV', 'JSON')]
    $Format = 'JSON',
    [switch]$PassThru
)

begin {
    $hashes = @()
}

process {
    $filesToHash = $Path
    if (Test-Path $Path -PathType Container) {
        $filesToHash = Get-ChildItem -Path $Path -File -Recurse | Select-Object -ExpandProperty FullName
        if ($null -eq $filesToHash) {
            return
        }
    }

    Write-Output $Algorithm -PipelineVariable algo | ForEach-Object {
        $hashes += Get-FileHash -Path $filesToHash -Algorithm $algo | Select-Object Path, Hash, Algorithm
    }
}

end {
    if ($hashes.Count -eq 0) {
        Write-Warning 'No files were hashed. Clipboard unchanged.'
        return
    }

    switch ($Format) {
        'CSV' { $hashes | ConvertTo-Csv | Set-Clipboard }
        'JSON' { $hashes | ConvertTo-Json | Set-Clipboard }
    }

    if ($PassThru) {
        $hashes
    }
}