$Script:BloatwareApps = @{
    "Clipchamp"         = "Clipchamp.Clipchamp"
    "News"              = "Microsoft.BingNews"
    "Weather"           = "Microsoft.BingWeather"
    "Xbox App"          = "Microsoft.GamingApp"
    "Xbox Bar"          = "Microsoft.XboxGamingOverlay"
    "Xbox Identity"     = "Microsoft.XboxIdentityProvider"
    "Xbox Speech"       = "Microsoft.XboxSpeechToTextOverlay"
    "Solitaire"         = "Microsoft.MicrosoftSolitaireCollection"
    "People"            = "Microsoft.People"
    "Maps"              = "Microsoft.WindowsMaps"
    "Films & TV"        = "Microsoft.ZuneVideo"
    "Get Help"          = "Microsoft.GetHelp"
    "Tips"              = "Microsoft.Getstarted"
    "Feedback Hub"      = "Microsoft.WindowsFeedbackHub"
    "Teams Personal"    = "MicrosoftTeams"
    "Phone Link"        = "Microsoft.YourPhone"
    "Microsoft 365"     = "Microsoft.MicrosoftOfficeHub"
    "Power Automate"    = "Microsoft.PowerAutomateDesktop"
    "Groove Music"      = "Microsoft.ZuneMusic"
    "Sticky Notes"      = "Microsoft.MicrosoftStickyNotes"
    "To Do"             = "Microsoft.Todos"
}

$Script:BloatwareRestoreIds = @{
    "Microsoft.BingNews"                    = "9WZDNCRFHVFW"
    "Microsoft.BingWeather"                 = "9WZDNCRFJ3Q2"
    "Microsoft.WindowsMaps"                 = "9WZDNCRDTBVB"
    "Microsoft.ZuneVideo"                   = "9WZDNCRFJ3P2"
    "Microsoft.ZuneMusic"                   = "9WZDNCRFJ3PT"
    "Microsoft.GetHelp"                     = "9PKDZBMV1H3T"
    "Microsoft.WindowsFeedbackHub"          = "9NBLGGH4R32N"
    "Microsoft.YourPhone"                   = "9NMPJ99VJBWV"
    "Microsoft.MicrosoftOfficeHub"          = "9WZDNCRD29V9"
    "Microsoft.People"                      = "9NBLGGH10PG8"
    "Microsoft.MicrosoftSolitaireCollection" = "9WZDNCRFHWD2"
    "Microsoft.Todos"                       = "9NBLGGH5R558"
    "Microsoft.MicrosoftStickyNotes"        = "9NBLGGH4QGHW"
    "Microsoft.PowerAutomateDesktop"        = "XP8BT8DW290MPQ"
}

function Get-BloatwareList {
    return $Script:BloatwareApps
}

function Remove-BloatwareApp {
    param([string]$PackageName)
    try {
        Get-AppxPackage -Name $PackageName -AllUsers -ErrorAction SilentlyContinue | Remove-AppxPackage -AllUsers -ErrorAction SilentlyContinue
        Get-AppxProvisionedPackage -Online -ErrorAction SilentlyContinue |
            Where-Object { $_.PackageName -like "*$PackageName*" } |
            Remove-AppxProvisionedPackage -Online -ErrorAction SilentlyContinue
        return $true
    } catch {
        return $false
    }
}

function Get-BloatwareAppStatus {
    param([string]$PackageName)
    $pkg = Get-AppxPackage -Name $PackageName -AllUsers -ErrorAction SilentlyContinue
    return ($null -eq $pkg)
}

function Restore-BloatwareApp {
    param([string]$PackageName)
    try {
        $existing = Get-AppxPackage -AllUsers -Name $PackageName -ErrorAction SilentlyContinue
        if ($null -ne $existing) {
            return $true
        }

        $provisioned = Get-AppxProvisionedPackage -Online -ErrorAction SilentlyContinue |
            Where-Object {
                $_.DisplayName -eq $PackageName -or
                $_.PackageName -like "*$PackageName*"
            } |
            Select-Object -First 1

        if ($null -ne $provisioned) {
            try {
                Add-AppxProvisionedPackage -Online -PackagePath $provisioned.PackagePath -SkipLicense -ErrorAction Stop | Out-Null
                return $true
            } catch {
                # Fall through to the Store-based restore path below.
            }
        }

        $storeId = $Script:BloatwareRestoreIds[$PackageName]
        if ($storeId) {
            $result = Start-Process -FilePath "winget" -ArgumentList "install --id $storeId --source msstore --accept-package-agreements --accept-source-agreements" -NoNewWindow -Wait -PassThru -ErrorAction Stop
            return $result.ExitCode -eq 0
        }

        return $false
    } catch {
        return $false
    }
}

Export-ModuleMember -Function *
