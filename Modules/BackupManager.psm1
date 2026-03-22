$Script:BackupDir = Join-Path $PSScriptRoot "..\backups"

function Get-RegistryHiveInfo {
    param(
        [string]$Path
    )

    if ($Path -notmatch '^(HKLM|HKCU|HKCR|HKU|HKCC):\\(.+)$') {
        throw "Unsupported registry path: $Path"
    }

    $hiveName = $matches[1]
    $subKeyPath = $matches[2]

    $hive = switch ($hiveName) {
        "HKLM" { [Microsoft.Win32.Registry]::LocalMachine }
        "HKCU" { [Microsoft.Win32.Registry]::CurrentUser }
        "HKCR" { [Microsoft.Win32.Registry]::ClassesRoot }
        "HKU"  { [Microsoft.Win32.Registry]::Users }
        "HKCC" { [Microsoft.Win32.Registry]::CurrentConfig }
    }

    return @{
        Hive = $hive
        SubKeyPath = $subKeyPath
    }
}

function Get-RegistryValueSnapshot {
    param(
        [string]$Path,
        [string]$Name
    )

    $regName = if ($Name -eq "(Default)") { "" } else { $Name }
    $info = Get-RegistryHiveInfo -Path $Path
    $regKey = $info.Hive.OpenSubKey($info.SubKeyPath, $false)

    if ($null -eq $regKey) {
        return @{
            path = $Path
            name = $Name
            value = $null
            type = "String"
            existed = $false
        }
    }

    try {
        $existed = $regKey.GetValueNames() -contains $regName
        if (-not $existed) {
            return @{
                path = $Path
                name = $Name
                value = $null
                type = "String"
                existed = $false
            }
        }

        $value = $regKey.GetValue($regName, $null)
        $kind = $regKey.GetValueKind($regName).ToString()

        return @{
            path = $Path
            name = $Name
            value = $value
            type = $kind
            existed = $true
        }
    } finally {
        $regKey.Close()
    }
}

function Set-RegistryValueSnapshot {
    param(
        $Snapshot
    )

    $regName = if ($Snapshot.name -eq "(Default)") { "" } else { $Snapshot.name }
    $info = Get-RegistryHiveInfo -Path $Snapshot.path
    $regKey = $info.Hive.CreateSubKey($info.SubKeyPath)

    try {
        $kind = [Microsoft.Win32.RegistryValueKind]::$($Snapshot.type)
        $value = $Snapshot.value

        if ($Snapshot.type -eq "Binary" -and $null -ne $value) {
            $value = [byte[]]$value
        }

        $regKey.SetValue($regName, $value, $kind)
    } finally {
        $regKey.Close()
    }
}

function Remove-RegistryValueSnapshot {
    param(
        [string]$Path,
        [string]$Name
    )

    $regName = if ($Name -eq "(Default)") { "" } else { $Name }
    $info = Get-RegistryHiveInfo -Path $Path
    $regKey = $info.Hive.OpenSubKey($info.SubKeyPath, $true)

    if ($null -eq $regKey) {
        return
    }

    try {
        if ($regKey.GetValueNames() -contains $regName) {
            $regKey.DeleteValue($regName, $false)
        }
    } finally {
        $regKey.Close()
    }
}

function Initialize-BackupDirectory {
    if (-not (Test-Path $Script:BackupDir)) {
        New-Item -Path $Script:BackupDir -ItemType Directory -Force | Out-Null
    }
}

function New-SettingsBackup {
    param(
        [array]$TweakList
    )

    Initialize-BackupDirectory

    $backup = @{
        timestamp = (Get-Date).ToString("yyyy-MM-ddTHH:mm:ss")
        computerName = $env:COMPUTERNAME
        windowsVersion = (Get-CimInstance Win32_OperatingSystem).Version
        registry = @()
        services = @()
        appxPackages = @()
        customTweaks = @()
        nonReversibleTweaks = @()
    }

    foreach ($tweak in $TweakList) {
        switch ($tweak.Type) {
            "Registry" {
                foreach ($reg in $tweak.RegistryKeys) {
                    try {
                        $backup.registry += Get-RegistryValueSnapshot -Path $reg.Path -Name $reg.Name
                    } catch {
                        $backup.registry += @{
                            path = $reg.Path
                            name = $reg.Name
                            value = $null
                            type = "String"
                            existed = $false
                        }
                    }
                }
            }
            "Service" {
                try {
                    $svc = Get-Service -Name $tweak.ServiceName -ErrorAction Stop
                    $backup.services += @{
                        name = $tweak.ServiceName
                        startupType = $svc.StartType.ToString()
                        status = $svc.Status.ToString()
                    }
                } catch {
                    $backup.services += @{
                        name = $tweak.ServiceName
                        startupType = "Automatic"
                        status = "Unknown"
                    }
                }
            }
            "AppxPackage" {
                $pkg = Get-AppxPackage -Name $tweak.PackageName -AllUsers -ErrorAction SilentlyContinue
                if ($null -ne $pkg) {
                    $backup.appxPackages += @{
                        name = $tweak.PackageName
                        fullName = $pkg.PackageFullName
                        installed = $true
                    }
                } else {
                    $backup.appxPackages += @{
                        name = $tweak.PackageName
                        fullName = ""
                        installed = $false
                    }
                }
            }
        }

        if ($tweak.SnapshotFunction -and $tweak.RestoreStateFunction) {
            try {
                $backup.customTweaks += @{
                    id = $tweak.Id
                    name = $tweak.Name
                    restoreFunction = $tweak.RestoreStateFunction
                    state = (& $tweak.SnapshotFunction)
                }
            } catch {
                $backup.customTweaks += @{
                    id = $tweak.Id
                    name = $tweak.Name
                    restoreFunction = $tweak.RestoreStateFunction
                    state = $null
                    snapshotFailed = $true
                }
            }
        }

        if ($tweak.Reversible -eq $false) {
            $backup.nonReversibleTweaks += @{
                id = $tweak.Id
                name = $tweak.Name
            }
        }
    }

    $filename = "backup_$(Get-Date -Format 'yyyyMMdd_HHmmss').json"
    $filepath = Join-Path $Script:BackupDir $filename
    $backup | ConvertTo-Json -Depth 5 | Set-Content -Path $filepath -Encoding UTF8

    return $filepath
}

function Get-BackupList {
    Initialize-BackupDirectory
    $files = Get-ChildItem -Path $Script:BackupDir -Filter "backup_*.json" -ErrorAction SilentlyContinue |
        Sort-Object LastWriteTime -Descending

    $backups = @()
    foreach ($f in $files) {
        try {
            $content = Get-Content -Path $f.FullName -Raw | ConvertFrom-Json
            $backups += @{
                filename = $f.Name
                filepath = $f.FullName
                timestamp = $content.timestamp
                computerName = $content.computerName
                registryCount = $content.registry.Count
                servicesCount = $content.services.Count
                appxCount = $content.appxPackages.Count
            }
        } catch {}
    }
    return $backups
}

function Restore-SettingsBackup {
    param(
        [string]$BackupFilePath
    )

    if (-not (Test-Path $BackupFilePath)) {
        throw "Backup file not found: $BackupFilePath"
    }

    $backup = Get-Content -Path $BackupFilePath -Raw | ConvertFrom-Json
    $results = @{ success = 0; failed = 0; errors = @() }

    foreach ($reg in $backup.registry) {
        try {
            if ($reg.existed -eq $false) {
                Remove-RegistryValueSnapshot -Path $reg.path -Name $reg.name
            } else {
                Set-RegistryValueSnapshot -Snapshot $reg
            }
            $results.success++
        } catch {
            $results.failed++
            $results.errors += "Registry $($reg.path)\$($reg.name): $($_.Exception.Message)"
        }
    }

    foreach ($svc in $backup.services) {
        try {
            Set-Service -Name $svc.name -StartupType $svc.startupType -ErrorAction Stop
            if ($svc.status -eq "Running") {
                Start-Service -Name $svc.name -ErrorAction SilentlyContinue
            } else {
                Stop-Service -Name $svc.name -Force -ErrorAction SilentlyContinue
            }
            $results.success++
        } catch {
            $results.failed++
            $results.errors += "Service $($svc.name): $($_.Exception.Message)"
        }
    }

    foreach ($app in $backup.appxPackages) {
        try {
            if ($app.installed) {
                $existing = Get-AppxPackage -Name $app.name -AllUsers -ErrorAction SilentlyContinue
                if ($null -eq $existing) {
                    $restored = Restore-BloatwareApp -PackageName $app.name
                    if (-not $restored) {
                        throw "Unable to restore package."
                    }
                }
            }
            $results.success++
        } catch {
            $results.failed++
            $results.errors += "AppX $($app.name): $($_.Exception.Message)"
        }
    }

    foreach ($custom in $backup.customTweaks) {
        try {
            if ($custom.snapshotFailed -eq $true -or $null -eq $custom.state) {
                throw "No saved state was available for this tweak."
            }

            & $custom.restoreFunction -State $custom.state
            $results.success++
        } catch {
            $results.failed++
            $results.errors += "Custom tweak $($custom.name): $($_.Exception.Message)"
        }
    }

    return $results
}

function New-SystemRestorePoint {
    param(
        [string]$Description = "Win11 Optimizer Backup"
    )
    try {
        Enable-ComputerRestore -Drive "C:\" -ErrorAction SilentlyContinue
        Checkpoint-Computer -Description $Description -RestorePointType MODIFY_SETTINGS -ErrorAction Stop
        return $true
    } catch {
        return $false
    }
}

Export-ModuleMember -Function *
