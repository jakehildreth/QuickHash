[CmdletBinding()]
param(
    [Parameter(ValueFromPipeline, Mandatory)]
    [ValidateScript({ Test-Path $_ })]
    $Path,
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
    if (Test-Path $Path -PathType Container) {
        $Path = Get-ChildItem -Path $Path -File -Recurse
        if ($null -eq $Path) {
            return
        }
    }

    Write-Output $Algorithm -PipelineVariable algo | ForEach-Object {
        $hashes += Get-FileHash -Path $Path -Algorithm $algo | Select-Object Path, Hash, Algorithm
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