# QuickHash

Hashing one file is easy. Hashing a whole directory with several algorithms is where my patience packs a little suitcase and leaves.

QuickHash takes files or directories from the PowerShell pipeline, hashes them, and copies the results to your clipboard as JSON or CSV. Need objects instead of clipboard-only output? Use `-PassThru`. Objects are good. More objects are better.

## Requirements

- PowerShell with `Get-FileHash` and `Set-Clipboard`
- A clipboard. A surprising number of clipboard tools forget this bit.

## Installation

```powershell
git clone https://github.com/jakehildreth/QuickHash.git
Set-Location QuickHash
```

## Quick start

Hash one file with SHA256 and copy results to your clipboard as JSON:

```powershell
./Get-QuickHash.ps1 ./README.md 
```

That's the default. No extra parameters required.

## Examples

### Hash a list of files

Use more than one algorithm when one hash simply isn't enough:

```powershell
'./README.md', './LICENSE' | ./Get-QuickHash.ps1 -Algorithm SHA256,SHA512
```

### Hash a directory recursively

Pass a directory through the pipeline. QuickHash finds the files for you:

```powershell
Get-Item ./ | ./Get-QuickHash.ps1 -Format JSON
```

### Get objects too

Clipboard output is handy. PowerShell objects are handier. `-PassThru` gives you both:

```powershell
Get-ChildItem ./ -File | ./Get-QuickHash.ps1 -PassThru
```

### Skip the pipeline

You can also pass a path directly:

```powershell
./Get-QuickHash.ps1 -Path ./ -Algorithm SHA384
```

## Parameters

- `-Path`: A file or directory. Also accepts pipeline input.
- `-Algorithm`: `MD5`, `SHA1`, `SHA256`, `SHA384`, or `SHA512`. Defaults to `SHA256`.
- `-Format`: `CSV` or `JSON`. Defaults to `JSON`.
- `-PassThru`: Returns hash objects after copying the results.

MD5 and SHA1 are available for compatibility. Don't use them for security decisions.

If no files are hashed, QuickHash warns you and leaves your clipboard alone.

## License

MIT License w/Commons Clause - see [LICENSE](..\LICENSE) file for details.

---

Made with 💜 by [Jake Hildreth](https://jakehildreth.com)
