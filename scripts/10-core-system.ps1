# =========================
# 🔧 CORE SYSTEM UTILITIES
# =========================

# Performance tracking
$global:ProfileStartTime = Get-Date

function Measure-ProfileLoad {
    $elapsed = (Get-Date) - $global:ProfileStartTime
    $ms = $elapsed.TotalMilliseconds
    
    if ($ms -gt 500) {
        Write-Host ""
        Write-Host "⏱️  Temps de chargement: $('{0:N0}' -f $ms)ms" -ForegroundColor Yellow
        if ($ms -gt 1000) {
            Write-Host "   ⚠️  Profil un peu lent - considère le profilage" -ForegroundColor Red
        }
    }
}

function Test-Timestamp {
    return Get-Date -Format "HH:mm:ss.fff"
}

function Get-ThemePath {
    $profileRoot = Split-Path $PROFILE
    # Cherche d'abord dans poshux/Themes, puis fallback sur Themes
    $ohMyPoshPath = Join-Path $profileRoot "poshux\themes"
    $simplePath = Join-Path $profileRoot "Themes"
    
    if (Test-Path $ohMyPoshPath) {
        return $ohMyPoshPath
    } elseif (Test-Path $simplePath) {
        return $simplePath
    } else {
        # Crée le dossier par défaut s'il n'existe pas
        return $ohMyPoshPath
    }
}

function Get-StackConfigPath {
    return Join-Path (Split-Path $PROFILE) "Stacks"
}

# Initialize directories
$themePath = Get-ThemePath
$stackPath = Get-StackConfigPath

if (-not (Test-Path $themePath)) {
    New-Item -ItemType Directory -Path $themePath -Force | Out-Null
}

if (-not (Test-Path $stackPath)) {
    New-Item -ItemType Directory -Path $stackPath -Force | Out-Null
}

$global:CurrentStack = "default"
$global:LoadedModules = @()
