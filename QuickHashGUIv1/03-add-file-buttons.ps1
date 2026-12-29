<#
.SYNOPSIS
    QuickHash GUI Tutorial - Step 03: Add File Buttons
.DESCRIPTION
    PROTOTYPE - throwaway tutorial code.
    Adds "Select Files" and "Select Folder" buttons to the window.
    No event handlers yet - the buttons are visible but do nothing.
    Everything from step 02 is repeated verbatim; new code is appended.
.NOTES
    Run: pwsh ./03-add-file-buttons.ps1
#>

# ---------------------------------------------------------------------------
# BOILERPLATE - identical in every script
# ---------------------------------------------------------------------------

# Import GliderUI namespaces so we can use [Window], [Button], etc.
using namespace GliderUI
using namespace GliderUI.Avalonia.Controls
using namespace GliderUI.Avalonia.Platform.Storage
using namespace GliderUI.Avalonia.Data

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
# SHOW AND WAIT - identical in every script
# ---------------------------------------------------------------------------

# Show the window and block until the user closes it.
$win.Show()
$win.WaitForClosed()
