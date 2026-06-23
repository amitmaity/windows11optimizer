#Requires -Version 5.1
<#
.SYNOPSIS
    Windows 11 Debloat & Optimization Tool
.DESCRIPTION
    A GUI-based tool to disable telemetry, remove bloatware, optimize services,
    and tweak UI settings on Windows 11. Includes full backup/revert capability.
.NOTES
    Must be run as Administrator.
#>

# ── SELF-ELEVATION ──

$isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole(
    [Security.Principal.WindowsBuiltInRole]::Administrator
)

if (-not $isAdmin) {
    $arguments = "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`""
    try {
        Start-Process -FilePath "powershell.exe" -ArgumentList $arguments -Verb RunAs
    } catch {
        [System.Windows.MessageBox]::Show(
            "This tool requires Administrator privileges to modify system settings.`nPlease right-click and select 'Run as Administrator'.",
            "Win11 Optimizer - Admin Required",
            "OK", "Warning"
        )
    }
    exit
}

# ── LOAD WPF ASSEMBLIES ──

Add-Type -AssemblyName PresentationFramework
Add-Type -AssemblyName PresentationCore
Add-Type -AssemblyName WindowsBase

# ── LOAD MODULES ──

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$modulesDir = Join-Path $scriptDir "Modules"

Import-Module (Join-Path $modulesDir "Telemetry.psm1") -Force
Import-Module (Join-Path $modulesDir "Privacy.psm1") -Force
Import-Module (Join-Path $modulesDir "CopilotAI.psm1") -Force
Import-Module (Join-Path $modulesDir "Bloatware.psm1") -Force
Import-Module (Join-Path $modulesDir "Services.psm1") -Force
Import-Module (Join-Path $modulesDir "UITweaks.psm1") -Force
Import-Module (Join-Path $modulesDir "Performance.psm1") -Force
Import-Module (Join-Path $modulesDir "Gaming.psm1") -Force
Import-Module (Join-Path $modulesDir "BackupManager.psm1") -Force
Import-Module (Join-Path $modulesDir "TweakRegistry.psm1") -Force

# ── LOAD XAML ──

$xamlPath = Join-Path $scriptDir "GUI\MainWindow.xaml"
[xml]$xaml = Get-Content -Path $xamlPath -Raw
$reader = New-Object System.Xml.XmlNodeReader $xaml
$window = [Windows.Markup.XamlReader]::Load($reader)

# ── FIND NAMED CONTROLS ──

$categoryList    = $window.FindName("CategoryList")
$categoryTitle   = $window.FindName("CategoryTitle")
$categoryCount   = $window.FindName("CategoryCount")
$tweaksPanel     = $window.FindName("TweaksPanel")
$statusIcon      = $window.FindName("StatusIcon")
$statusText      = $window.FindName("StatusText")
$btnSelectAll    = $window.FindName("BtnSelectAll")
$btnDeselectAll  = $window.FindName("BtnDeselectAll")
$btnRecommended  = $window.FindName("BtnRecommended")
$btnGameMode     = $window.FindName("BtnGameMode")
$btnApply        = $window.FindName("BtnApply")
$btnRevert       = $window.FindName("BtnRevert")
$btnViewBackups  = $window.FindName("BtnViewBackups")

# ── STATE ──

$script:allTweaks = Get-AllTweaks
$script:categories = Get-TweakCategories
$script:currentCategory = $script:categories[0]
$script:tweakCheckboxes = @{}
$script:tweakSelectionState = @{}

# ── HELPER: UPDATE STATUS ──

function Set-Status {
    param([string]$Text, [string]$Color = "#a6e3a1")
    $statusText.Text = $Text
    $statusIcon.Foreground = [System.Windows.Media.BrushConverter]::new().ConvertFromString($Color)
    $window.Dispatcher.Invoke([Action]{}, [System.Windows.Threading.DispatcherPriority]::Background)
}

function Get-TweakAppliedState {
    param($Tweak)

    switch ($Tweak.Type) {
        "Registry" {
            if ($Tweak.DetectFunction) {
                try { return [bool](& $Tweak.DetectFunction) } catch { return $false }
            }
        }
        "Service" {
            try { return [bool](Get-WindowsServiceStatus -ServiceName $Tweak.ServiceName) } catch { return $false }
        }
        "AppxPackage" {
            try { return [bool](Get-BloatwareAppStatus -PackageName $Tweak.PackageName) } catch { return $false }
        }
        "Custom" {
            if ($Tweak.DetectFunction) {
                try { return [bool](& $Tweak.DetectFunction) } catch { return $false }
            }
        }
        "Action" {
            return $false
        }
    }

    return $false
}

function Refresh-TweakSelectionState {
    foreach ($tweak in $script:allTweaks) {
        $script:tweakSelectionState[$tweak.Id] = Get-TweakAppliedState -Tweak $tweak
    }
}

# ── HELPER: CREATE TWEAK CARD ──

function New-TweakCard {
    param($Tweak)

    $border = New-Object System.Windows.Controls.Border
    $border.Background = [System.Windows.Media.BrushConverter]::new().ConvertFromString("#181825")
    $border.CornerRadius = [System.Windows.CornerRadius]::new(8)
    $border.Padding = [System.Windows.Thickness]::new(14, 10, 14, 10)
    $border.Margin = [System.Windows.Thickness]::new(0, 3, 0, 3)
    $border.BorderBrush = [System.Windows.Media.BrushConverter]::new().ConvertFromString("#313244")
    $border.BorderThickness = [System.Windows.Thickness]::new(1)

    $grid = New-Object System.Windows.Controls.Grid
    $col1 = New-Object System.Windows.Controls.ColumnDefinition
    $col1.Width = [System.Windows.GridLength]::new(1, [System.Windows.GridUnitType]::Star)
    $col2 = New-Object System.Windows.Controls.ColumnDefinition
    $col2.Width = [System.Windows.GridLength]::new(1, [System.Windows.GridUnitType]::Auto)
    $grid.ColumnDefinitions.Add($col1)
    $grid.ColumnDefinitions.Add($col2)

    $leftPanel = New-Object System.Windows.Controls.StackPanel
    $leftPanel.Orientation = "Vertical"
    $leftPanel.VerticalAlignment = "Center"

    $nameBlock = New-Object System.Windows.Controls.TextBlock
    $nameBlock.Text = $Tweak.Name
    $nameBlock.FontSize = 13
    $nameBlock.FontWeight = "SemiBold"
    $nameBlock.Foreground = [System.Windows.Media.BrushConverter]::new().ConvertFromString("#cdd6f4")

    $descBlock = New-Object System.Windows.Controls.TextBlock
    $descBlock.Text = $Tweak.Description
    $descBlock.FontSize = 11
    $descBlock.Foreground = [System.Windows.Media.BrushConverter]::new().ConvertFromString("#6c7086")
    $descBlock.Margin = [System.Windows.Thickness]::new(0, 2, 0, 0)
    $descBlock.TextWrapping = "Wrap"

    $leftPanel.Children.Add($nameBlock) | Out-Null
    $leftPanel.Children.Add($descBlock) | Out-Null

    # Recommended badge
    if ($Tweak.Recommended -eq $true) {
        $badge = New-Object System.Windows.Controls.TextBlock
        $badge.Text = "RECOMMENDED"
        $badge.FontSize = 9
        $badge.FontWeight = "Bold"
        $badge.Foreground = [System.Windows.Media.BrushConverter]::new().ConvertFromString("#a6e3a1")
        $badge.Margin = [System.Windows.Thickness]::new(0, 3, 0, 0)
        $leftPanel.Children.Add($badge) | Out-Null
    }

    $checkbox = New-Object System.Windows.Controls.CheckBox
    $checkbox.VerticalAlignment = "Center"
    $checkbox.Margin = [System.Windows.Thickness]::new(12, 0, 0, 0)
    $checkbox.Tag = $Tweak.Id
    $checkbox.IsChecked = $false
    $checkbox.Cursor = [System.Windows.Input.Cursors]::Hand

    $isApplied = $false
    if ($script:tweakSelectionState.ContainsKey($Tweak.Id)) {
        $isApplied = [bool]$script:tweakSelectionState[$Tweak.Id]
    }

    if ($isApplied) {
        $checkbox.IsChecked = $true
        $nameBlock.Foreground = [System.Windows.Media.BrushConverter]::new().ConvertFromString("#a6e3a1")
    }

    $checkbox.Add_Checked({
        param($sender, $e)
        $script:tweakSelectionState[$sender.Tag] = $true

        $parentGrid = $sender.Parent
        $titleBlock = $parentGrid.Children |
            Where-Object { $_ -is [System.Windows.Controls.StackPanel] } |
            ForEach-Object { $_.Children[0] } |
            Where-Object { $_ -is [System.Windows.Controls.TextBlock] } |
            Select-Object -First 1

        if ($titleBlock) {
            $titleBlock.Foreground = [System.Windows.Media.BrushConverter]::new().ConvertFromString("#a6e3a1")
        }
    })

    $checkbox.Add_Unchecked({
        param($sender, $e)
        $script:tweakSelectionState[$sender.Tag] = $false

        $parentGrid = $sender.Parent
        $titleBlock = $parentGrid.Children |
            Where-Object { $_ -is [System.Windows.Controls.StackPanel] } |
            ForEach-Object { $_.Children[0] } |
            Where-Object { $_ -is [System.Windows.Controls.TextBlock] } |
            Select-Object -First 1

        if ($titleBlock) {
            $titleBlock.Foreground = [System.Windows.Media.BrushConverter]::new().ConvertFromString("#cdd6f4")
        }
    })

    [System.Windows.Controls.Grid]::SetColumn($leftPanel, 0)
    [System.Windows.Controls.Grid]::SetColumn($checkbox, 1)
    $grid.Children.Add($leftPanel) | Out-Null
    $grid.Children.Add($checkbox) | Out-Null

    $border.Child = $grid

    # Make the entire card clickable to toggle checkbox
    $border.Add_MouseLeftButtonUp({
        param($s, $e)
        $cb = $null
        $g = $s.Child
        foreach ($child in $g.Children) {
            if ($child -is [System.Windows.Controls.CheckBox]) {
                $cb = $child
                break
            }
        }
        if ($cb -and $e.OriginalSource -isnot [System.Windows.Controls.CheckBox]) {
            $cb.IsChecked = -not $cb.IsChecked
        }
    })

    # Hover effect
    $border.Add_MouseEnter({
        param($s, $e)
        $s.Background = [System.Windows.Media.BrushConverter]::new().ConvertFromString("#1e1e2e")
    })
    $border.Add_MouseLeave({
        param($s, $e)
        $s.Background = [System.Windows.Media.BrushConverter]::new().ConvertFromString("#181825")
    })

    $script:tweakCheckboxes[$Tweak.Id] = $checkbox
    return $border
}

# ── RENDER CATEGORY ──

function Show-Category {
    param([string]$Category)

    $script:currentCategory = $Category
    $categoryTitle.Text = $Category
    $tweaksPanel.Children.Clear()
    $script:tweakCheckboxes = @{}

    $categoryTweaks = $script:allTweaks | Where-Object { $_.Category -eq $Category }
    $categoryCount.Text = "$($categoryTweaks.Count) tweaks"

    foreach ($tweak in $categoryTweaks) {
        $card = New-TweakCard -Tweak $tweak
        $tweaksPanel.Children.Add($card) | Out-Null
    }
}

# ── POPULATE CATEGORIES ──

foreach ($cat in $script:categories) {
    $item = New-Object System.Windows.Controls.ListBoxItem
    $item.Content = $cat
    $item.Tag = $cat
    $categoryList.Items.Add($item) | Out-Null
}

$categoryList.SelectedIndex = 0

$categoryList.Add_SelectionChanged({
    param($sender, $e)
    $selected = $sender.SelectedItem
    if ($selected) {
        Show-Category -Category $selected.Tag
    }
})

# ── TOOLBAR BUTTONS ──

$btnSelectAll.Add_Click({
    foreach ($cb in $script:tweakCheckboxes.Values) {
        $cb.IsChecked = $true
    }
})

$btnDeselectAll.Add_Click({
    foreach ($cb in $script:tweakCheckboxes.Values) {
        $cb.IsChecked = $false
    }
})

$btnRecommended.Add_Click({
    $categoryTweaks = $script:allTweaks | Where-Object { $_.Category -eq $script:currentCategory }
    foreach ($tweak in $categoryTweaks) {
        if ($script:tweakCheckboxes.ContainsKey($tweak.Id)) {
            $script:tweakCheckboxes[$tweak.Id].IsChecked = [bool]$tweak.Recommended
        }
    }
})

# ── GAME MODE: ONE-CLICK GAMING PROFILE ──

$btnGameMode.Add_Click({
    $gamingTweaks = $script:allTweaks | Where-Object { $_.Category -eq "Gaming" }
    $selectedCount = 0
    foreach ($tweak in $gamingTweaks) {
        if ($tweak.Recommended -eq $true) {
            $script:tweakSelectionState[$tweak.Id] = $true
            $selectedCount++
        }
    }

    # Jump to the Gaming category so the user can review and apply the profile
    $gamingIndex = $script:categories.IndexOf("Gaming")
    if ($gamingIndex -ge 0) {
        $categoryList.SelectedIndex = $gamingIndex
    } else {
        Show-Category -Category "Gaming"
    }

    Set-Status -Text "Game Mode profile selected ($selectedCount tweaks) -- click 'Create Backup & Apply' to optimize for gaming." -Color "#a6e3a1"
})

# ── APPLY BUTTON ──

$btnApply.Add_Click({
    $selectedTweaks = $script:allTweaks | Where-Object {
        $script:tweakSelectionState.ContainsKey($_.Id) -and $script:tweakSelectionState[$_.Id]
    }

    if ($selectedTweaks.Count -eq 0) {
        [System.Windows.MessageBox]::Show(
            "No tweaks selected. Please check the tweaks you want to apply.",
            "Win11 Optimizer",
            "OK", "Information"
        )
        return
    }

    $selectedCategories = @($selectedTweaks | Select-Object -ExpandProperty Category -Unique)
    $oneShotTweaks = $selectedTweaks | Where-Object { $_.Reversible -eq $false }
    $categoryLabel = if ($selectedCategories.Count -eq 1) { "category" } else { "categories" }
    $warningSuffix = ""
    if ($oneShotTweaks.Count -gt 0) {
        $warningSuffix = "`n`nThe following action(s) are not reversible from backup:`n - " + (($oneShotTweaks | Select-Object -ExpandProperty Name) -join "`n - ")
    }

    $confirm = [System.Windows.MessageBox]::Show(
        "You are about to apply $($selectedTweaks.Count) tweak(s) across $($selectedCategories.Count) $categoryLabel.`n`nA backup of your current settings will be created automatically before any reversible changes are made.$warningSuffix`n`nDo you want to continue?",
        "Confirm Apply",
        "YesNo", "Question"
    )

    if ($confirm -ne "Yes") { return }

    Set-Status -Text "Creating backup..." -Color "#f9e2af"

    try {
        $backupPath = New-SettingsBackup -TweakList $selectedTweaks
        Set-Status -Text "Backup created: $(Split-Path $backupPath -Leaf)" -Color "#a6e3a1"
    } catch {
        Set-Status -Text "Backup failed: $($_.Exception.Message)" -Color "#f38ba8"
        $continueAnyway = [System.Windows.MessageBox]::Show(
            "Failed to create backup: $($_.Exception.Message)`n`nDo you want to continue without a backup?",
            "Backup Failed",
            "YesNo", "Warning"
        )
        if ($continueAnyway -ne "Yes") { return }
    }

    # Try to create system restore point
    Set-Status -Text "Creating system restore point..." -Color "#f9e2af"
    $rpResult = New-SystemRestorePoint -Description "Win11 Optimizer - Before applying tweaks"

    $successCount = 0
    $failCount = 0
    $total = $selectedTweaks.Count
    $current = 0

    foreach ($tweak in $selectedTweaks) {
        $current++
        Set-Status -Text "Applying ($current/$total): $($tweak.Name)..." -Color "#89b4fa"

        try {
            $applied = $false
            switch ($tweak.Type) {
                "Registry" {
                    if ($tweak.ApplyFunction) {
                        & $tweak.ApplyFunction
                        $applied = $true
                    }
                }
                "Custom" {
                    if ($tweak.ApplyFunction) {
                        $result = & $tweak.ApplyFunction
                        $applied = if ($result -is [bool]) { $result } else { $true }
                    }
                }
                "Service" {
                    $applied = Disable-WindowsService -ServiceName $tweak.ServiceName
                }
                "AppxPackage" {
                    $applied = Remove-BloatwareApp -PackageName $tweak.PackageName
                }
                "Action" {
                    if ($tweak.ApplyFunction) {
                        & $tweak.ApplyFunction | Out-Null
                        $applied = $true
                    }
                }
            }

            if ($applied) {
                $successCount++
            } else {
                $failCount++
            }
        } catch {
            $failCount++
        }
    }

    if ($failCount -eq 0) {
        Set-Status -Text "Done! Applied $successCount tweak(s) successfully." -Color "#a6e3a1"
    } else {
        Set-Status -Text "Completed: $successCount succeeded, $failCount failed." -Color "#f9e2af"
    }

    [System.Windows.MessageBox]::Show(
        "Operation complete!`n`n  Applied: $successCount`n  Failed: $failCount`n`nSome changes may require a restart to take effect.",
        "Win11 Optimizer",
        "OK", "Information"
    )

    Refresh-TweakSelectionState
    Show-Category -Category $script:currentCategory
})

# ── REVERT BUTTON ──

$btnRevert.Add_Click({
    $backups = Get-BackupList

    if ($backups.Count -eq 0) {
        [System.Windows.MessageBox]::Show(
            "No backups found. You need to apply tweaks with 'Create Backup & Apply' first.",
            "No Backups",
            "OK", "Information"
        )
        return
    }

    # Build a selection dialog
    $selectWindow = New-Object System.Windows.Window
    $selectWindow.Title = "Select Backup to Restore"
    $selectWindow.Width = 550
    $selectWindow.Height = 400
    $selectWindow.WindowStartupLocation = "CenterOwner"
    $selectWindow.Owner = $window
    $selectWindow.Background = [System.Windows.Media.BrushConverter]::new().ConvertFromString("#1e1e2e")
    $selectWindow.Foreground = [System.Windows.Media.BrushConverter]::new().ConvertFromString("#cdd6f4")
    $selectWindow.FontFamily = [System.Windows.Media.FontFamily]::new("Segoe UI")

    $dockPanel = New-Object System.Windows.Controls.DockPanel
    $dockPanel.Margin = [System.Windows.Thickness]::new(16)

    $headerText = New-Object System.Windows.Controls.TextBlock
    $headerText.Text = "Select a backup to restore:"
    $headerText.FontSize = 14
    $headerText.FontWeight = "SemiBold"
    $headerText.Foreground = [System.Windows.Media.BrushConverter]::new().ConvertFromString("#cdd6f4")
    $headerText.Margin = [System.Windows.Thickness]::new(0, 0, 0, 12)
    [System.Windows.Controls.DockPanel]::SetDock($headerText, "Top")
    $dockPanel.Children.Add($headerText) | Out-Null

    $buttonPanel = New-Object System.Windows.Controls.StackPanel
    $buttonPanel.Orientation = "Horizontal"
    $buttonPanel.HorizontalAlignment = "Right"
    $buttonPanel.Margin = [System.Windows.Thickness]::new(0, 12, 0, 0)
    [System.Windows.Controls.DockPanel]::SetDock($buttonPanel, "Bottom")

    $btnRestoreConfirm = New-Object System.Windows.Controls.Button
    $btnRestoreConfirm.Content = "Restore Selected"
    $btnRestoreConfirm.Padding = [System.Windows.Thickness]::new(16, 8, 16, 8)
    $btnRestoreConfirm.Background = [System.Windows.Media.BrushConverter]::new().ConvertFromString("#3b5998")
    $btnRestoreConfirm.Foreground = [System.Windows.Media.BrushConverter]::new().ConvertFromString("#cdd6f4")
    $btnRestoreConfirm.BorderBrush = [System.Windows.Media.BrushConverter]::new().ConvertFromString("#4a6baf")
    $btnRestoreConfirm.Cursor = [System.Windows.Input.Cursors]::Hand
    $btnRestoreConfirm.Margin = [System.Windows.Thickness]::new(8, 0, 0, 0)

    $btnRestoreCancel = New-Object System.Windows.Controls.Button
    $btnRestoreCancel.Content = "Cancel"
    $btnRestoreCancel.Padding = [System.Windows.Thickness]::new(16, 8, 16, 8)
    $btnRestoreCancel.Background = [System.Windows.Media.BrushConverter]::new().ConvertFromString("#313244")
    $btnRestoreCancel.Foreground = [System.Windows.Media.BrushConverter]::new().ConvertFromString("#cdd6f4")
    $btnRestoreCancel.BorderBrush = [System.Windows.Media.BrushConverter]::new().ConvertFromString("#45475a")
    $btnRestoreCancel.Cursor = [System.Windows.Input.Cursors]::Hand

    $buttonPanel.Children.Add($btnRestoreCancel) | Out-Null
    $buttonPanel.Children.Add($btnRestoreConfirm) | Out-Null
    $dockPanel.Children.Add($buttonPanel) | Out-Null

    $listBox = New-Object System.Windows.Controls.ListBox
    $listBox.Background = [System.Windows.Media.BrushConverter]::new().ConvertFromString("#181825")
    $listBox.Foreground = [System.Windows.Media.BrushConverter]::new().ConvertFromString("#cdd6f4")
    $listBox.BorderBrush = [System.Windows.Media.BrushConverter]::new().ConvertFromString("#45475a")
    $listBox.BorderThickness = [System.Windows.Thickness]::new(1)

    foreach ($b in $backups) {
        $item = New-Object System.Windows.Controls.ListBoxItem
        $item.Content = "$($b.timestamp)  |  Registry: $($b.registryCount)  Services: $($b.servicesCount)  Apps: $($b.appxCount)"
        $item.Tag = $b.filepath
        $item.Padding = [System.Windows.Thickness]::new(10, 6, 10, 6)
        $item.Foreground = [System.Windows.Media.BrushConverter]::new().ConvertFromString("#cdd6f4")
        $listBox.Items.Add($item) | Out-Null
    }

    if ($listBox.Items.Count -gt 0) { $listBox.SelectedIndex = 0 }

    $dockPanel.Children.Add($listBox) | Out-Null
    $selectWindow.Content = $dockPanel

    $script:selectedBackupPath = $null

    $btnRestoreCancel.Add_Click({ $selectWindow.Close() })
    $btnRestoreConfirm.Add_Click({
        if ($listBox.SelectedItem) {
            $script:selectedBackupPath = $listBox.SelectedItem.Tag
            $selectWindow.Close()
        }
    })

    $selectWindow.ShowDialog() | Out-Null

    if (-not $script:selectedBackupPath) { return }

    $confirm = [System.Windows.MessageBox]::Show(
        "This will restore all settings from the selected backup.`n`nDo you want to continue?",
        "Confirm Restore",
        "YesNo", "Warning"
    )

    if ($confirm -ne "Yes") { return }

    Set-Status -Text "Restoring from backup..." -Color "#f9e2af"

    try {
        $results = Restore-SettingsBackup -BackupFilePath $script:selectedBackupPath

        if ($results.failed -eq 0) {
            Set-Status -Text "Restore complete! $($results.success) setting(s) restored." -Color "#a6e3a1"
        } else {
            Set-Status -Text "Restore done: $($results.success) succeeded, $($results.failed) failed." -Color "#f9e2af"
        }

        $errorMsg = ""
        if ($results.errors.Count -gt 0) {
            $errorMsg = "`n`nErrors:`n" + ($results.errors | Select-Object -First 5 | ForEach-Object { "  - $_" }) -join "`n"
        }

        [System.Windows.MessageBox]::Show(
            "Restore complete!`n`n  Restored: $($results.success)`n  Failed: $($results.failed)$errorMsg`n`nSome changes may require a restart to take effect.",
            "Win11 Optimizer",
            "OK", "Information"
        )

        Refresh-TweakSelectionState
        Show-Category -Category $script:currentCategory
    } catch {
        Set-Status -Text "Restore failed: $($_.Exception.Message)" -Color "#f38ba8"
        [System.Windows.MessageBox]::Show(
            "Restore failed:`n$($_.Exception.Message)",
            "Error",
            "OK", "Error"
        )
    }
})

# ── VIEW BACKUPS BUTTON ──

$btnViewBackups.Add_Click({
    $backupDir = Join-Path $scriptDir "backups"
    if (Test-Path $backupDir) {
        Start-Process explorer.exe -ArgumentList $backupDir
    } else {
        [System.Windows.MessageBox]::Show(
            "No backups directory found. Backups are created automatically when you apply tweaks.",
            "No Backups",
            "OK", "Information"
        )
    }
})

# ── INITIAL RENDER ──

Refresh-TweakSelectionState
Show-Category -Category $script:categories[0]

# ── SHOW WINDOW ──

$window.ShowDialog() | Out-Null
