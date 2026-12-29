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
    # Set default display properties for QuickHash.Result objects.
    # Path is kept in the object but hidden from default console output.
    Update-TypeData -TypeName 'QuickHash.Result' -DefaultDisplayPropertySet @('DisplayPath', 'Hash', 'Algorithm') -Force

    $hashes = @()
}

process {
    $filesToHash = $Path
    $basePath = $null
    if (Test-Path $Path -PathType Container) {
        $basePath = (Resolve-Path @($Path)[0]).Path
        $filesToHash = Get-ChildItem -Path $Path -File -Recurse | Select-Object -ExpandProperty FullName
        if ($null -eq $filesToHash) {
            return
        }
    }

    Write-Output $Algorithm -PipelineVariable algo | ForEach-Object {
        $hashes += Get-FileHash -Path $filesToHash -Algorithm $algo | ForEach-Object {
            $displayPath = if ($basePath) {
                # Relative path from the folder root
                $relative = $_.Path.Replace($basePath, '')
                $relative.TrimStart([IO.Path]::DirectorySeparatorChar, [IO.Path]::AltDirectorySeparatorChar)
            } else {
                # Just the filename for directly-passed files
                [IO.Path]::GetFileName($_.Path)
            }
            [PSCustomObject]@{
                Path = $_.Path
                DisplayPath = $displayPath
                Hash = $_.Hash
                Algorithm = $_.Algorithm
                PSTypeName = 'QuickHash.Result'
            }
        }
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