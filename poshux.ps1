# =========================
# 📦 EXTENSIONS DEV (CONFIG-DRIVEN + CODES)
# =========================

$ProfileExtensions = if (Test-Path "$HOME\OneDrive\Documents\PowerShell\poshux\scripts") {
    "$HOME\OneDrive\Documents\PowerShell\poshux\scripts"
} else {
    "$HOME\Documents\PowerShell\poshux\scripts"
}

function Get-PoshuxRootPath {
    return Split-Path -Parent $ProfileExtensions
}

function Get-PoshuxConfigPath {
    return Join-Path (Get-PoshuxRootPath) "config\console.json"
}

function Get-PoshuxScriptCodesPath {
    return Join-Path (Get-PoshuxRootPath) "config\script-codes.json"
}

function Get-PoshuxConfig {
    $configPath = Get-PoshuxConfigPath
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

function Get-PoshuxScriptCodesMap {
    $codesPath = Get-PoshuxScriptCodesPath
    $map = @{}

    if (Test-Path $codesPath) {
        try {
            $raw = Get-Content -Path $codesPath -Raw | ConvertFrom-Json
            foreach ($p in $raw.PSObject.Properties) {
                $map[$p.Name.ToLowerInvariant()] = [string]$p.Value
            }
        } catch {
            # fallback below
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

function Resolve-PoshuxEnabledEntryToFileName {
    param(
        [string]$Entry,
        [hashtable]$CodeToFile,
        [string[]]$ExistingFileNames
    )

    if ([string]::IsNullOrWhiteSpace($Entry)) {
        return $null
    }

    $trim = $Entry.Trim()

    # Ancien format: nom de fichier explicite
    if ($trim.EndsWith(".ps1", [System.StringComparison]::OrdinalIgnoreCase)) {
        if ($ExistingFileNames -contains $trim) {
            return $trim
        }
        return $null
    }

    $key = $trim.ToLowerInvariant()
    if ($CodeToFile.ContainsKey($key)) {
        return $CodeToFile[$key]
    }

    return $null
}

if (Test-Path $ProfileExtensions) {
    $allScripts = @(Get-ChildItem $ProfileExtensions -Filter "*.ps1" | Sort-Object Name)
    $existingNames = @($allScripts | Select-Object -ExpandProperty Name)
    $codeMap = Get-PoshuxScriptCodesMap

    $mandatoryFiles = @(
        $codeMap["init"]
        $codeMap["config"]
    ) | Where-Object { $_ }

    $config = Get-PoshuxConfig

    $enabledFiles = [System.Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
    foreach ($m in $mandatoryFiles) {
        [void]$enabledFiles.Add($m)
    }

    if ($config.PSObject.Properties.Name -contains "EnabledScripts" -and $config.EnabledScripts) {
        foreach ($item in @($config.EnabledScripts)) {
            $resolved = Resolve-PoshuxEnabledEntryToFileName -Entry $item -CodeToFile $codeMap -ExistingFileNames $existingNames
            if ($resolved) {
                [void]$enabledFiles.Add($resolved)
            }
        }

        $scriptsToLoad = $allScripts | Where-Object { $enabledFiles.Contains($_.Name) }
    } else {
        $scriptsToLoad = $allScripts
    }

    $scriptsToLoad | ForEach-Object {
        $ModuleFile = $_.Name
        try {
            . $_.FullName
        } catch {
            Write-Host "❌ Erreur dans $ModuleFile : $($_.Exception.Message)" -ForegroundColor Red
        }
    }
}

# =========================
# 🔒 PRIORITÉ DES FONCTIONS CUSTOM
# =========================
# Si une fonction custom partage un nom avec un alias natif,
# l'alias doit être retiré pour laisser la fonction prendre la priorité.
# Aucune exception: si la fonction existe, elle prend la priorité.
$AliasOverrideExclusions = @()

Get-Command -CommandType Function | ForEach-Object {
    $functionName = $_.Name

    if ($AliasOverrideExclusions -contains $functionName) {
        return
    }

    if (Test-Path ("Alias:{0}" -f $functionName)) {
        Remove-Item ("Alias:{0}" -f $functionName) -Force -ErrorAction SilentlyContinue
    }
}
