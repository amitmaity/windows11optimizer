function Initialize-RegistryPath {
    param([string]$Path)

    if (-not (Test-Path $Path)) {
        New-Item -Path $Path -Force | Out-Null
    }
}

function Disable-VisualEffects {
    $path = "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects"
    Initialize-RegistryPath -Path $path
    Set-ItemProperty -Path $path -Name "VisualFXSetting" -Type DWord -Value 2 -Force

    $advPath = "HKCU:\Control Panel\Desktop"
    Initialize-RegistryPath -Path $advPath
    Set-ItemProperty -Path $advPath -Name "UserPreferencesMask" -Type Binary -Value ([byte[]](0x90,0x12,0x03,0x80,0x10,0x00,0x00,0x00)) -Force
}

function Enable-VisualEffects {
    $path = "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects"
    Initialize-RegistryPath -Path $path
    Set-ItemProperty -Path $path -Name "VisualFXSetting" -Type DWord -Value 1 -Force

    $advPath = "HKCU:\Control Panel\Desktop"
    Initialize-RegistryPath -Path $advPath
    Set-ItemProperty -Path $advPath -Name "UserPreferencesMask" -Type Binary -Value ([byte[]](0x9E,0x3E,0x07,0x80,0x12,0x00,0x00,0x00)) -Force
}

function Get-VisualEffectsStatus {
    try {
        $val = Get-ItemPropertyValue -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects" -Name "VisualFXSetting" -ErrorAction Stop
        return $val -eq 2
    } catch { return $false }
}

function Enable-HighPerformancePower {
    try {
        $guid = "8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c"
        powercfg /setactive $guid
        return $true
    } catch { return $false }
}

function Enable-BalancedPower {
    try {
        $guid = "381b4222-f694-41f0-9685-ff5bb260df2e"
        powercfg /setactive $guid
        return $true
    } catch { return $false }
}

function Get-ActivePowerSchemeState {
    try {
        $output = powercfg /getactivescheme
        if ($output -match '([a-fA-F0-9-]{36})') {
            return @{
                Guid = $matches[1]
            }
        }
    } catch {}

    return $null
}

function Restore-PowerSchemeState {
    param($State)

    if ($State -and $State.Guid) {
        powercfg /setactive $State.Guid | Out-Null
    }
}

function Get-HighPerformancePowerStatus {
    try {
        $output = powercfg /getactivescheme
        return $output -match "8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c"
    } catch { return $false }
}

function Disable-GameBar {
    $path = "HKCU:\SOFTWARE\Microsoft\GameBar"
    Initialize-RegistryPath -Path $path
    Set-ItemProperty -Path $path -Name "AutoGameModeEnabled" -Type DWord -Value 0 -Force
    Set-ItemProperty -Path $path -Name "UseNexusForGameBarEnabled" -Type DWord -Value 0 -Force

    $pathPolicy = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\GameDVR"
    Initialize-RegistryPath -Path $pathPolicy
    Set-ItemProperty -Path $pathPolicy -Name "AllowGameDVR" -Type DWord -Value 0 -Force
}

function Enable-GameBar {
    Initialize-RegistryPath -Path "HKCU:\SOFTWARE\Microsoft\GameBar"
    Set-ItemProperty -Path "HKCU:\SOFTWARE\Microsoft\GameBar" -Name "AutoGameModeEnabled" -Type DWord -Value 1 -Force
    Set-ItemProperty -Path "HKCU:\SOFTWARE\Microsoft\GameBar" -Name "UseNexusForGameBarEnabled" -Type DWord -Value 1 -Force
    Remove-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\GameDVR" -Name "AllowGameDVR" -ErrorAction SilentlyContinue
}

function Get-GameBarStatus {
    try {
        $val = Get-ItemPropertyValue -Path "HKCU:\SOFTWARE\Microsoft\GameBar" -Name "UseNexusForGameBarEnabled" -ErrorAction Stop
        return $val -eq 0
    } catch { return $false }
}

function Disable-GameMode {
    Initialize-RegistryPath -Path "HKCU:\SOFTWARE\Microsoft\GameBar"
    Set-ItemProperty -Path "HKCU:\SOFTWARE\Microsoft\GameBar" -Name "AllowAutoGameMode" -Type DWord -Value 0 -Force
}

function Enable-GameMode {
    Initialize-RegistryPath -Path "HKCU:\SOFTWARE\Microsoft\GameBar"
    Set-ItemProperty -Path "HKCU:\SOFTWARE\Microsoft\GameBar" -Name "AllowAutoGameMode" -Type DWord -Value 1 -Force
}

function Get-GameModeStatus {
    try {
        $val = Get-ItemPropertyValue -Path "HKCU:\SOFTWARE\Microsoft\GameBar" -Name "AllowAutoGameMode" -ErrorAction Stop
        return $val -eq 0
    } catch { return $false }
}

function Disable-StartupDelay {
    $path = "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Serialize"
    Initialize-RegistryPath -Path $path
    Set-ItemProperty -Path $path -Name "StartupDelayInMSec" -Type DWord -Value 0 -Force
}

function Enable-StartupDelay {
    Remove-Item -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Serialize" -Recurse -Force -ErrorAction SilentlyContinue
}

function Get-StartupDelayStatus {
    try {
        $val = Get-ItemPropertyValue -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Serialize" -Name "StartupDelayInMSec" -ErrorAction Stop
        return $val -eq 0
    } catch { return $false }
}

function Disable-Hibernation {
    powercfg /hibernate off
}

function Enable-Hibernation {
    powercfg /hibernate on
}

function Get-HibernationState {
    try {
        $output = powercfg /a
        return @{
            Enabled = -not ($output -match "Hibernation has not been enabled")
        }
    } catch {
        return $null
    }
}

function Restore-HibernationState {
    param($State)

    if ($null -eq $State) {
        return
    }

    if ($State.Enabled) {
        powercfg /hibernate on | Out-Null
    } else {
        powercfg /hibernate off | Out-Null
    }
}

function Get-HibernationStatus {
    try {
        $output = powercfg /a
        return $output -match "Hibernation has not been enabled"
    } catch { return $false }
}

function Invoke-TempCleanup {
    $paths = @(
        "$env:TEMP\*",
        "$env:WINDIR\Temp\*",
        "$env:WINDIR\Prefetch\*"
    )
    $totalCleaned = 0
    foreach ($p in $paths) {
        try {
            $items = Get-ChildItem -Path $p -Recurse -Force -ErrorAction SilentlyContinue
            $totalCleaned += ($items | Measure-Object -Property Length -Sum).Sum
            Remove-Item -Path $p -Recurse -Force -ErrorAction SilentlyContinue
        } catch {}
    }
    return [math]::Round($totalCleaned / 1MB, 2)
}

function Disable-MouseAcceleration {
    $path = "HKCU:\Control Panel\Mouse"
    Initialize-RegistryPath -Path $path
    Set-ItemProperty -Path $path -Name "MouseSpeed" -Type String -Value "0" -Force
    Set-ItemProperty -Path $path -Name "MouseThreshold1" -Type String -Value "0" -Force
    Set-ItemProperty -Path $path -Name "MouseThreshold2" -Type String -Value "0" -Force
}

function Enable-MouseAcceleration {
    $path = "HKCU:\Control Panel\Mouse"
    Initialize-RegistryPath -Path $path
    Set-ItemProperty -Path $path -Name "MouseSpeed" -Type String -Value "1" -Force
    Set-ItemProperty -Path $path -Name "MouseThreshold1" -Type String -Value "6" -Force
    Set-ItemProperty -Path $path -Name "MouseThreshold2" -Type String -Value "10" -Force
}

function Get-MouseAccelerationStatus {
    try {
        $val = Get-ItemPropertyValue -Path "HKCU:\Control Panel\Mouse" -Name "MouseSpeed" -ErrorAction Stop
        return $val -eq "0"
    } catch { return $false }
}

Export-ModuleMember -Function *
