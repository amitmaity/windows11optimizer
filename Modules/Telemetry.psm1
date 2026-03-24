function Initialize-RegistryPath {
    param([string]$Path)

    if (-not (Test-Path $Path)) {
        New-Item -Path $Path -Force | Out-Null
    }
}

function Disable-Telemetry {
    Initialize-RegistryPath -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection"
    Initialize-RegistryPath -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\DataCollection"
    Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection" -Name "AllowTelemetry" -Type DWord -Value 0 -Force
    Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\DataCollection" -Name "AllowTelemetry" -Type DWord -Value 0 -Force
}

function Enable-Telemetry {
    Initialize-RegistryPath -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection"
    Initialize-RegistryPath -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\DataCollection"
    Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection" -Name "AllowTelemetry" -Type DWord -Value 3 -Force
    Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\DataCollection" -Name "AllowTelemetry" -Type DWord -Value 3 -Force
}

function Get-TelemetryStatus {
    try {
        $val = Get-ItemPropertyValue -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection" -Name "AllowTelemetry" -ErrorAction Stop
        return $val -eq 0
    } catch { return $false }
}

function Disable-DiagnosticData {
    $path = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection"
    Initialize-RegistryPath -Path $path
    Set-ItemProperty -Path $path -Name "AllowTelemetry" -Type DWord -Value 0 -Force
    Set-ItemProperty -Path $path -Name "LimitDiagnosticLogCollection" -Type DWord -Value 1 -Force
    Set-ItemProperty -Path $path -Name "DisableOneSettingsDownloads" -Type DWord -Value 1 -Force
}

function Enable-DiagnosticData {
    $path = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection"
    Remove-ItemProperty -Path $path -Name "LimitDiagnosticLogCollection" -ErrorAction SilentlyContinue
    Remove-ItemProperty -Path $path -Name "DisableOneSettingsDownloads" -ErrorAction SilentlyContinue
}

function Get-DiagnosticDataStatus {
    try {
        $val = Get-ItemPropertyValue -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection" -Name "LimitDiagnosticLogCollection" -ErrorAction Stop
        return $val -eq 1
    } catch { return $false }
}

function Disable-FeedbackNotifications {
    $path = "HKCU:\SOFTWARE\Microsoft\Siuf\Rules"
    Initialize-RegistryPath -Path $path
    Set-ItemProperty -Path $path -Name "NumberOfSIUFInPeriod" -Type DWord -Value 0 -Force
    Set-ItemProperty -Path $path -Name "PeriodInNanoSeconds" -Type DWord -Value 0 -Force
}

function Enable-FeedbackNotifications {
    Remove-Item -Path "HKCU:\SOFTWARE\Microsoft\Siuf\Rules" -Recurse -ErrorAction SilentlyContinue
}

function Get-FeedbackNotificationsStatus {
    try {
        $val = Get-ItemPropertyValue -Path "HKCU:\SOFTWARE\Microsoft\Siuf\Rules" -Name "NumberOfSIUFInPeriod" -ErrorAction Stop
        return $val -eq 0
    } catch { return $false }
}

function Disable-AppLaunchTracking {
    Initialize-RegistryPath -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced"
    Set-ItemProperty -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "Start_TrackProgs" -Type DWord -Value 0 -Force
}

function Enable-AppLaunchTracking {
    Initialize-RegistryPath -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced"
    Set-ItemProperty -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "Start_TrackProgs" -Type DWord -Value 1 -Force
}

function Get-AppLaunchTrackingStatus {
    try {
        $val = Get-ItemPropertyValue -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "Start_TrackProgs" -ErrorAction Stop
        return $val -eq 0
    } catch { return $false }
}

function Disable-ActivityHistory {
    $path = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\System"
    Initialize-RegistryPath -Path $path
    Set-ItemProperty -Path $path -Name "EnableActivityFeed" -Type DWord -Value 0 -Force
    Set-ItemProperty -Path $path -Name "PublishUserActivities" -Type DWord -Value 0 -Force
    Set-ItemProperty -Path $path -Name "UploadUserActivities" -Type DWord -Value 0 -Force
}

function Enable-ActivityHistory {
    $path = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\System"
    Remove-ItemProperty -Path $path -Name "EnableActivityFeed" -ErrorAction SilentlyContinue
    Remove-ItemProperty -Path $path -Name "PublishUserActivities" -ErrorAction SilentlyContinue
    Remove-ItemProperty -Path $path -Name "UploadUserActivities" -ErrorAction SilentlyContinue
}

function Get-ActivityHistoryStatus {
    try {
        $val = Get-ItemPropertyValue -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\System" -Name "PublishUserActivities" -ErrorAction Stop
        return $val -eq 0
    } catch { return $false }
}

function Disable-TailoredExperiences {
    $path = "HKCU:\SOFTWARE\Policies\Microsoft\Windows\CloudContent"
    Initialize-RegistryPath -Path $path
    Set-ItemProperty -Path $path -Name "DisableTailoredExperiencesWithDiagnosticData" -Type DWord -Value 1 -Force
}

function Enable-TailoredExperiences {
    Remove-ItemProperty -Path "HKCU:\SOFTWARE\Policies\Microsoft\Windows\CloudContent" -Name "DisableTailoredExperiencesWithDiagnosticData" -ErrorAction SilentlyContinue
}

function Get-TailoredExperiencesStatus {
    try {
        $val = Get-ItemPropertyValue -Path "HKCU:\SOFTWARE\Policies\Microsoft\Windows\CloudContent" -Name "DisableTailoredExperiencesWithDiagnosticData" -ErrorAction Stop
        return $val -eq 1
    } catch { return $false }
}

function Disable-AdvertisingID {
    $path = "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\AdvertisingInfo"
    Initialize-RegistryPath -Path $path
    Set-ItemProperty -Path $path -Name "Enabled" -Type DWord -Value 0 -Force
}

function Enable-AdvertisingID {
    Initialize-RegistryPath -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\AdvertisingInfo"
    Set-ItemProperty -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\AdvertisingInfo" -Name "Enabled" -Type DWord -Value 1 -Force
}

function Get-AdvertisingIDStatus {
    try {
        $val = Get-ItemPropertyValue -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\AdvertisingInfo" -Name "Enabled" -ErrorAction Stop
        return $val -eq 0
    } catch { return $false }
}

function Disable-ErrorReporting {
    $path = "HKLM:\SOFTWARE\Microsoft\Windows\Windows Error Reporting"
    Initialize-RegistryPath -Path $path
    Set-ItemProperty -Path $path -Name "Disabled" -Type DWord -Value 1 -Force
}

function Enable-ErrorReporting {
    Initialize-RegistryPath -Path "HKLM:\SOFTWARE\Microsoft\Windows\Windows Error Reporting"
    Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows\Windows Error Reporting" -Name "Disabled" -Type DWord -Value 0 -Force
}

function Get-ErrorReportingStatus {
    try {
        $val = Get-ItemPropertyValue -Path "HKLM:\SOFTWARE\Microsoft\Windows\Windows Error Reporting" -Name "Disabled" -ErrorAction Stop
        return $val -eq 1
    } catch { return $false }
}

function Disable-CustomerExperience {
    $path = "HKLM:\SOFTWARE\Policies\Microsoft\SQMClient\Windows"
    Initialize-RegistryPath -Path $path
    Set-ItemProperty -Path $path -Name "CEIPEnable" -Type DWord -Value 0 -Force
}

function Enable-CustomerExperience {
    Remove-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\SQMClient\Windows" -Name "CEIPEnable" -ErrorAction SilentlyContinue
}

function Get-CustomerExperienceStatus {
    try {
        $val = Get-ItemPropertyValue -Path "HKLM:\SOFTWARE\Policies\Microsoft\SQMClient\Windows" -Name "CEIPEnable" -ErrorAction Stop
        return $val -eq 0
    } catch { return $false }
}

function Disable-DiagTrackLog {
    $path = "HKLM:\SYSTEM\CurrentControlSet\Control\WMI\Autologger\DiagTrack-Listener"
    if (Test-Path $path) {
        Set-ItemProperty -Path $path -Name "Start" -Type DWord -Value 0 -Force
    }
}

function Enable-DiagTrackLog {
    $path = "HKLM:\SYSTEM\CurrentControlSet\Control\WMI\Autologger\DiagTrack-Listener"
    if (Test-Path $path) {
        Set-ItemProperty -Path $path -Name "Start" -Type DWord -Value 1 -Force
    }
}

function Get-DiagTrackLogStatus {
    try {
        $val = Get-ItemPropertyValue -Path "HKLM:\SYSTEM\CurrentControlSet\Control\WMI\Autologger\DiagTrack-Listener" -Name "Start" -ErrorAction Stop
        return $val -eq 0
    } catch { return $false }
}

Export-ModuleMember -Function *
