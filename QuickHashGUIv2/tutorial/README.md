# QuickHash GUI XAML Tutorial

Build the QuickHash GUI with XAML and a single Grid. Each script is a complete, runnable example that adds one feature. No StackPanel is used. Every script includes a `GUICREATOR-PROJECT` block, so it can be opened directly in GUI Creator.

## Prerequisites

- PowerShell 7.4 or later
- GliderUI PowerShell module (installed automatically on first run)

## Quick start

Run any script directly from this directory:

```powershell
pwsh ./01-empty-window.ps1
```

Start with the first script and work through the series in order, or open any example on its own. Every script is self-contained. Compare adjacent scripts to see what each feature adds.

To edit a step visually, open its `.ps1` file in GUI Creator. The embedded project restores the controls, positions, properties, and event handlers for that step.

## Tutorial scripts

1. **`01-empty-window.ps1`** — Parse a fixed-size Window from XAML with an empty Grid.
2. **`02-add-heading.ps1`** — Add and position a TextBlock heading; retrieve it with `FindControl`.
3. **`03-add-file-buttons.ps1`** — Add Select Files and Select Folder buttons with explicit positions.
4. **`04-wire-file-buttons.ps1`** — Add a ListBox and open StorageProvider file and folder dialogs.
5. **`05-add-algorithm-checkboxes.ps1`** — Add five algorithm CheckBox controls directly to the Grid.
6. **`06-add-hash-button.ps1`** — Add a disabled Hash button and enable it after file selection.
7. **`07-wire-hash-button.ps1`** — Call `Get-QuickHash.ps1` and display results in a TextBox.
8. **`08-add-copy-buttons.ps1`** — Add Copy JSON and Copy CSV buttons using `Set-Clipboard`.
9. **`09-add-status-bar.ps1`** — Add a status TextBlock with Ready, Hashing..., and Done states.

## Examples

Compare the first two scripts to isolate the heading changes:

```powershell
git diff --no-index ./01-empty-window.ps1 ./02-add-heading.ps1
```

Run the completed interface:

```powershell
pwsh ./09-add-status-bar.ps1
```

## License

MIT License w/Commons Clause - see [LICENSE](../../LICENSE) file for details.

---

Made with 💜 by [Jake Hildreth](https://jakehildreth.com)
