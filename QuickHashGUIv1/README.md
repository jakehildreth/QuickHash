# QuickHash GUI Tutorial

Build a GliderUI graphical interface for `Get-QuickHash.ps1` one concept at a time. Each script is a complete, runnable example that adds one feature to the previous version.

## Prerequisites

- PowerShell 7.4 or later
- GliderUI PowerShell module (installed automatically on first run)

## Quick start

Run any script directly from this directory:

```powershell
pwsh ./01-empty-window.ps1
```

Start with `01-empty-window.ps1` and work through the scripts in order, or open any example on its own. Every script is self-contained, so no earlier script must run first. The numbered files are also diff-friendly: compare two adjacent scripts to see exactly what each UI concept adds.

## Tutorial scripts

1. **`01-empty-window.ps1`** — Create a window with a title and fixed size, then show it and wait.
2. **`02-add-heading.ps1`** — Add a TextBlock heading.
3. **`03-add-file-buttons.ps1`** — Add Select Files and Select Folder buttons without event handlers.
4. **`04-wire-file-buttons.ps1`** — Open StorageProvider file and folder dialogs, then show selected paths in a ListBox.
5. **`05-add-algorithm-checkboxes.ps1`** — Add MD5, SHA1, SHA256, SHA384, and SHA512 checkboxes.
6. **`06-add-hash-button.ps1`** — Add a Hash button that stays disabled until files are selected.
7. **`07-wire-hash-button.ps1`** — Call `Get-QuickHash.ps1` and display the results in a TextBox.
8. **`08-add-copy-buttons.ps1`** — Add Copy JSON and Copy CSV buttons using `Set-Clipboard`.
9. **`09-add-passthru.ps1`** — Add a PassThru checkbox for console output.
10. **`10-add-status-bar.ps1`** — Add a status bar TextBlock with Ready, Hashing..., and Done states.

## Examples

Compare the first two scripts to isolate the heading changes:

```powershell
git diff --no-index ./01-empty-window.ps1 ./02-add-heading.ps1
```

Run the completed interface:

```powershell
pwsh ./10-add-status-bar.ps1
```

## License

MIT License w/Commons Clause - see [LICENSE](../LICENSE) file for details.

---

Made with 💜 by [Jake Hildreth](https://jakehildreth.com)
