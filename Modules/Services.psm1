$Script:ServiceDefinitions = @{
    "DiagTrack" = @{
        DisplayName = "Connected User Experiences and Telemetry"
        Description = "Telemetry data collection service"
        Recommended = $true
    }
    "dmwappushservice" = @{
        DisplayName = "Device Management WAP Push"
        Description = "Push message routing for device management"
        Recommended = $true
    }
    "XblAuthManager" = @{
        DisplayName = "Xbox Live Auth Manager"
        Description = "Xbox Live authentication service"
        Recommended = $true
    }
    "XblGameSave" = @{
        DisplayName = "Xbox Live Game Save"
        Description = "Xbox Live game save sync service"
        Recommended = $true
    }
    "XboxGipSvc" = @{
        DisplayName = "Xbox Accessory Management"
        Description = "Xbox accessory management service"
        Recommended = $true
    }
    "XboxNetApiSvc" = @{
        DisplayName = "Xbox Live Networking"
        Description = "Xbox Live networking service"
        Recommended = $true
    }
    "lfsvc" = @{
        DisplayName = "Geolocation Service"
        Description = "Monitors device location and manages geofences"
        Recommended = $true
    }
    "Fax" = @{
        DisplayName = "Fax Service"
        Description = "Send and receive faxes"
        Recommended = $true
    }
    "Spooler" = @{
        DisplayName = "Print Spooler"
        Description = "Manages print jobs (disable only if no printer)"
        Recommended = $false
    }
    "SysMain" = @{
        DisplayName = "SysMain (Superfetch)"
        Description = "Preloads apps into RAM - disable on SSD systems"
        Recommended = $false
    }
    "MapsBroker" = @{
        DisplayName = "Downloaded Maps Manager"
        Description = "Windows Maps data access service"
        Recommended = $true
    }
    "RetailDemo" = @{
        DisplayName = "Retail Demo Service"
        Description = "Controls retail demo mode activity"
        Recommended = $true
    }
}

function Get-ServiceDefinitions {
    return $Script:ServiceDefinitions
}

function Disable-WindowsService {
    param([string]$ServiceName)
    try {
        $svc = Get-Service -Name $ServiceName -ErrorAction Stop
        if ($svc.Status -eq "Running") {
            Stop-Service -Name $ServiceName -Force -ErrorAction SilentlyContinue
        }
        Set-Service -Name $ServiceName -StartupType Disabled -ErrorAction Stop
        return $true
    } catch {
        return $false
    }
}

function Enable-WindowsService {
    param([string]$ServiceName, [string]$StartupType = "Automatic")
    try {
        Set-Service -Name $ServiceName -StartupType $StartupType -ErrorAction Stop
        return $true
    } catch {
        return $false
    }
}

function Get-WindowsServiceStatus {
    param([string]$ServiceName)
    try {
        $svc = Get-Service -Name $ServiceName -ErrorAction Stop
        return $svc.StartType -eq "Disabled"
    } catch {
        return $false
    }
}

function Get-WindowsServiceStartType {
    param([string]$ServiceName)
    try {
        $svc = Get-Service -Name $ServiceName -ErrorAction Stop
        return $svc.StartType.ToString()
    } catch {
        return "Automatic"
    }
}

Export-ModuleMember -Function *
