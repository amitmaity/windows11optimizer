function Ensure-RegistryPath {
    param([string]$Path)

    if (-not (Test-Path $Path)) {
        New-Item -Path $Path -Force | Out-Null
    }
}

function Disable-CameraAccess {
    $path = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\webcam"
    Ensure-RegistryPath -Path $path
    Set-ItemProperty -Path $path -Name "Value" -Type String -Value "Deny" -Force
}

function Enable-CameraAccess {
    Ensure-RegistryPath -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\webcam"
    Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\webcam" -Name "Value" -Type String -Value "Allow" -Force
}

function Get-CameraAccessStatus {
    try {
        $val = Get-ItemPropertyValue -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\webcam" -Name "Value" -ErrorAction Stop
        return $val -eq "Deny"
    } catch { return $false }
}

function Disable-MicrophoneAccess {
    $path = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\microphone"
    Ensure-RegistryPath -Path $path
    Set-ItemProperty -Path $path -Name "Value" -Type String -Value "Deny" -Force
}

function Enable-MicrophoneAccess {
    Ensure-RegistryPath -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\microphone"
    Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\microphone" -Name "Value" -Type String -Value "Allow" -Force
}

function Get-MicrophoneAccessStatus {
    try {
        $val = Get-ItemPropertyValue -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\microphone" -Name "Value" -ErrorAction Stop
        return $val -eq "Deny"
    } catch { return $false }
}

function Disable-LocationAccess {
    $path = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\location"
    Ensure-RegistryPath -Path $path
    Set-ItemProperty -Path $path -Name "Value" -Type String -Value "Deny" -Force
}

function Enable-LocationAccess {
    Ensure-RegistryPath -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\location"
    Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\location" -Name "Value" -Type String -Value "Allow" -Force
}

function Get-LocationAccessStatus {
    try {
        $val = Get-ItemPropertyValue -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\location" -Name "Value" -ErrorAction Stop
        return $val -eq "Deny"
    } catch { return $false }
}

function Disable-ContactsAccess {
    $path = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\contacts"
    Ensure-RegistryPath -Path $path
    Set-ItemProperty -Path $path -Name "Value" -Type String -Value "Deny" -Force
}

function Enable-ContactsAccess {
    Ensure-RegistryPath -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\contacts"
    Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\contacts" -Name "Value" -Type String -Value "Allow" -Force
}

function Get-ContactsAccessStatus {
    try {
        $val = Get-ItemPropertyValue -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\contacts" -Name "Value" -ErrorAction Stop
        return $val -eq "Deny"
    } catch { return $false }
}

function Disable-CalendarAccess {
    $path = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\appointments"
    Ensure-RegistryPath -Path $path
    Set-ItemProperty -Path $path -Name "Value" -Type String -Value "Deny" -Force
}

function Enable-CalendarAccess {
    Ensure-RegistryPath -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\appointments"
    Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\appointments" -Name "Value" -Type String -Value "Allow" -Force
}

function Get-CalendarAccessStatus {
    try {
        $val = Get-ItemPropertyValue -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\appointments" -Name "Value" -ErrorAction Stop
        return $val -eq "Deny"
    } catch { return $false }
}

function Disable-CallHistoryAccess {
    $path = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\phoneCallHistory"
    Ensure-RegistryPath -Path $path
    Set-ItemProperty -Path $path -Name "Value" -Type String -Value "Deny" -Force
}

function Enable-CallHistoryAccess {
    Ensure-RegistryPath -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\phoneCallHistory"
    Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\phoneCallHistory" -Name "Value" -Type String -Value "Allow" -Force
}

function Get-CallHistoryAccessStatus {
    try {
        $val = Get-ItemPropertyValue -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\phoneCallHistory" -Name "Value" -ErrorAction Stop
        return $val -eq "Deny"
    } catch { return $false }
}

function Disable-EmailAccess {
    $path = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\email"
    Ensure-RegistryPath -Path $path
    Set-ItemProperty -Path $path -Name "Value" -Type String -Value "Deny" -Force
}

function Enable-EmailAccess {
    Ensure-RegistryPath -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\email"
    Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\email" -Name "Value" -Type String -Value "Allow" -Force
}

function Get-EmailAccessStatus {
    try {
        $val = Get-ItemPropertyValue -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\email" -Name "Value" -ErrorAction Stop
        return $val -eq "Deny"
    } catch { return $false }
}

function Disable-NotificationsAccess {
    $path = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\userNotificationListener"
    Ensure-RegistryPath -Path $path
    Set-ItemProperty -Path $path -Name "Value" -Type String -Value "Deny" -Force
}

function Enable-NotificationsAccess {
    Ensure-RegistryPath -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\userNotificationListener"
    Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\userNotificationListener" -Name "Value" -Type String -Value "Allow" -Force
}

function Get-NotificationsAccessStatus {
    try {
        $val = Get-ItemPropertyValue -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\userNotificationListener" -Name "Value" -ErrorAction Stop
        return $val -eq "Deny"
    } catch { return $false }
}

function Disable-AccountInfoAccess {
    $path = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\userAccountInformation"
    Ensure-RegistryPath -Path $path
    Set-ItemProperty -Path $path -Name "Value" -Type String -Value "Deny" -Force
}

function Enable-AccountInfoAccess {
    Ensure-RegistryPath -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\userAccountInformation"
    Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\userAccountInformation" -Name "Value" -Type String -Value "Allow" -Force
}

function Get-AccountInfoAccessStatus {
    try {
        $val = Get-ItemPropertyValue -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\userAccountInformation" -Name "Value" -ErrorAction Stop
        return $val -eq "Deny"
    } catch { return $false }
}

function Disable-BackgroundApps {
    $path = "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\BackgroundAccessApplications"
    Ensure-RegistryPath -Path $path
    Ensure-RegistryPath -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Search"
    Set-ItemProperty -Path $path -Name "GlobalUserDisabled" -Type DWord -Value 1 -Force
    Set-ItemProperty -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Search" -Name "BackgroundAppGlobalToggle" -Type DWord -Value 0 -Force
}

function Enable-BackgroundApps {
    Ensure-RegistryPath -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\BackgroundAccessApplications"
    Ensure-RegistryPath -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Search"
    Set-ItemProperty -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\BackgroundAccessApplications" -Name "GlobalUserDisabled" -Type DWord -Value 0 -Force
    Set-ItemProperty -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Search" -Name "BackgroundAppGlobalToggle" -Type DWord -Value 1 -Force
}

function Get-BackgroundAppsStatus {
    try {
        $val = Get-ItemPropertyValue -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\BackgroundAccessApplications" -Name "GlobalUserDisabled" -ErrorAction Stop
        return $val -eq 1
    } catch { return $false }
}

Export-ModuleMember -Function *
