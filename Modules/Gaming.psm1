function Initialize-RegistryPath {
    param([string]$Path)

    if (-not (Test-Path $Path)) {
        New-Item -Path $Path -Force | Out-Null
    }
}

# ── WINDOWS GAME MODE ──

function Enable-WindowsGameMode {
    $path = "HKCU:\SOFTWARE\Microsoft\GameBar"
    Initialize-RegistryPath -Path $path
    Set-ItemProperty -Path $path -Name "AllowAutoGameMode" -Type DWord -Value 1 -Force
    Set-ItemProperty -Path $path -Name "AutoGameModeEnabled" -Type DWord -Value 1 -Force
}

function Disable-WindowsGameMode {
    $path = "HKCU:\SOFTWARE\Microsoft\GameBar"
    Initialize-RegistryPath -Path $path
    Set-ItemProperty -Path $path -Name "AllowAutoGameMode" -Type DWord -Value 0 -Force
    Set-ItemProperty -Path $path -Name "AutoGameModeEnabled" -Type DWord -Value 0 -Force
}

function Get-WindowsGameModeStatus {
    try {
        $val = Get-ItemPropertyValue -Path "HKCU:\SOFTWARE\Microsoft\GameBar" -Name "AutoGameModeEnabled" -ErrorAction Stop
        return $val -eq 1
    } catch { return $false }
}

# ── HARDWARE-ACCELERATED GPU SCHEDULING (HAGS) ──

function Enable-GpuScheduling {
    $path = "HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers"
    Initialize-RegistryPath -Path $path
    Set-ItemProperty -Path $path -Name "HwSchMode" -Type DWord -Value 2 -Force
}

function Disable-GpuScheduling {
    $path = "HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers"
    Initialize-RegistryPath -Path $path
    Set-ItemProperty -Path $path -Name "HwSchMode" -Type DWord -Value 1 -Force
}

function Get-GpuSchedulingStatus {
    try {
        $val = Get-ItemPropertyValue -Path "HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers" -Name "HwSchMode" -ErrorAction Stop
        return $val -eq 2
    } catch { return $false }
}

# ── GAMES TASK SCHEDULING PRIORITY ──

function Enable-GamesTaskPriority {
    $path = "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile\Tasks\Games"
    Initialize-RegistryPath -Path $path
    Set-ItemProperty -Path $path -Name "GPU Priority" -Type DWord -Value 8 -Force
    Set-ItemProperty -Path $path -Name "Priority" -Type DWord -Value 6 -Force
    Set-ItemProperty -Path $path -Name "Scheduling Category" -Type String -Value "High" -Force
    Set-ItemProperty -Path $path -Name "SFIO Priority" -Type String -Value "High" -Force
}

function Disable-GamesTaskPriority {
    $path = "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile\Tasks\Games"
    Initialize-RegistryPath -Path $path
    Set-ItemProperty -Path $path -Name "GPU Priority" -Type DWord -Value 8 -Force
    Set-ItemProperty -Path $path -Name "Priority" -Type DWord -Value 2 -Force
    Set-ItemProperty -Path $path -Name "Scheduling Category" -Type String -Value "Medium" -Force
    Set-ItemProperty -Path $path -Name "SFIO Priority" -Type String -Value "Normal" -Force
}

function Get-GamesTaskPriorityStatus {
    try {
        $path = "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile\Tasks\Games"
        $prio = Get-ItemPropertyValue -Path $path -Name "Priority" -ErrorAction Stop
        $sched = Get-ItemPropertyValue -Path $path -Name "Scheduling Category" -ErrorAction Stop
        return ($prio -eq 6 -and $sched -eq "High")
    } catch { return $false }
}

# ── SYSTEM RESPONSIVENESS (RESERVE LESS CPU FOR BACKGROUND) ──

function Enable-GamingResponsiveness {
    $path = "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile"
    Initialize-RegistryPath -Path $path
    Set-ItemProperty -Path $path -Name "SystemResponsiveness" -Type DWord -Value 10 -Force
}

function Disable-GamingResponsiveness {
    $path = "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile"
    Initialize-RegistryPath -Path $path
    Set-ItemProperty -Path $path -Name "SystemResponsiveness" -Type DWord -Value 20 -Force
}

function Get-GamingResponsivenessStatus {
    try {
        $val = Get-ItemPropertyValue -Path "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile" -Name "SystemResponsiveness" -ErrorAction Stop
        return $val -le 10
    } catch { return $false }
}

# ── POWER THROTTLING ──

function Disable-PowerThrottling {
    $path = "HKLM:\SYSTEM\CurrentControlSet\Control\Power\PowerThrottling"
    Initialize-RegistryPath -Path $path
    Set-ItemProperty -Path $path -Name "PowerThrottlingOff" -Type DWord -Value 1 -Force
}

function Enable-PowerThrottling {
    Remove-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Power\PowerThrottling" -Name "PowerThrottlingOff" -ErrorAction SilentlyContinue
}

function Get-PowerThrottlingStatus {
    try {
        $val = Get-ItemPropertyValue -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Power\PowerThrottling" -Name "PowerThrottlingOff" -ErrorAction Stop
        return $val -eq 1
    } catch { return $false }
}

# ── FULLSCREEN OPTIMIZATIONS ──

function Disable-FullscreenOptimizations {
    $path = "HKCU:\System\GameConfigStore"
    Initialize-RegistryPath -Path $path
    Set-ItemProperty -Path $path -Name "GameDVR_FSEBehaviorMode" -Type DWord -Value 2 -Force
    Set-ItemProperty -Path $path -Name "GameDVR_HonorUserFSEBehaviorMode" -Type DWord -Value 1 -Force
    Set-ItemProperty -Path $path -Name "GameDVR_DXGIHonorFSEWindowsCompatible" -Type DWord -Value 1 -Force
    Set-ItemProperty -Path $path -Name "GameDVR_EFSEFeatureFlags" -Type DWord -Value 0 -Force
}

function Enable-FullscreenOptimizations {
    $path = "HKCU:\System\GameConfigStore"
    Initialize-RegistryPath -Path $path
    Set-ItemProperty -Path $path -Name "GameDVR_FSEBehaviorMode" -Type DWord -Value 0 -Force
    Set-ItemProperty -Path $path -Name "GameDVR_HonorUserFSEBehaviorMode" -Type DWord -Value 0 -Force
    Set-ItemProperty -Path $path -Name "GameDVR_DXGIHonorFSEWindowsCompatible" -Type DWord -Value 0 -Force
    Set-ItemProperty -Path $path -Name "GameDVR_EFSEFeatureFlags" -Type DWord -Value 1 -Force
}

function Get-FullscreenOptimizationsStatus {
    try {
        $val = Get-ItemPropertyValue -Path "HKCU:\System\GameConfigStore" -Name "GameDVR_FSEBehaviorMode" -ErrorAction Stop
        return $val -eq 2
    } catch { return $false }
}

# ── GAME DVR BACKGROUND RECORDING ──

function Disable-GameDvrRecording {
    $store = "HKCU:\System\GameConfigStore"
    Initialize-RegistryPath -Path $store
    Set-ItemProperty -Path $store -Name "GameDVR_Enabled" -Type DWord -Value 0 -Force

    $policy = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\GameDVR"
    Initialize-RegistryPath -Path $policy
    Set-ItemProperty -Path $policy -Name "AllowGameDVR" -Type DWord -Value 0 -Force
}

function Enable-GameDvrRecording {
    $store = "HKCU:\System\GameConfigStore"
    Initialize-RegistryPath -Path $store
    Set-ItemProperty -Path $store -Name "GameDVR_Enabled" -Type DWord -Value 1 -Force
    Remove-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\GameDVR" -Name "AllowGameDVR" -ErrorAction SilentlyContinue
}

function Get-GameDvrRecordingStatus {
    try {
        $val = Get-ItemPropertyValue -Path "HKCU:\System\GameConfigStore" -Name "GameDVR_Enabled" -ErrorAction Stop
        return $val -eq 0
    } catch { return $false }
}

# ── XBOX GAME BAR ──

function Enable-XboxGameBar {
    $path = "HKCU:\SOFTWARE\Microsoft\GameBar"
    Initialize-RegistryPath -Path $path
    Set-ItemProperty -Path $path -Name "UseNexusForGameBarEnabled" -Type DWord -Value 1 -Force

    $store = "HKCU:\System\GameConfigStore"
    Initialize-RegistryPath -Path $store
    Set-ItemProperty -Path $store -Name "GameDVR_Enabled" -Type DWord -Value 1 -Force

    $gameDvr = "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\GameDVR"
    Initialize-RegistryPath -Path $gameDvr
    Set-ItemProperty -Path $gameDvr -Name "AppCaptureEnabled" -Type DWord -Value 1 -Force
}

function Disable-XboxGameBar {
    $path = "HKCU:\SOFTWARE\Microsoft\GameBar"
    Initialize-RegistryPath -Path $path
    Set-ItemProperty -Path $path -Name "UseNexusForGameBarEnabled" -Type DWord -Value 0 -Force

    $gameDvr = "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\GameDVR"
    Initialize-RegistryPath -Path $gameDvr
    Set-ItemProperty -Path $gameDvr -Name "AppCaptureEnabled" -Type DWord -Value 0 -Force
}

function Get-XboxGameBarStatus {
    try {
        $val = Get-ItemPropertyValue -Path "HKCU:\SOFTWARE\Microsoft\GameBar" -Name "UseNexusForGameBarEnabled" -ErrorAction Stop
        return $val -eq 1
    } catch { return $false }
}

# ── ULTIMATE PERFORMANCE POWER PLAN ──

$Script:UltimatePerfGuid = "e9a42b02-d5df-448d-aa00-03f14749eb61"

function Enable-UltimatePerformancePower {
    try {
        $list = (powercfg /list 2>$null | Out-String)
        if ($list -notmatch [regex]::Escape($Script:UltimatePerfGuid)) {
            powercfg -duplicatescheme $Script:UltimatePerfGuid 2>$null | Out-Null
        }
        powercfg /setactive $Script:UltimatePerfGuid | Out-Null
        return $true
    } catch { return $false }
}

function Get-UltimatePerformancePowerStatus {
    try {
        $output = powercfg /getactivescheme
        return $output -match $Script:UltimatePerfGuid
    } catch { return $false }
}

Export-ModuleMember -Function *
