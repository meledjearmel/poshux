# =========================
# ⚙️ CONFIG COMMANDS (codes → fichiers)
# =========================

function Get-PoshuxConfigRoot18 {
    return Split-Path -Parent $PSScriptRoot
}

function Get-PoshuxConfigPath18 {
    return Join-Path (Get-PoshuxConfigRoot18) "config\console.json"
}

function Get-ScriptCodesPath18 {
    return Join-Path (Get-PoshuxConfigRoot18) "config\script-codes.json"
}

function Get-ScriptCodesMap18 {
    $codesPath = Get-ScriptCodesPath18
    $map = @{}

    if (Test-Path $codesPath) {
        try {
            $raw = Get-Content -Path $codesPath -Raw | ConvertFrom-Json
            foreach ($p in $raw.PSObject.Properties) {
                $map[$p.Name.ToLowerInvariant()] = [string]$p.Value
            }
        } catch {
            # fallback
        }
    }

    if ($map.Count -eq 0) {
        $map = @{
            "init"          = "00-init.ps1"
            "navigation"    = "01-navigation.ps1"
            "git"           = "02-git.ps1"
            "laravel"       = "03-laravel.ps1"
            "composer"      = "04-composer.ps1"
            "npm"           = "05-npm-node.ps1"
            "react-native"  = "06-react-native.ps1"
            "network"       = "07-network.ps1"
            "utils"         = "08-utils.ps1"
            "helper"        = "09-helper-suggestions.ps1"
            "core"          = "10-core-system.ps1"
            "fuzzy"         = "11-fuzzy-search.ps1"
            "theme"         = "12-theme-switcher.ps1"
            "stacks"        = "13-context-stacks.ps1"
            "builder"       = "14-cli-builder.ps1"
            "sync"          = "15-multi-machine-sync.ps1"
            "dashboard"     = "16-dashboard-monitoring.ps1"
            "linux"         = "17-linux-shell.ps1"
            "config"        = "18-config.ps1"
        }
    }

    # Alias historique (anciennes configs avec le code "pentest")
    if ($map.ContainsKey("network")) {
        $map["pentest"] = $map["network"]
    }

    return $map
}

function Get-ScriptFileToCodeMap18 {
    $forward = Get-ScriptCodesMap18
    $reverse = @{}
    foreach ($key in $forward.Keys) {
        $file = $forward[$key]
        if (-not $reverse.ContainsKey($file)) {
            $reverse[$file] = $key
        }
    }
    # Code canonique après renommage 07-pentest → 07-network
    if ($reverse.ContainsKey("07-network.ps1")) {
        $reverse["07-network.ps1"] = "network"
    }
    return $reverse
}

function Resolve-ToScriptCode18 {
    param(
        [string]$InputName,
        [hashtable]$CodeToFile,
        [hashtable]$FileToCode
    )

    if ([string]::IsNullOrWhiteSpace($InputName)) {
        return $null
    }

    $trim = $InputName.Trim()

    if ($trim.EndsWith(".ps1", [System.StringComparison]::OrdinalIgnoreCase)) {
        if ($FileToCode.ContainsKey($trim)) {
            return $FileToCode[$trim]
        }
        return $null
    }

    $key = $trim.ToLowerInvariant()
    if ($CodeToFile.ContainsKey($key)) {
        return $key
    }

    return $null
}

function Resolve-ToScriptFileName18 {
    param(
        [string]$Code,
        [hashtable]$CodeToFile
    )

    if ([string]::IsNullOrWhiteSpace($Code)) {
        return $null
    }
    $key = $Code.Trim().ToLowerInvariant()
    if ($CodeToFile.ContainsKey($key)) {
        return $CodeToFile[$key]
    }
    return $null
}

function Get-PoshuxConfig18 {
    $configPath = Get-PoshuxConfigPath18
    $configDir = Split-Path -Parent $configPath

    if (-not (Test-Path $configDir)) {
        New-Item -ItemType Directory -Path $configDir -Force | Out-Null
    }

    if (-not (Test-Path $configPath)) {
        "{}" | Set-Content -Path $configPath -Encoding UTF8
    }

    try {
        return (Get-Content -Path $configPath -Raw | ConvertFrom-Json)
    } catch {
        return [pscustomobject]@{}
    }
}

function Save-PoshuxConfig18 {
    param([Parameter(Mandatory = $true)]$Config)
    $configPath = Get-PoshuxConfigPath18
    $Config | ConvertTo-Json -Depth 20 | Set-Content -Path $configPath -Encoding UTF8
}

function Get-ConfigEnabledCodes {
    $config = Get-PoshuxConfig18
    if ($config.PSObject.Properties.Name -contains "EnabledScripts" -and $config.EnabledScripts) {
        $codeMap = Get-ScriptCodesMap18
        $fileToCode = Get-ScriptFileToCodeMap18
        $result = [System.Collections.Generic.List[string]]::new()

        foreach ($item in @($config.EnabledScripts)) {
            $code = Resolve-ToScriptCode18 -InputName $item -CodeToFile $codeMap -FileToCode $fileToCode
            if ($code) {
                $result.Add($code) | Out-Null
            }
        }

        return @($result | Select-Object -Unique)
    }
    return @()
}

function Set-EnabledScriptsConfig {
    param([string[]]$EnabledCodes)

    $codeMap = Get-ScriptCodesMap18
    $mandatory = @("init", "config")
    $existingFiles = @(Get-ChildItem -Path $PSScriptRoot -Filter "*.ps1" | Select-Object -ExpandProperty Name)

    $normalized = @($EnabledCodes | ForEach-Object { $_.Trim().ToLowerInvariant() } | Where-Object { $_ }) | Select-Object -Unique
    $valid = @()
    foreach ($c in ($normalized + $mandatory) | Select-Object -Unique) {
        $file = Resolve-ToScriptFileName18 -Code $c -CodeToFile $codeMap
        if ($file -and ($existingFiles -contains $file)) {
            $valid += $c
        }
    }
    $valid = @($valid | Select-Object -Unique)

    $config = Get-PoshuxConfig18
    if ($config.PSObject.Properties.Name -contains "EnabledScripts") {
        $config.EnabledScripts = $valid
    } else {
        $config | Add-Member -MemberType NoteProperty -Name "EnabledScripts" -Value $valid
    }

    Save-PoshuxConfig18 -Config $config
}

function Get-ConfigScriptsList {
    $codeMap = Get-ScriptCodesMap18
    $existingFiles = @(Get-ChildItem -Path $PSScriptRoot -Filter "*.ps1" | Select-Object -ExpandProperty Name)
    $enabled = Get-ConfigEnabledCodes
    $mode = if ($enabled.Count -gt 0) { "selectif (codes dans EnabledScripts)" } else { "tout charge (mode par defaut)" }

    Write-Host ""
    Write-Host "⚙️ Modules (code → fichier) — $mode" -ForegroundColor Cyan
    Write-Host "   Fichier: $(Get-ScriptCodesPath18)" -ForegroundColor DarkGray
    Write-Host ""

    $orderedCodes = @($codeMap.Keys | Sort-Object)
    foreach ($code in $orderedCodes) {
        $file = $codeMap[$code]
        if ($existingFiles -notcontains $file) {
            continue
        }
        $isEnabled = ($enabled.Count -eq 0) -or ($enabled -contains $code)
        $mark = if ($isEnabled) { "✓" } else { " " }
        Write-Host "[$mark] $code" -NoNewline -ForegroundColor Green
        Write-Host " → $file" -ForegroundColor Gray
    }
    Write-Host ""
}

function Enable-ConfigScript {
    param([Parameter(Mandatory = $true)][string]$Name)

    $codeMap = Get-ScriptCodesMap18
    $fileToCode = Get-ScriptFileToCodeMap18
    $code = Resolve-ToScriptCode18 -InputName $Name -CodeToFile $codeMap -FileToCode $fileToCode

    if (-not $code) {
        Write-Host "❌ Code ou fichier inconnu: $Name" -ForegroundColor Red
        Write-Host "   Utilise config-scripts-list pour voir les codes." -ForegroundColor Yellow
        return
    }

    $enabled = Get-ConfigEnabledCodes
    if ($enabled.Count -eq 0) {
        $enabled = @($codeMap.Keys | Sort-Object | ForEach-Object {
            $f = $codeMap[$_]
            if ((Test-Path (Join-Path $PSScriptRoot $f))) { $_ }
        })
    }

    if ($enabled -contains $code) {
        Write-Host "ℹ️ Déjà activé: $code" -ForegroundColor Yellow
        return
    }

    Set-EnabledScriptsConfig -EnabledCodes (@($enabled + $code))
    Write-Host "✅ Module activé (code): $code" -ForegroundColor Green
    Write-Host "🔄 Recharge le profil: . `$PROFILE" -ForegroundColor Yellow
}

function Disable-ConfigScript {
    param([Parameter(Mandatory = $true)][string]$Name)

    $protected = @("init", "config")
    $codeMap = Get-ScriptCodesMap18
    $fileToCode = Get-ScriptFileToCodeMap18
    $code = Resolve-ToScriptCode18 -InputName $Name -CodeToFile $codeMap -FileToCode $fileToCode

    if (-not $code) {
        Write-Host "❌ Code ou fichier inconnu: $Name" -ForegroundColor Red
        return
    }

    if ($protected -contains $code) {
        Write-Host "❌ Le code '$code' est protégé et ne peut pas être désactivé." -ForegroundColor Red
        return
    }

    $enabled = Get-ConfigEnabledCodes
    if ($enabled.Count -eq 0) {
        $enabled = @($codeMap.Keys | Sort-Object | ForEach-Object {
            $f = $codeMap[$_]
            if ((Test-Path (Join-Path $PSScriptRoot $f))) { $_ }
        })
    }

    $enabled = @($enabled | Where-Object { $_ -ne $code })
    Set-EnabledScriptsConfig -EnabledCodes $enabled
    Write-Host "✅ Module désactivé (code): $code" -ForegroundColor Green
    Write-Host "🔄 Recharge le profil: . `$PROFILE" -ForegroundColor Yellow
}

function Set-ConfigScripts {
    param([Parameter(Mandatory = $true)][string[]]$Codes)
    $codeMap = Get-ScriptCodesMap18
    $fileToCode = Get-ScriptFileToCodeMap18
    $resolved = @()

    foreach ($item in $Codes) {
        $c = Resolve-ToScriptCode18 -InputName $item -CodeToFile $codeMap -FileToCode $fileToCode
        if ($c) {
            $resolved += $c
        } else {
            Write-Host "⚠️ Ignoré (inconnu): $item" -ForegroundColor Yellow
        }
    }

    Set-EnabledScriptsConfig -EnabledCodes $resolved
    Write-Host "✅ Liste des codes activés mise à jour." -ForegroundColor Green
    Write-Host "🔄 Recharge le profil: . `$PROFILE" -ForegroundColor Yellow
}

function Reset-ConfigScripts {
    $config = Get-PoshuxConfig18
    if ($config.PSObject.Properties.Name -contains "EnabledScripts") {
        $config.PSObject.Properties.Remove("EnabledScripts")
        Save-PoshuxConfig18 -Config $config
    }
    Write-Host "✅ Chargement réinitialisé (tous les scripts seront chargés)." -ForegroundColor Green
    Write-Host "🔄 Recharge le profil: . `$PROFILE" -ForegroundColor Yellow
}

function Show-ConfigScripts {
    $config = Get-PoshuxConfig18
    Write-Host ""
    Write-Host "📄 config/console.json" -ForegroundColor Cyan
    $config | ConvertTo-Json -Depth 20
    Write-Host ""
}

Set-Alias -Name config-scripts-list -Value Get-ConfigScriptsList -Force
Set-Alias -Name config-scripts-enable -Value Enable-ConfigScript -Force
Set-Alias -Name config-scripts-disable -Value Disable-ConfigScript -Force
Set-Alias -Name config-scripts-set -Value Set-ConfigScripts -Force
Set-Alias -Name config-scripts-reset -Value Reset-ConfigScripts -Force
Set-Alias -Name config-scripts-show -Value Show-ConfigScripts -Force
Set-Alias -Name cfg-scripts -Value Get-ConfigScriptsList -Force
Set-Alias -Name cfg-show -Value Show-ConfigScripts -Force

Write-Host "✓ Config commands module loaded" -ForegroundColor Green
