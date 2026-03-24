function Initialize-RegistryPath {
    param([string]$Path)

    if (-not (Test-Path $Path)) {
        New-Item -Path $Path -Force | Out-Null
    }
}

function Disable-WindowsCopilot {
    $pathUser = "HKCU:\SOFTWARE\Policies\Microsoft\Windows\WindowsCopilot"
    Initialize-RegistryPath -Path $pathUser
    Set-ItemProperty -Path $pathUser -Name "TurnOffWindowsCopilot" -Type DWord -Value 1 -Force

    $pathMachine = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsCopilot"
    Initialize-RegistryPath -Path $pathMachine
    Set-ItemProperty -Path $pathMachine -Name "TurnOffWindowsCopilot" -Type DWord -Value 1 -Force
}

function Enable-WindowsCopilot {
    Remove-ItemProperty -Path "HKCU:\SOFTWARE\Policies\Microsoft\Windows\WindowsCopilot" -Name "TurnOffWindowsCopilot" -ErrorAction SilentlyContinue
    Remove-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsCopilot" -Name "TurnOffWindowsCopilot" -ErrorAction SilentlyContinue
}

function Get-WindowsCopilotStatus {
    try {
        $val = Get-ItemPropertyValue -Path "HKCU:\SOFTWARE\Policies\Microsoft\Windows\WindowsCopilot" -Name "TurnOffWindowsCopilot" -ErrorAction Stop
        return $val -eq 1
    } catch { return $false }
}

function Disable-WindowsRecall {
    $path = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsAI"
    Initialize-RegistryPath -Path $path
    Set-ItemProperty -Path $path -Name "DisableAIDataAnalysis" -Type DWord -Value 1 -Force

    $pathUser = "HKCU:\SOFTWARE\Policies\Microsoft\Windows\WindowsAI"
    Initialize-RegistryPath -Path $pathUser
    Set-ItemProperty -Path $pathUser -Name "DisableAIDataAnalysis" -Type DWord -Value 1 -Force
}

function Enable-WindowsRecall {
    Remove-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsAI" -Name "DisableAIDataAnalysis" -ErrorAction SilentlyContinue
    Remove-ItemProperty -Path "HKCU:\SOFTWARE\Policies\Microsoft\Windows\WindowsAI" -Name "DisableAIDataAnalysis" -ErrorAction SilentlyContinue
}

function Get-WindowsRecallStatus {
    try {
        $val = Get-ItemPropertyValue -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsAI" -Name "DisableAIDataAnalysis" -ErrorAction Stop
        return $val -eq 1
    } catch { return $false }
}

function Disable-BingSearchInStart {
    $path = "HKCU:\SOFTWARE\Policies\Microsoft\Windows\Explorer"
    Initialize-RegistryPath -Path $path
    Initialize-RegistryPath -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Search"
    Set-ItemProperty -Path $path -Name "DisableSearchBoxSuggestions" -Type DWord -Value 1 -Force

    Set-ItemProperty -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Search" -Name "BingSearchEnabled" -Type DWord -Value 0 -Force
}

function Enable-BingSearchInStart {
    Initialize-RegistryPath -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Search"
    Remove-ItemProperty -Path "HKCU:\SOFTWARE\Policies\Microsoft\Windows\Explorer" -Name "DisableSearchBoxSuggestions" -ErrorAction SilentlyContinue
    Set-ItemProperty -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Search" -Name "BingSearchEnabled" -Type DWord -Value 1 -Force
}

function Get-BingSearchInStartStatus {
    try {
        $val = Get-ItemPropertyValue -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Search" -Name "BingSearchEnabled" -ErrorAction Stop
        return $val -eq 0
    } catch { return $false }
}

function Disable-AIStartSuggestions {
    $path = "HKCU:\SOFTWARE\Policies\Microsoft\Windows\CloudContent"
    Initialize-RegistryPath -Path $path
    Set-ItemProperty -Path $path -Name "DisableWindowsSpotlightFeatures" -Type DWord -Value 1 -Force
    Set-ItemProperty -Path $path -Name "DisableCloudOptimizedContent" -Type DWord -Value 1 -Force
}

function Enable-AIStartSuggestions {
    Remove-ItemProperty -Path "HKCU:\SOFTWARE\Policies\Microsoft\Windows\CloudContent" -Name "DisableWindowsSpotlightFeatures" -ErrorAction SilentlyContinue
    Remove-ItemProperty -Path "HKCU:\SOFTWARE\Policies\Microsoft\Windows\CloudContent" -Name "DisableCloudOptimizedContent" -ErrorAction SilentlyContinue
}

function Get-AIStartSuggestionsStatus {
    try {
        $val = Get-ItemPropertyValue -Path "HKCU:\SOFTWARE\Policies\Microsoft\Windows\CloudContent" -Name "DisableCloudOptimizedContent" -ErrorAction Stop
        return $val -eq 1
    } catch { return $false }
}

Export-ModuleMember -Function *
