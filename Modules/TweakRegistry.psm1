function Get-AllTweaks {
    $tweaks = @()

    # ── TELEMETRY & DATA COLLECTION ──

    $tweaks += @{
        Id = "tel_telemetry"
        Name = "Disable Telemetry"
        Description = "Stops Windows from sending diagnostic and usage data to Microsoft"
        Category = "Telemetry"
        Type = "Registry"
        Recommended = $true
        ApplyFunction = "Disable-Telemetry"
        RevertFunction = "Enable-Telemetry"
        DetectFunction = "Get-TelemetryStatus"
        RegistryKeys = @(
            @{ Path = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection"; Name = "AllowTelemetry" },
            @{ Path = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\DataCollection"; Name = "AllowTelemetry" }
        )
    }

    $tweaks += @{
        Id = "tel_diagnostic"
        Name = "Limit Diagnostic Data Collection"
        Description = "Restricts diagnostic log collection and settings downloads"
        Category = "Telemetry"
        Type = "Registry"
        Recommended = $true
        ApplyFunction = "Disable-DiagnosticData"
        RevertFunction = "Enable-DiagnosticData"
        DetectFunction = "Get-DiagnosticDataStatus"
        RegistryKeys = @(
            @{ Path = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection"; Name = "LimitDiagnosticLogCollection" },
            @{ Path = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection"; Name = "DisableOneSettingsDownloads" }
        )
    }

    $tweaks += @{
        Id = "tel_feedback"
        Name = "Disable Feedback Notifications"
        Description = "Prevents Windows from asking you to provide feedback"
        Category = "Telemetry"
        Type = "Registry"
        Recommended = $true
        ApplyFunction = "Disable-FeedbackNotifications"
        RevertFunction = "Enable-FeedbackNotifications"
        DetectFunction = "Get-FeedbackNotificationsStatus"
        RegistryKeys = @(
            @{ Path = "HKCU:\SOFTWARE\Microsoft\Siuf\Rules"; Name = "NumberOfSIUFInPeriod" },
            @{ Path = "HKCU:\SOFTWARE\Microsoft\Siuf\Rules"; Name = "PeriodInNanoSeconds" }
        )
    }

    $tweaks += @{
        Id = "tel_applaunch"
        Name = "Disable App Launch Tracking"
        Description = "Stops tracking which apps you launch for Start menu personalization"
        Category = "Telemetry"
        Type = "Registry"
        Recommended = $true
        ApplyFunction = "Disable-AppLaunchTracking"
        RevertFunction = "Enable-AppLaunchTracking"
        DetectFunction = "Get-AppLaunchTrackingStatus"
        RegistryKeys = @(
            @{ Path = "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced"; Name = "Start_TrackProgs" }
        )
    }

    $tweaks += @{
        Id = "tel_activity"
        Name = "Disable Activity History"
        Description = "Stops collecting and uploading your activity history to Microsoft"
        Category = "Telemetry"
        Type = "Registry"
        Recommended = $true
        ApplyFunction = "Disable-ActivityHistory"
        RevertFunction = "Enable-ActivityHistory"
        DetectFunction = "Get-ActivityHistoryStatus"
        RegistryKeys = @(
            @{ Path = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\System"; Name = "EnableActivityFeed" },
            @{ Path = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\System"; Name = "PublishUserActivities" },
            @{ Path = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\System"; Name = "UploadUserActivities" }
        )
    }

    $tweaks += @{
        Id = "tel_tailored"
        Name = "Disable Tailored Experiences"
        Description = "Prevents Microsoft from using diagnostic data to customize your experience"
        Category = "Telemetry"
        Type = "Registry"
        Recommended = $true
        ApplyFunction = "Disable-TailoredExperiences"
        RevertFunction = "Enable-TailoredExperiences"
        DetectFunction = "Get-TailoredExperiencesStatus"
        RegistryKeys = @(
            @{ Path = "HKCU:\SOFTWARE\Policies\Microsoft\Windows\CloudContent"; Name = "DisableTailoredExperiencesWithDiagnosticData" }
        )
    }

    $tweaks += @{
        Id = "tel_adid"
        Name = "Disable Advertising ID"
        Description = "Prevents apps from using your advertising ID for targeted ads"
        Category = "Telemetry"
        Type = "Registry"
        Recommended = $true
        ApplyFunction = "Disable-AdvertisingID"
        RevertFunction = "Enable-AdvertisingID"
        DetectFunction = "Get-AdvertisingIDStatus"
        RegistryKeys = @(
            @{ Path = "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\AdvertisingInfo"; Name = "Enabled" }
        )
    }

    $tweaks += @{
        Id = "tel_error"
        Name = "Disable Error Reporting"
        Description = "Stops Windows Error Reporting from sending crash data"
        Category = "Telemetry"
        Type = "Registry"
        Recommended = $true
        ApplyFunction = "Disable-ErrorReporting"
        RevertFunction = "Enable-ErrorReporting"
        DetectFunction = "Get-ErrorReportingStatus"
        RegistryKeys = @(
            @{ Path = "HKLM:\SOFTWARE\Microsoft\Windows\Windows Error Reporting"; Name = "Disabled" }
        )
    }

    $tweaks += @{
        Id = "tel_ceip"
        Name = "Disable Customer Experience Program"
        Description = "Opts out of the Customer Experience Improvement Program"
        Category = "Telemetry"
        Type = "Registry"
        Recommended = $true
        ApplyFunction = "Disable-CustomerExperience"
        RevertFunction = "Enable-CustomerExperience"
        DetectFunction = "Get-CustomerExperienceStatus"
        RegistryKeys = @(
            @{ Path = "HKLM:\SOFTWARE\Policies\Microsoft\SQMClient\Windows"; Name = "CEIPEnable" }
        )
    }

    $tweaks += @{
        Id = "tel_diagtrack_log"
        Name = "Disable DiagTrack Autologger"
        Description = "Disables the DiagTrack diagnostic tracing autologger"
        Category = "Telemetry"
        Type = "Registry"
        Recommended = $true
        ApplyFunction = "Disable-DiagTrackLog"
        RevertFunction = "Enable-DiagTrackLog"
        DetectFunction = "Get-DiagTrackLogStatus"
        RegistryKeys = @(
            @{ Path = "HKLM:\SYSTEM\CurrentControlSet\Control\WMI\Autologger\DiagTrack-Listener"; Name = "Start" }
        )
    }

    # ── PRIVACY ──

    $tweaks += @{
        Id = "priv_camera"
        Name = "Disable Camera Access"
        Description = "Blocks system-wide app access to the camera"
        Category = "Privacy"
        Type = "Registry"
        Recommended = $false
        ApplyFunction = "Disable-CameraAccess"
        RevertFunction = "Enable-CameraAccess"
        DetectFunction = "Get-CameraAccessStatus"
        RegistryKeys = @(
            @{ Path = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\webcam"; Name = "Value" }
        )
    }

    $tweaks += @{
        Id = "priv_microphone"
        Name = "Disable Microphone Access"
        Description = "Blocks system-wide app access to the microphone"
        Category = "Privacy"
        Type = "Registry"
        Recommended = $false
        ApplyFunction = "Disable-MicrophoneAccess"
        RevertFunction = "Enable-MicrophoneAccess"
        DetectFunction = "Get-MicrophoneAccessStatus"
        RegistryKeys = @(
            @{ Path = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\microphone"; Name = "Value" }
        )
    }

    $tweaks += @{
        Id = "priv_location"
        Name = "Disable Location Access"
        Description = "Blocks system-wide app access to location services"
        Category = "Privacy"
        Type = "Registry"
        Recommended = $true
        ApplyFunction = "Disable-LocationAccess"
        RevertFunction = "Enable-LocationAccess"
        DetectFunction = "Get-LocationAccessStatus"
        RegistryKeys = @(
            @{ Path = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\location"; Name = "Value" }
        )
    }

    $tweaks += @{
        Id = "priv_contacts"
        Name = "Disable Contacts Access"
        Description = "Blocks app access to your contacts"
        Category = "Privacy"
        Type = "Registry"
        Recommended = $true
        ApplyFunction = "Disable-ContactsAccess"
        RevertFunction = "Enable-ContactsAccess"
        DetectFunction = "Get-ContactsAccessStatus"
        RegistryKeys = @(
            @{ Path = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\contacts"; Name = "Value" }
        )
    }

    $tweaks += @{
        Id = "priv_calendar"
        Name = "Disable Calendar Access"
        Description = "Blocks app access to your calendar"
        Category = "Privacy"
        Type = "Registry"
        Recommended = $true
        ApplyFunction = "Disable-CalendarAccess"
        RevertFunction = "Enable-CalendarAccess"
        DetectFunction = "Get-CalendarAccessStatus"
        RegistryKeys = @(
            @{ Path = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\appointments"; Name = "Value" }
        )
    }

    $tweaks += @{
        Id = "priv_callhistory"
        Name = "Disable Call History Access"
        Description = "Blocks app access to your call history"
        Category = "Privacy"
        Type = "Registry"
        Recommended = $true
        ApplyFunction = "Disable-CallHistoryAccess"
        RevertFunction = "Enable-CallHistoryAccess"
        DetectFunction = "Get-CallHistoryAccessStatus"
        RegistryKeys = @(
            @{ Path = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\phoneCallHistory"; Name = "Value" }
        )
    }

    $tweaks += @{
        Id = "priv_email"
        Name = "Disable Email Access"
        Description = "Blocks app access to your email"
        Category = "Privacy"
        Type = "Registry"
        Recommended = $true
        ApplyFunction = "Disable-EmailAccess"
        RevertFunction = "Enable-EmailAccess"
        DetectFunction = "Get-EmailAccessStatus"
        RegistryKeys = @(
            @{ Path = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\email"; Name = "Value" }
        )
    }

    $tweaks += @{
        Id = "priv_notifications"
        Name = "Disable Notifications Access"
        Description = "Blocks app access to your notifications"
        Category = "Privacy"
        Type = "Registry"
        Recommended = $false
        ApplyFunction = "Disable-NotificationsAccess"
        RevertFunction = "Enable-NotificationsAccess"
        DetectFunction = "Get-NotificationsAccessStatus"
        RegistryKeys = @(
            @{ Path = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\userNotificationListener"; Name = "Value" }
        )
    }

    $tweaks += @{
        Id = "priv_account"
        Name = "Disable Account Info Access"
        Description = "Blocks app access to your account name and picture"
        Category = "Privacy"
        Type = "Registry"
        Recommended = $true
        ApplyFunction = "Disable-AccountInfoAccess"
        RevertFunction = "Enable-AccountInfoAccess"
        DetectFunction = "Get-AccountInfoAccessStatus"
        RegistryKeys = @(
            @{ Path = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\userAccountInformation"; Name = "Value" }
        )
    }

    $tweaks += @{
        Id = "priv_background"
        Name = "Disable Background Apps"
        Description = "Prevents apps from running in the background, saving CPU and RAM"
        Category = "Privacy"
        Type = "Registry"
        Recommended = $true
        ApplyFunction = "Disable-BackgroundApps"
        RevertFunction = "Enable-BackgroundApps"
        DetectFunction = "Get-BackgroundAppsStatus"
        RegistryKeys = @(
            @{ Path = "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\BackgroundAccessApplications"; Name = "GlobalUserDisabled" },
            @{ Path = "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Search"; Name = "BackgroundAppGlobalToggle" }
        )
    }

    # ── COPILOT & AI ──

    $tweaks += @{
        Id = "ai_copilot"
        Name = "Disable Windows Copilot"
        Description = "Completely disables the Windows Copilot AI assistant"
        Category = "Copilot & AI"
        Type = "Registry"
        Recommended = $true
        ApplyFunction = "Disable-WindowsCopilot"
        RevertFunction = "Enable-WindowsCopilot"
        DetectFunction = "Get-WindowsCopilotStatus"
        RegistryKeys = @(
            @{ Path = "HKCU:\SOFTWARE\Policies\Microsoft\Windows\WindowsCopilot"; Name = "TurnOffWindowsCopilot" },
            @{ Path = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsCopilot"; Name = "TurnOffWindowsCopilot" }
        )
    }

    $tweaks += @{
        Id = "ai_recall"
        Name = "Disable Windows Recall"
        Description = "Disables the AI-powered Recall/Snapshots feature"
        Category = "Copilot & AI"
        Type = "Registry"
        Recommended = $true
        ApplyFunction = "Disable-WindowsRecall"
        RevertFunction = "Enable-WindowsRecall"
        DetectFunction = "Get-WindowsRecallStatus"
        RegistryKeys = @(
            @{ Path = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsAI"; Name = "DisableAIDataAnalysis" },
            @{ Path = "HKCU:\SOFTWARE\Policies\Microsoft\Windows\WindowsAI"; Name = "DisableAIDataAnalysis" }
        )
    }

    $tweaks += @{
        Id = "ai_bing"
        Name = "Disable Bing Search in Start"
        Description = "Removes Bing web search from Start Menu search results"
        Category = "Copilot & AI"
        Type = "Registry"
        Recommended = $true
        ApplyFunction = "Disable-BingSearchInStart"
        RevertFunction = "Enable-BingSearchInStart"
        DetectFunction = "Get-BingSearchInStartStatus"
        RegistryKeys = @(
            @{ Path = "HKCU:\SOFTWARE\Policies\Microsoft\Windows\Explorer"; Name = "DisableSearchBoxSuggestions" },
            @{ Path = "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Search"; Name = "BingSearchEnabled" }
        )
    }

    $tweaks += @{
        Id = "ai_suggestions"
        Name = "Disable AI Start Suggestions"
        Description = "Removes AI-powered content suggestions and cloud-optimized content"
        Category = "Copilot & AI"
        Type = "Registry"
        Recommended = $true
        ApplyFunction = "Disable-AIStartSuggestions"
        RevertFunction = "Enable-AIStartSuggestions"
        DetectFunction = "Get-AIStartSuggestionsStatus"
        RegistryKeys = @(
            @{ Path = "HKCU:\SOFTWARE\Policies\Microsoft\Windows\CloudContent"; Name = "DisableWindowsSpotlightFeatures" },
            @{ Path = "HKCU:\SOFTWARE\Policies\Microsoft\Windows\CloudContent"; Name = "DisableCloudOptimizedContent" }
        )
    }

    # ── BLOATWARE ──

    $bloatApps = Get-BloatwareList
    foreach ($app in $bloatApps.GetEnumerator()) {
        $tweaks += @{
            Id = "bloat_$($app.Value -replace '[^a-zA-Z0-9]', '_')"
            Name = "Remove $($app.Key)"
            Description = "Uninstalls the $($app.Key) pre-installed app"
            Category = "Bloatware"
            Type = "AppxPackage"
            Recommended = $true
            PackageName = $app.Value
            ApplyFunction = $null
            RevertFunction = $null
            DetectFunction = $null
        }
    }

    # ── SERVICES ──

    $serviceDefs = Get-ServiceDefinitions
    foreach ($svc in $serviceDefs.GetEnumerator()) {
        $tweaks += @{
            Id = "svc_$($svc.Key)"
            Name = "Disable $($svc.Value.DisplayName)"
            Description = $svc.Value.Description
            Category = "Services"
            Type = "Service"
            Recommended = $svc.Value.Recommended
            ServiceName = $svc.Key
            ApplyFunction = $null
            RevertFunction = $null
            DetectFunction = $null
        }
    }

    # ── UI & TASKBAR ──

    $tweaks += @{
        Id = "ui_widgets"
        Name = "Disable Widgets"
        Description = "Removes the Widgets panel and button from the taskbar"
        Category = "UI & Taskbar"
        Type = "Registry"
        Recommended = $true
        ApplyFunction = "Disable-Widgets"
        RevertFunction = "Enable-Widgets"
        DetectFunction = "Get-WidgetsStatus"
        RegistryKeys = @(
            @{ Path = "HKLM:\SOFTWARE\Policies\Microsoft\Dsh"; Name = "AllowNewsAndInterests" },
            @{ Path = "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced"; Name = "TaskbarDa" }
        )
    }

    $tweaks += @{
        Id = "ui_searchhigh"
        Name = "Disable Search Highlights"
        Description = "Removes trending search suggestions and highlights"
        Category = "UI & Taskbar"
        Type = "Registry"
        Recommended = $true
        ApplyFunction = "Disable-SearchHighlights"
        RevertFunction = "Enable-SearchHighlights"
        DetectFunction = "Get-SearchHighlightsStatus"
        RegistryKeys = @(
            @{ Path = "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\SearchSettings"; Name = "IsDynamicSearchBoxEnabled" }
        )
    }

    $tweaks += @{
        Id = "ui_chat"
        Name = "Disable Chat Icon"
        Description = "Removes the Teams Chat icon from the taskbar"
        Category = "UI & Taskbar"
        Type = "Registry"
        Recommended = $true
        ApplyFunction = "Disable-ChatIcon"
        RevertFunction = "Enable-ChatIcon"
        DetectFunction = "Get-ChatIconStatus"
        RegistryKeys = @(
            @{ Path = "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced"; Name = "TaskbarMn" }
        )
    }

    $tweaks += @{
        Id = "ui_context"
        Name = "Restore Classic Context Menu"
        Description = "Brings back the full right-click context menu from Windows 10"
        Category = "UI & Taskbar"
        Type = "Registry"
        Recommended = $true
        ApplyFunction = "Disable-ModernContextMenu"
        RevertFunction = "Enable-ModernContextMenu"
        DetectFunction = "Get-ModernContextMenuStatus"
        RegistryKeys = @(
            @{ Path = "HKCU:\SOFTWARE\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}\InprocServer32"; Name = "(Default)" }
        )
    }

    $tweaks += @{
        Id = "ui_snapassist"
        Name = "Disable Snap Assist Suggestions"
        Description = "Disables Snap layout suggestions when snapping windows"
        Category = "UI & Taskbar"
        Type = "Registry"
        Recommended = $false
        ApplyFunction = "Disable-SnapAssistSuggestions"
        RevertFunction = "Enable-SnapAssistSuggestions"
        DetectFunction = "Get-SnapAssistSuggestionsStatus"
        RegistryKeys = @(
            @{ Path = "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced"; Name = "SnapAssist" }
        )
    }

    $tweaks += @{
        Id = "ui_tips"
        Name = "Disable Tips & Suggestions"
        Description = "Stops Windows from showing tips, tricks, and suggestion notifications"
        Category = "UI & Taskbar"
        Type = "Registry"
        Recommended = $true
        ApplyFunction = "Disable-TipsNotifications"
        RevertFunction = "Enable-TipsNotifications"
        DetectFunction = "Get-TipsNotificationsStatus"
        RegistryKeys = @(
            @{ Path = "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\ContentDeliveryManager"; Name = "SubscribedContent-338389Enabled" },
            @{ Path = "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\ContentDeliveryManager"; Name = "SubscribedContent-310093Enabled" },
            @{ Path = "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\ContentDeliveryManager"; Name = "SubscribedContent-338393Enabled" }
        )
    }

    $tweaks += @{
        Id = "ui_recommended"
        Name = "Hide Start Menu Recommended"
        Description = "Hides the Recommended section from the Start Menu"
        Category = "UI & Taskbar"
        Type = "Registry"
        Recommended = $true
        ApplyFunction = "Disable-StartMenuRecommended"
        RevertFunction = "Enable-StartMenuRecommended"
        DetectFunction = "Get-StartMenuRecommendedStatus"
        RegistryKeys = @(
            @{ Path = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\Explorer"; Name = "HideRecommendedSection" },
            @{ Path = "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced"; Name = "Start_IrisRecommendations" }
        )
    }

    $tweaks += @{
        Id = "ui_taskview"
        Name = "Hide Task View Button"
        Description = "Removes the Task View button from the taskbar"
        Category = "UI & Taskbar"
        Type = "Registry"
        Recommended = $true
        ApplyFunction = "Disable-TaskViewButton"
        RevertFunction = "Enable-TaskViewButton"
        DetectFunction = "Get-TaskViewButtonStatus"
        RegistryKeys = @(
            @{ Path = "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced"; Name = "ShowTaskViewButton" }
        )
    }

    # ── PERFORMANCE ──

    $tweaks += @{
        Id = "perf_visual"
        Name = "Optimize Visual Effects"
        Description = "Adjusts visual effects for best performance (reduces animations)"
        Category = "Performance"
        Type = "Registry"
        Recommended = $false
        ApplyFunction = "Disable-VisualEffects"
        RevertFunction = "Enable-VisualEffects"
        DetectFunction = "Get-VisualEffectsStatus"
        RegistryKeys = @(
            @{ Path = "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects"; Name = "VisualFXSetting" },
            @{ Path = "HKCU:\Control Panel\Desktop"; Name = "UserPreferencesMask" }
        )
    }

    $tweaks += @{
        Id = "perf_power"
        Name = "High Performance Power Plan"
        Description = "Switches to the High Performance power plan for maximum speed"
        Category = "Performance"
        Type = "Custom"
        Recommended = $false
        ApplyFunction = "Enable-HighPerformancePower"
        RevertFunction = "Enable-BalancedPower"
        DetectFunction = "Get-HighPerformancePowerStatus"
        SnapshotFunction = "Get-ActivePowerSchemeState"
        RestoreStateFunction = "Restore-PowerSchemeState"
        RegistryKeys = @()
    }

    $tweaks += @{
        Id = "perf_gamebar"
        Name = "Disable Game Bar"
        Description = "Disables the Xbox Game Bar overlay and Game DVR recording"
        Category = "Performance"
        Type = "Registry"
        Recommended = $true
        ApplyFunction = "Disable-GameBar"
        RevertFunction = "Enable-GameBar"
        DetectFunction = "Get-GameBarStatus"
        RegistryKeys = @(
            @{ Path = "HKCU:\SOFTWARE\Microsoft\GameBar"; Name = "AutoGameModeEnabled" },
            @{ Path = "HKCU:\SOFTWARE\Microsoft\GameBar"; Name = "UseNexusForGameBarEnabled" },
            @{ Path = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\GameDVR"; Name = "AllowGameDVR" }
        )
    }

    $tweaks += @{
        Id = "perf_gamemode"
        Name = "Disable Game Mode"
        Description = "Disables Windows Game Mode which can cause stuttering in some games"
        Category = "Performance"
        Type = "Registry"
        Recommended = $false
        ApplyFunction = "Disable-GameMode"
        RevertFunction = "Enable-GameMode"
        DetectFunction = "Get-GameModeStatus"
        RegistryKeys = @(
            @{ Path = "HKCU:\SOFTWARE\Microsoft\GameBar"; Name = "AllowAutoGameMode" }
        )
    }

    $tweaks += @{
        Id = "perf_startup"
        Name = "Disable Startup Delay"
        Description = "Removes the artificial delay Windows adds before launching startup apps"
        Category = "Performance"
        Type = "Registry"
        Recommended = $true
        ApplyFunction = "Disable-StartupDelay"
        RevertFunction = "Enable-StartupDelay"
        DetectFunction = "Get-StartupDelayStatus"
        RegistryKeys = @(
            @{ Path = "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Serialize"; Name = "StartupDelayInMSec" }
        )
    }

    $tweaks += @{
        Id = "perf_hibernate"
        Name = "Disable Hibernation"
        Description = "Disables hibernation to free up disk space (hiberfil.sys)"
        Category = "Performance"
        Type = "Custom"
        Recommended = $false
        ApplyFunction = "Disable-Hibernation"
        RevertFunction = "Enable-Hibernation"
        DetectFunction = "Get-HibernationStatus"
        SnapshotFunction = "Get-HibernationState"
        RestoreStateFunction = "Restore-HibernationState"
        RegistryKeys = @()
    }

    $tweaks += @{
        Id = "perf_temp"
        Name = "Clean Temporary Files"
        Description = "Removes temporary files from Temp, Windows Temp, and Prefetch folders (not reversible)"
        Category = "Performance"
        Type = "Action"
        Recommended = $false
        ApplyFunction = "Invoke-TempCleanup"
        RevertFunction = $null
        DetectFunction = $null
        RegistryKeys = @()
        OneShot = $true
        Reversible = $false
    }

    $tweaks += @{
        Id = "perf_mouseaccel"
        Name = "Disable Mouse Acceleration"
        Description = "Sets raw mouse input for consistent pointer movement"
        Category = "Performance"
        Type = "Registry"
        Recommended = $false
        ApplyFunction = "Disable-MouseAcceleration"
        RevertFunction = "Enable-MouseAcceleration"
        DetectFunction = "Get-MouseAccelerationStatus"
        RegistryKeys = @(
            @{ Path = "HKCU:\Control Panel\Mouse"; Name = "MouseSpeed" },
            @{ Path = "HKCU:\Control Panel\Mouse"; Name = "MouseThreshold1" },
            @{ Path = "HKCU:\Control Panel\Mouse"; Name = "MouseThreshold2" }
        )
    }

    return $tweaks
}

function Get-TweakCategories {
    return @(
        "Telemetry",
        "Privacy",
        "Copilot & AI",
        "Bloatware",
        "Services",
        "UI & Taskbar",
        "Performance"
    )
}

Export-ModuleMember -Function *
