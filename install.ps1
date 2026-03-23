#Requires -Version 7.0

# ==========================================
# PowerShell Developer Profile
# Installation Simple
# ==========================================

param(
    [switch]$Force,
    [switch]$InstallOptionalTools
)

Write-Host "`n🚀 Installation du Profil PowerShell" -ForegroundColor Cyan
Write-Host "===================================`n"

# Vérifier PowerShell 7+
if ($PSVersionTable.PSVersion.Major -lt 7) {
    Write-Host "❌ PowerShell 7+ requis" -ForegroundColor Red
    exit 1
}
Write-Host "✅ PowerShell $($PSVersionTable.PSVersion.Major).$($PSVersionTable.PSVersion.Minor)" -ForegroundColor Green

# ==================== DÉPENDANCES ====================

Write-Host "`n📦 Vérification des dépendances..." -ForegroundColor Cyan

$wingetAvailable = [bool](Get-Command winget -ErrorAction SilentlyContinue)
if (-not $wingetAvailable) {
    Write-Host "⚠️ winget non disponible. Installation auto des binaires désactivée." -ForegroundColor Yellow
}

function Install-WingetPackage {
    param(
        [Parameter(Mandatory = $true)][string]$Id,
        [Parameter(Mandatory = $true)][string]$Command,
        [bool]$Required = $false
    )

    if (Get-Command $Command -ErrorAction SilentlyContinue) {
        Write-Host "✅ $Id déjà installé ($Command)" -ForegroundColor Green
        return $true
    }

    if (-not $wingetAvailable) {
        if ($Required) {
            Write-Host "❌ Dépendance requise manquante: $Id ($Command)" -ForegroundColor Red
            return $false
        }
        Write-Host "ℹ️ Optionnel non installé: $Id ($Command)" -ForegroundColor DarkGray
        return $true
    }

    Write-Host "📥 Installation de $Id..." -ForegroundColor Yellow
    winget install --id $Id --exact --silent --disable-interactivity --accept-package-agreements --accept-source-agreements --no-upgrade

    if (Get-Command $Command -ErrorAction SilentlyContinue) {
        Write-Host "✅ $Id installé" -ForegroundColor Green
        return $true
    }

    if ($Required) {
        Write-Host "❌ Installation échouée pour la dépendance requise: $Id" -ForegroundColor Red
        return $false
    }

    Write-Host "⚠️ Installation optionnelle échouée: $Id" -ForegroundColor Yellow
    return $true
}

$requiredTools = @(
    @{ id = "Git.Git"; cmd = "git" },
    @{ id = "JanDeDobbeleer.OhMyPosh"; cmd = "oh-my-posh" },
    @{ id = "junegunn.fzf"; cmd = "fzf" },
    @{ id = "sharkdp.bat"; cmd = "bat" },
    @{ id = "ajeetdsouza.zoxide"; cmd = "zoxide" },
    @{ id = "atjson.eza"; cmd = "eza" },
    @{ id = "jesseduffield.lazygit"; cmd = "lazygit" },
    @{ id = "Helix.Helix"; cmd = "hx" }
)

$optionalTools = @(
    @{ id = "OpenJS.NodeJS"; cmd = "node" },
    @{ id = "PHP.PHP"; cmd = "php" },
    @{ id = "Composer.Composer"; cmd = "composer" }
)

$requiredOk = $true
foreach ($tool in $requiredTools) {
    if (-not (Install-WingetPackage -Id $tool.id -Command $tool.cmd -Required $true)) {
        $requiredOk = $false
    }
}

if (-not $requiredOk) {
    Write-Host "`n❌ Installation interrompue: une dépendance requise est manquante." -ForegroundColor Red
    exit 1
}

if ($InstallOptionalTools) {
    Write-Host "`n📦 Installation des outils optionnels activée..." -ForegroundColor Cyan
    foreach ($tool in $optionalTools) {
        [void](Install-WingetPackage -Id $tool.id -Command $tool.cmd -Required $false)
    }
} else {
    Write-Host "`nℹ️ Outils optionnels ignorés. Utilise -InstallOptionalTools pour les installer." -ForegroundColor DarkGray
}

# Modules PowerShell
Write-Host "`n📦 Installation des modules PowerShell..." -ForegroundColor Cyan

$modules = @(
    "PSReadLine",
    "posh-git",
    "Terminal-Icons",
    "PSFzf"
)

function Install-PSModuleIfMissing {
    param(
        [Parameter(Mandatory = $true)][string]$Name
    )

    $existingModule = Get-Module -ListAvailable -Name $Name | Select-Object -First 1
    if ($null -ne $existingModule) {
        Write-Host "✅ $Name déjà installé (v$($existingModule.Version))" -ForegroundColor Green
        return
    }

    Write-Host "📥 Installation de $Name..." -ForegroundColor Yellow
    Install-Module -Name $Name -Repository PSGallery -Scope CurrentUser -Force -AllowClobber -AcceptLicense -ErrorAction SilentlyContinue
}

foreach ($mod in $modules) {
    Install-PSModuleIfMissing -Name $mod
}

# ==================== COPIER LES FICHIERS ====================

Write-Host "`n📂 Configuration du profil..." -ForegroundColor Cyan

$sourceDir = Split-Path $MyInvocation.MyCommand.Path
$profileDir = Split-Path $PROFILE -Parent

# Préparer le profil utilisateur ($PROFILE) sans dépendre d'un fichier template absent
if (-not (Test-Path $PROFILE)) {
    New-Item -ItemType File -Path $PROFILE -Force | Out-Null
    Write-Host "✅ Profil créé: $PROFILE" -ForegroundColor Green
} else {
    Write-Host "✅ Profil détecté: $PROFILE" -ForegroundColor Green
}

# Ajouter l'initialisation poshux dans le profil si manquant
$initBlock = @'
# chemin de base (ton dossier projet)
$ProfileRepo = if (Test-Path "$HOME\OneDrive\Documents\PowerShell\") {
    "$HOME\OneDrive\Documents\PowerShell\"
} else {
    "$HOME\Documents\PowerShell\"
}

# inclure l’init
$initPath = Join-Path $ProfileRepo 'poshux\poshux.ps1'
if (Test-Path $initPath) {
    . $initPath        # le point . exécute le fichier dans le contexte du profil
} else {
    Write-Host "Avertissement: $initPath introuvable" -ForegroundColor Yellow
}
'@

if (-not (Select-String -Path $PROFILE -Pattern "poshux.ps1" -SimpleMatch -Quiet)) {
    Add-Content -Path $PROFILE -Value "`n$initBlock`n"
    Write-Host "✅ Bloc d'initialisation poshux ajouté à $PROFILE" -ForegroundColor Green
} else {
    Write-Host "ℹ️ Bloc poshux déjà présent dans $PROFILE" -ForegroundColor Cyan
}

# Créer et copier les scripts
$scriptsDir = "$profileDir\poshux\scripts"
New-Item -ItemType Directory -Path $scriptsDir -Force -ErrorAction SilentlyContinue | Out-Null

if (Test-Path "$sourceDir\scripts") {
    Copy-Item "$sourceDir\scripts\*.ps1" $scriptsDir -Force
    Write-Host "✅ Scripts de configuration copiés" -ForegroundColor Green
} else {
    Write-Host "⚠️ Dossier Scripts introuvable dans $sourceDir" -ForegroundColor Yellow
}

# Copier la configuration (console.json, script-codes.json, etc.)
$poshuxRoot = Join-Path $profileDir "poshux"
$configTarget = Join-Path $poshuxRoot "config"
if (Test-Path "$sourceDir\config") {
    New-Item -ItemType Directory -Path $configTarget -Force -ErrorAction SilentlyContinue | Out-Null
    Copy-Item "$sourceDir\config\*" $configTarget -Force
    Write-Host "✅ Fichiers config copiés vers $configTarget" -ForegroundColor Green
} else {
    Write-Host "ℹ️ Aucun dossier config local à copier" -ForegroundColor DarkGray
}

# Copier les modules locaux (optionnel)
if (Test-Path "$sourceDir\Modules") {
    $modulesDir = "$profileDir\Modules"
    New-Item -ItemType Directory -Path $modulesDir -Force -ErrorAction SilentlyContinue | Out-Null
    Copy-Item "$sourceDir\Modules\*" $modulesDir -Recurse -Force
    Write-Host "✅ Modules copiés" -ForegroundColor Green
} else {
    Write-Host "ℹ️ Aucun dossier Modules local à copier" -ForegroundColor DarkGray
}

# ==================== FIN ====================

Write-Host "`n"
Write-Host "✅ Installation terminée!" -ForegroundColor Green
Write-Host "`n📁 Profil: $PROFILE" -ForegroundColor Cyan
Write-Host "📁 Scripts: $scriptsDir`n" -ForegroundColor Cyan
Write-Host "🔄 Redémarre PowerShell pour compléter l'installation`n" -ForegroundColor Yellow