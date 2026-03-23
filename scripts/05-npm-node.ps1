# =========================
# 📦 NPM & NODE DEPENDENCY MANAGER
# =========================

# Vérification Node.js
if (-not (Get-Command node -ErrorAction SilentlyContinue)) {
    Write-Host ""
    Write-Host "⚠️  Node.js n'est pas installé" -ForegroundColor Yellow
    Write-Host "   Pour installer Node.js (inclut npm):" -ForegroundColor Gray
    Write-Host ""
    Write-Host "   winget install OpenJS.NodeJS" -ForegroundColor Cyan  
    Write-Host ""
}

# Vérification npm
if (-not (Get-Command npm -ErrorAction SilentlyContinue)) {
    Write-Host ""
    Write-Host "⚠️  npm n'est pas installé" -ForegroundColor Yellow
    Write-Host "   npm est inclus avec Node.js:" -ForegroundColor Gray
    Write-Host ""
    Write-Host "   winget install OpenJS.NodeJS" -ForegroundColor Cyan  
    Write-Host ""
}

function Test-NodeProject {
    if (-not (Test-Path "package.json")) {
        Write-Host "❌ Commande disponible uniquement à la racine d'un projet Node (package.json introuvable)." -ForegroundColor Red
        return $false
    }
    return $true
}

function ni { 
    if (-not (Test-NodeProject)) { return }
    Write-Host "📥 npm install..." -ForegroundColor Cyan
    
    if (Test-Path "package-lock.json") {
        Write-Host "   Réinstallation des versions lockées" -ForegroundColor Gray
    }
    
    npm install
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✅ Dépendances installées" -ForegroundColor Green
    } else {
        Write-Host "❌ Erreur lors de l'installation" -ForegroundColor Red
    }
}

function nid { 
    if (-not (Test-NodeProject)) { return }
    if ($args.Count -eq 0) {
        Write-Host "Usage: nid [package-name]" -ForegroundColor Yellow
        return
    }
    
    Write-Host "📦 Installation de $args (dev)..." -ForegroundColor Cyan
    npm install --save-dev $args
}

function dev { 
    if (-not (Test-NodeProject)) { return }
    Write-Host "🚀 Démarrage du serveur Vite..." -ForegroundColor Cyan
    npm run dev
}

function build { 
    if (-not (Test-NodeProject)) { return }
    Write-Host "🔨 Build production..." -ForegroundColor Cyan
    npm run build
}

function preview {
    if (-not (Test-NodeProject)) { return }
    Write-Host "👁️ Aperçu du build production..." -ForegroundColor Cyan
    npm run preview
}

# =========================
# 🧹 CLEANUP
# =========================

function reset-node {
    param([switch]$force)
    if (-not (Test-NodeProject)) { return }

    Write-Host "🗑️ Suppression de node_modules et package-lock.json..." -ForegroundColor Yellow
    if (-not $force) {
        $confirm = Read-Host "Confirmer reset-node (node_modules + lockfile) ? (oui/non)"
        if ($confirm -notin @("oui", "o", "yes", "y")) {
            Write-Host "❌ Annulé" -ForegroundColor Red
            return
        }
    }
    
    if (Test-Path "node_modules") {
        Remove-Item node_modules -Recurse -Force -ErrorAction SilentlyContinue
        Write-Host "✓ node_modules supprimé" -ForegroundColor Green
    }
    
    if (Test-Path "package-lock.json") {
        Remove-Item package-lock.json -Force -ErrorAction SilentlyContinue
        Write-Host "✓ package-lock.json supprimé" -ForegroundColor Green
    }
    
    Write-Host ""
    Write-Host "📥 Réinstallation..." -ForegroundColor Cyan
    npm install
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✅ Réinstallation terminée" -ForegroundColor Green
    }
}

function node-cache-clear {
    Write-Host "🧹 Effacement du cache npm..." -ForegroundColor Yellow
    npm cache clean --force
    Write-Host "✅ Cache npm effacé" -ForegroundColor Green
}

# =========================
# 📊 STATUS & DIAGNOSTICS
# =========================

function npm-scripts {
    if (-not (Test-NodeProject)) { return }
    
    Write-Host "📜 Scripts npm disponibles:" -ForegroundColor Cyan
    Write-Host ""
    
    $json = Get-Content package.json | ConvertFrom-Json
    
    if ($json."scripts") {
        $json."scripts" | Get-Member -MemberType NoteProperty | ForEach-Object {
            $name = $_.Name
            $command = $json."scripts".$name
            Write-Host "  ▶ $name" -ForegroundColor Green
            Write-Host "    └─ $command" -ForegroundColor Gray
        }
    } else {
        Write-Host "  ❌ Aucun script défini" -ForegroundColor Yellow
    }
}

function npm-list {
    if (-not (Test-NodeProject)) { return }
    Write-Host "📋 Packages npm installés:" -ForegroundColor Cyan
    Write-Host ""
    npm list --depth=0
}

function npm-outdated {
    if (-not (Test-NodeProject)) { return }
    Write-Host "🔄 Packages outdated:" -ForegroundColor Yellow
    Write-Host ""
    npm outdated
}

function npm-audit {
    if (-not (Test-NodeProject)) { return }
    Write-Host "🔍 Vérification des vulnérabilités..." -ForegroundColor Cyan
    npm audit
}

function npm-audit-fix {
    if (-not (Test-NodeProject)) { return }
    Write-Host "🔧 Correction automatique des vulnérabilités..." -ForegroundColor Yellow
    npm audit fix
}

# =========================
# 📥 INSTALL PACKAGES
# =========================

function npm-add {
    if (-not (Test-NodeProject)) { return }
    if ($args.Count -eq 0) {
        Write-Host "Usage: npm-add [package-name]" -ForegroundColor Yellow
        return
    }
    
    Write-Host "📦 Installation de $args..." -ForegroundColor Cyan
    npm install $args
}

function npm-add-dev {
    if (-not (Test-NodeProject)) { return }
    if ($args.Count -eq 0) {
        Write-Host "Usage: npm-add-dev [package-name]" -ForegroundColor Yellow
        return
    }
    
    Write-Host "📦 Installation de $args (dev)..." -ForegroundColor Cyan
    npm install --save-dev $args
}

function npm-remove {
    if (-not (Test-NodeProject)) { return }
    if ($args.Count -eq 0) {
        Write-Host "Usage: npm-remove [package-name]" -ForegroundColor Yellow
        return
    }
    
    Write-Host "🗑️ Suppression de $args..." -ForegroundColor Yellow
    npm uninstall $args
}

# =========================
# 🎯 FRAMEWORKS/TOOLS
# =========================

function npm-check-deps {
    if (-not (Test-NodeProject)) { return }
    Write-Host "🔍 Vérification des dépendances manquantes..." -ForegroundColor Cyan
    npm list --missing
}

function npm-info {
    param([string]$package)
    
    if (-not $package) {
        Write-Host "Usage: npm-info [package-name]" -ForegroundColor Yellow
        return
    }
    
    Write-Host "ℹ️ Informations sur '$package':" -ForegroundColor Cyan
    npm view $package
}

function npm-search {
    param([string]$query)
    
    if (-not $query) {
        Write-Host "Usage: npm-search [query]" -ForegroundColor Yellow
        return
    }
    
    Write-Host "🔍 Recherche de '$query' sur npm..." -ForegroundColor Cyan
    npm search $query --long
}

# =========================
# 🚀 PROJECT INFO
# =========================

function node-version {
    Write-Host "📦 Node & npm versions:" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "  Node: $(node -v)" -ForegroundColor Green
    Write-Host "  npm: $(npm -v)" -ForegroundColor Green
}

function npm-who-am-i {
    Write-Host "👤 Utilisateur npm connecté:" -ForegroundColor Cyan
    npm whoami
}

function npm-config-get {
    param([string]$key)
    
    if (-not $key) {
        Write-Host "Usage: npm-config-get [key]" -ForegroundColor Yellow
        Write-Host "  Exemple: npm-config-get registry" -ForegroundColor Gray
        return
    }
    
    Write-Host "⚙️ Configuration npm pour '$key':" -ForegroundColor Cyan
    npm config get $key
}
