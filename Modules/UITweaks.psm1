function Initialize-RegistryPath {
    param([string]$Path)

    if (-not (Test-Path $Path)) {
        New-Item -Path $Path -Force | Out-Null
    }
}

function Set-DefaultRegistryValue {
    param(
        [string]$Path,
        [string]$Value = ""
    )

    if ($Path -notmatch '^(HKLM|HKCU):\\(.+)$') {
        throw "Unsupported registry path: $Path"
    }

    $hive = switch ($matches[1]) {
        "HKLM" { [Microsoft.Win32.Registry]::LocalMachine }
        "HKCU" { [Microsoft.Win32.Registry]::CurrentUser }
    }

    $subKey = $hive.CreateSubKey($matches[2])
    try {
        $subKey.SetValue("", $Value, [Microsoft.Win32.RegistryValueKind]::String)
    } finally {
        $subKey.Close()
    }
}

function Disable-Widgets {
    $path = "HKLM:\SOFTWARE\Policies\Microsoft\Dsh"
    Initialize-RegistryPath -Path $path
    Initialize-RegistryPath -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced"
    Set-ItemProperty -Path $path -Name "AllowNewsAndInterests" -Type DWord -Value 0 -Force

    $pathUser = "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced"
    Set-ItemProperty -Path $pathUser -Name "TaskbarDa" -Type DWord -Value 0 -Force
}

function Enable-Widgets {
    Initialize-RegistryPath -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced"
    Remove-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Dsh" -Name "AllowNewsAndInterests" -ErrorAction SilentlyContinue
    Set-ItemProperty -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "TaskbarDa" -Type DWord -Value 1 -Force
}

function Get-WidgetsStatus {
    try {
        $val = Get-ItemPropertyValue -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "TaskbarDa" -ErrorAction Stop
        return $val -eq 0
    } catch { return $false }
}

function Disable-SearchHighlights {
    $path = "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\SearchSettings"
    Initialize-RegistryPath -Path $path
    Set-ItemProperty -Path $path -Name "IsDynamicSearchBoxEnabled" -Type DWord -Value 0 -Force
}

function Enable-SearchHighlights {
    Initialize-RegistryPath -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\SearchSettings"
    Set-ItemProperty -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\SearchSettings" -Name "IsDynamicSearchBoxEnabled" -Type DWord -Value 1 -Force
}

function Get-SearchHighlightsStatus {
    try {
        $val = Get-ItemPropertyValue -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\SearchSettings" -Name "IsDynamicSearchBoxEnabled" -ErrorAction Stop
        return $val -eq 0
    } catch { return $false }
}

function Disable-ChatIcon {
    $path = "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced"
    Initialize-RegistryPath -Path $path
    Set-ItemProperty -Path $path -Name "TaskbarMn" -Type DWord -Value 0 -Force
}

function Enable-ChatIcon {
    Initialize-RegistryPath -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced"
    Set-ItemProperty -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "TaskbarMn" -Type DWord -Value 1 -Force
}

function Get-ChatIconStatus {
    try {
        $val = Get-ItemPropertyValue -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "TaskbarMn" -ErrorAction Stop
        return $val -eq 0
    } catch { return $false }
}

function Disable-ModernContextMenu {
    $path = "HKCU:\SOFTWARE\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}\InprocServer32"
    Initialize-RegistryPath -Path $path
    Set-DefaultRegistryValue -Path $path -Value ""
}

function Enable-ModernContextMenu {
    Remove-Item -Path "HKCU:\SOFTWARE\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}" -Recurse -Force -ErrorAction SilentlyContinue
}

function Get-ModernContextMenuStatus {
    return Test-Path "HKCU:\SOFTWARE\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}\InprocServer32"
}

function Disable-SnapAssistSuggestions {
    $path = "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced"
    Initialize-RegistryPath -Path $path
    Set-ItemProperty -Path $path -Name "SnapAssist" -Type DWord -Value 0 -Force
}

function Enable-SnapAssistSuggestions {
    Initialize-RegistryPath -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced"
    Set-ItemProperty -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "SnapAssist" -Type DWord -Value 1 -Force
}

function Get-SnapAssistSuggestionsStatus {
    try {
        $val = Get-ItemPropertyValue -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "SnapAssist" -ErrorAction Stop
        return $val -eq 0
    } catch { return $false }
}

function Disable-TipsNotifications {
    $path = "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\ContentDeliveryManager"
    Initialize-RegistryPath -Path $path
    Set-ItemProperty -Path $path -Name "SubscribedContent-338389Enabled" -Type DWord -Value 0 -Force
    Set-ItemProperty -Path $path -Name "SubscribedContent-310093Enabled" -Type DWord -Value 0 -Force
    Set-ItemProperty -Path $path -Name "SubscribedContent-338393Enabled" -Type DWord -Value 0 -Force
}

function Enable-TipsNotifications {
    $path = "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\ContentDeliveryManager"
    Initialize-RegistryPath -Path $path
    Set-ItemProperty -Path $path -Name "SubscribedContent-338389Enabled" -Type DWord -Value 1 -Force
    Set-ItemProperty -Path $path -Name "SubscribedContent-310093Enabled" -Type DWord -Value 1 -Force
    Set-ItemProperty -Path $path -Name "SubscribedContent-338393Enabled" -Type DWord -Value 1 -Force
}

function Get-TipsNotificationsStatus {
    try {
        $val = Get-ItemPropertyValue -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" -Name "SubscribedContent-338389Enabled" -ErrorAction Stop
        return $val -eq 0
    } catch { return $false }
}

function Disable-StartMenuRecommended {
    $path = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\Explorer"
    Initialize-RegistryPath -Path $path
    Initialize-RegistryPath -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced"
    Set-ItemProperty -Path $path -Name "HideRecommendedSection" -Type DWord -Value 1 -Force

    $pathUser = "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced"
    Set-ItemProperty -Path $pathUser -Name "Start_IrisRecommendations" -Type DWord -Value 0 -Force
}

function Enable-StartMenuRecommended {
    Initialize-RegistryPath -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced"
    Remove-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\Explorer" -Name "HideRecommendedSection" -ErrorAction SilentlyContinue
    Set-ItemProperty -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "Start_IrisRecommendations" -Type DWord -Value 1 -Force
}

function Get-StartMenuRecommendedStatus {
    try {
        $val = Get-ItemPropertyValue -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "Start_IrisRecommendations" -ErrorAction Stop
        return $val -eq 0
    } catch { return $false }
}

function Disable-TaskViewButton {
    Initialize-RegistryPath -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced"
    Set-ItemProperty -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "ShowTaskViewButton" -Type DWord -Value 0 -Force
}

function Enable-TaskViewButton {
    Initialize-RegistryPath -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced"
    Set-ItemProperty -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "ShowTaskViewButton" -Type DWord -Value 1 -Force
}

function Get-TaskViewButtonStatus {
    try {
        $val = Get-ItemPropertyValue -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "ShowTaskViewButton" -ErrorAction Stop
        return $val -eq 0
    } catch { return $false }
}

Export-ModuleMember -Function *
