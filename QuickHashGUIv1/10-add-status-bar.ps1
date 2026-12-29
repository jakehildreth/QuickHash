<#
.SYNOPSIS
    QuickHash GUI Tutorial - Step 10: Add Status Bar
.DESCRIPTION
    PROTOTYPE - throwaway tutorial code.
    Adds a TextBlock at the bottom of the window as a status bar.
    Shows "Ready" on startup, "Hashing..." during hashing, "Done" when finished.
    Everything from step 09 is repeated verbatim; new code is appended.
.NOTES
    Run: pwsh ./10-add-status-bar.ps1
#>

# ---------------------------------------------------------------------------
# BOILERPLATE - identical in every script
# ---------------------------------------------------------------------------

# Import GliderUI namespaces so we can use [Window], [Button], etc.
using namespace GliderUI.Avalonia.Controls
using namespace GliderUI.Avalonia.Platform.Storage

# Auto-install GliderUI if it is not already available.
if (-not (Get-Module -ListAvailable -Name GliderUI)) {
    Install-PSResource -Name GliderUI -TrustRepository
    Install-GLIServer
}

# Import the module into the current session.
Import-Module GliderUI

# ---------------------------------------------------------------------------
# WINDOW SETUP - identical in every script
# ---------------------------------------------------------------------------

# Create the main window.
$win = [Window]::new()
$win.Title = 'QuickHash GUI'
$win.Width = 700
$win.Height = 600
$win.CanResize = $false               # fixed size - no resizing
$win.WindowStartupLocation = 'CenterScreen'

# ---------------------------------------------------------------------------
# LAYOUT - single-column StackPanel, top to bottom
# ---------------------------------------------------------------------------

# The StackPanel stacks children vertically by default.
$panel = [StackPanel]::new()
$panel.Orientation = 'Vertical'
$panel.Spacing = 12
$panel.Margin = 24

# Attach the panel to the window.
$win.Content = $panel

# ---------------------------------------------------------------------------
# HEADING - new in step 02
# ---------------------------------------------------------------------------

# A TextBlock displays read-only text. We use it as a title heading.
$heading = [TextBlock]::new()
$heading.Text = 'QuickHash GUI'
$heading.FontSize = 28
$heading.FontWeight = 'Bold'
$heading.HorizontalAlignment = 'Center'

# Add the heading as the first child of the panel.
$panel.Children.Add($heading)

# ---------------------------------------------------------------------------
# FILE BUTTONS - new in step 03
# ---------------------------------------------------------------------------

# A horizontal StackPanel places the two buttons side by side.
$buttonRow = [StackPanel]::new()
$buttonRow.Orientation = 'Horizontal'
$buttonRow.Spacing = 8

# "Select Files" button - will open a file picker dialog (wired in step 04).
$btnSelectFiles = [Button]::new()
$btnSelectFiles.Content = 'Select Files'
$buttonRow.Children.Add($btnSelectFiles)

# "Select Folder" button - will open a folder picker dialog (wired in step 04).
$btnSelectFolder = [Button]::new()
$btnSelectFolder.Content = 'Select Folder'
$buttonRow.Children.Add($btnSelectFolder)

# Add the button row to the main panel.
$panel.Children.Add($buttonRow)

# ---------------------------------------------------------------------------
# SELECTED FILES LISTBOX - new in step 04
# ---------------------------------------------------------------------------

# A ListBox shows the paths the user has selected.
$listBox = [ListBox]::new()
$listBox.MaxHeight = 150
$panel.Children.Add($listBox)

# ---------------------------------------------------------------------------
# WIRE FILE/FOLDER BUTTONS - new in step 04
# ---------------------------------------------------------------------------

# When "Select Files" is clicked, open a multi-select file picker.
$btnSelectFiles.AddClick({
    # FilePickerOpenOptions configures the dialog.
    $options = [FilePickerOpenOptions]::new()
    $options.Title = 'Select Files'
    $options.AllowMultiple = $true

    # OpenFilePickerAsync returns a task; WaitForCompleted blocks until done.
    $files = $win.StorageProvider.OpenFilePickerAsync($options).WaitForCompleted()

    # Each item has a .Path.AbsolutePath property with the full file path.
    foreach ($f in $files) {
        $listBox.Items.Add($f.Path.AbsolutePath)
    }

    # Enable the Hash button now that items exist (step 06).
    $btnHash.IsEnabled = $true
})

# When "Select Folder" is clicked, open a folder picker.
$btnSelectFolder.AddClick({
    $folderOptions = [FolderPickerOpenOptions]::new()
    $folderOptions.Title = 'Select Folder'

    $folder = $win.StorageProvider.OpenFolderPickerAsync($folderOptions).WaitForCompleted()

    # Add the folder path to the ListBox.
    if ($folder) {
        $listBox.Items.Add($folder.Path.AbsolutePath)
    }

    # Enable the Hash button now that items exist (step 06).
    $btnHash.IsEnabled = $true
})

# ---------------------------------------------------------------------------
# ALGORITHM CHECKBOXES - new in step 05
# ---------------------------------------------------------------------------

# Label for the algorithm section.
$algoLabel = [TextBlock]::new()
$algoLabel.Text = 'Algorithms:'
$algoLabel.FontWeight = 'Bold'
$panel.Children.Add($algoLabel)

# A horizontal StackPanel holds the checkboxes side by side.
$algoRow = [StackPanel]::new()
$algoRow.Orientation = 'Horizontal'
$algoRow.Spacing = 16

# Create a CheckBox for each supported algorithm.
# SHA256 is checked by default (matches Get-QuickHash.ps1 default).
$chkMD5 = [CheckBox]::new()
$chkMD5.Content = 'MD5'
$algoRow.Children.Add($chkMD5)

$chkSHA1 = [CheckBox]::new()
$chkSHA1.Content = 'SHA1'
$algoRow.Children.Add($chkSHA1)

$chkSHA256 = [CheckBox]::new()
$chkSHA256.Content = 'SHA256'
$chkSHA256.IsChecked = $true          # default algorithm
$algoRow.Children.Add($chkSHA256)

$chkSHA384 = [CheckBox]::new()
$chkSHA384.Content = 'SHA384'
$algoRow.Children.Add($chkSHA384)

$chkSHA512 = [CheckBox]::new()
$chkSHA512.Content = 'SHA512'
$algoRow.Children.Add($chkSHA512)

# Add the checkbox row to the main panel.
$panel.Children.Add($algoRow)

# ---------------------------------------------------------------------------
# HASH BUTTON - new in step 06
# ---------------------------------------------------------------------------

# The Hash button triggers hashing (wired in step 07).
# It starts disabled and is enabled when files are selected.
$btnHash = [Button]::new()
$btnHash.Content = 'Hash'
$btnHash.IsEnabled = $false           # disabled until files are selected
$btnHash.HorizontalAlignment = 'Center'
$btnHash.Classes.Add('accent')        # accent style for primary action
$panel.Children.Add($btnHash)

# ---------------------------------------------------------------------------
# RESULTS TEXTBOX - new in step 07
# ---------------------------------------------------------------------------

# A read-only multi-line TextBox displays hash results.
$txtResults = [TextBox]::new()
$txtResults.IsReadOnly = $true
$txtResults.AcceptsReturn = $true     # multi-line
$txtResults.TextWrapping = 'Wrap'
$txtResults.MaxHeight = 200
$txtResults.Watermark = 'Hash results will appear here...'
$panel.Children.Add($txtResults)

# ---------------------------------------------------------------------------
# WIRE HASH BUTTON - new in step 07
# ---------------------------------------------------------------------------

# Call the CLI script directly.
# The path is relative to this script's location in fine/.
$quickHashScript = Join-Path $PSScriptRoot '../Get-QuickHash.ps1'

# Store the last hash results so copy buttons can access them.
$script:lastResults = @()

# Thread-safe collection for PassThru results. Event handlers run in a
# background runspace, so $script: scope is not shared with the main script.
# A synchronized ArrayList lets the event handler write and the main script read.
$passThruResults = [System.Collections.ArrayList]::Synchronized([System.Collections.ArrayList]::new())
$passThruEnabled = [System.Collections.Concurrent.ConcurrentDictionary[string,bool]]::new()
$passThruEnabled['Enabled'] = $false

$btnHash.AddClick({
    # Update status bar to show hashing is in progress (step 10).
    $statusBar.Text = 'Hashing...'

    # Collect the selected algorithms from the checkboxes.
    $algorithms = @()
    if ($chkMD5.IsChecked)    { $algorithms += 'MD5' }
    if ($chkSHA1.IsChecked)   { $algorithms += 'SHA1' }
    if ($chkSHA256.IsChecked) { $algorithms += 'SHA256' }
    if ($chkSHA384.IsChecked) { $algorithms += 'SHA384' }
    if ($chkSHA512.IsChecked) { $algorithms += 'SHA512' }

    # If no algorithm is checked, default to SHA256.
    if ($algorithms.Count -eq 0) { $algorithms = @('SHA256') }

    # Collect all paths from the ListBox.
    $paths = @()
    foreach ($item in $listBox.Items) {
        $paths += $item
    }

    # Run Get-QuickHash for each path and collect results.
    # -PassThru returns objects instead of just setting the clipboard.
    $allResults = @()
    foreach ($p in $paths) {
        $allResults += & $quickHashScript -Path $p -Algorithm $algorithms -PassThru
    }

    # Store results for the copy buttons (step 08).
    $script:lastResults = $allResults

    # Format results as readable text and display in the TextBox.
    $txtResults.Text = ($allResults | Format-Table -AutoSize | Out-String)

    # If PassThru is checked, store results for output after window closes (step 09).
    # Event handlers run in a background runspace, so we use thread-safe
    # collections to share data with the main script.
    if ($chkPassThru.IsChecked) {
        $passThruEnabled['Enabled'] = $true
        $passThruResults.Clear()
        $passThruResults.AddRange($allResults)
    }

    # Update status bar to show hashing is done (step 10).
    $statusBar.Text = 'Done'
})

# ---------------------------------------------------------------------------
# COPY BUTTONS - new in step 08
# ---------------------------------------------------------------------------

# A horizontal StackPanel for the copy buttons.
$copyRow = [StackPanel]::new()
$copyRow.Orientation = 'Horizontal'
$copyRow.Spacing = 8

# "Copy JSON" button - copies results as JSON to the clipboard.
$btnCopyJson = [Button]::new()
$btnCopyJson.Content = 'Copy JSON'
$btnCopyJson.AddClick({
    if ($script:lastResults.Count -gt 0) {
        $script:lastResults | ConvertTo-Json | Set-Clipboard
    }
})
$copyRow.Children.Add($btnCopyJson)

# "Copy CSV" button - copies results as CSV to the clipboard.
$btnCopyCsv = [Button]::new()
$btnCopyCsv.Content = 'Copy CSV'
$btnCopyCsv.AddClick({
    if ($script:lastResults.Count -gt 0) {
        $script:lastResults | ConvertTo-Csv | Set-Clipboard
    }
})
$copyRow.Children.Add($btnCopyCsv)

# Add the copy button row to the main panel.
$panel.Children.Add($copyRow)

# ---------------------------------------------------------------------------
# PASSTHRU CHECKBOX - new in step 09
# ---------------------------------------------------------------------------

# When checked, hash result objects are also written to the console.
# This mirrors the -PassThru switch on Get-QuickHash.
$chkPassThru = [CheckBox]::new()
$chkPassThru.Content = 'PassThru (output objects to console)'
$panel.Children.Add($chkPassThru)

# ---------------------------------------------------------------------------
# STATUS BAR - new in step 10
# ---------------------------------------------------------------------------

# A TextBlock at the bottom acts as a simple status bar.
# There is no dedicated StatusBar control in GliderUI, so we use a TextBlock.
$statusBar = [TextBlock]::new()
$statusBar.Text = 'Ready'
$statusBar.FontSize = 12
$statusBar.Foreground = [GliderUI.Avalonia.Media.Brushes]::Gray
$panel.Children.Add($statusBar)

# ---------------------------------------------------------------------------
# SHOW AND WAIT - identical in every script
# ---------------------------------------------------------------------------

# Show the window and block until the user closes it.
$win.Show()
$win.WaitForClosed()

# If PassThru was checked, emit the collected objects to the pipeline.
# This runs in the main runspace, so the objects reach the calling pipeline.
if ($passThruEnabled['Enabled'] -and $passThruResults.Count -gt 0) {
    $passThruResults
}
