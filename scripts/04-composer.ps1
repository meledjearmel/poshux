# =========================
# 🎼 COMPOSER DEPENDENCY MANAGER
# =========================

# Vérification Composer
if (-not (Get-Command composer -ErrorAction SilentlyContinue)) {
    Write-Host ""
    Write-Host "⚠️  Composer n'est pas installé" -ForegroundColor Yellow
    Write-Host "   Pour installer Composer:" -ForegroundColor Gray
    Write-Host ""
    Write-Host "   winget install Composer.Composer" -ForegroundColor Cyan  
    Write-Host ""
}

function Test-ComposerProject {
    if (-not (Test-Path "composer.json")) {
        Write-Host "❌ Commande disponible uniquement à la racine d'un projet Composer (composer.json introuvable)." -ForegroundColor Red
        return $false
    }
    return $true
}

function ci { 
    if (-not (Test-ComposerProject)) { return }
    Write-Host "📥 Composer install..." -ForegroundColor Cyan
    
    if (Test-Path "composer.lock") {
        Write-Host "   Réinstallation des versions lockées" -ForegroundColor Gray
    }
    
    composer install
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✅ Dépendances installées" -ForegroundColor Green
    } else {
        Write-Host "❌ Erreur lors de l'installation" -ForegroundColor Red
    }
}

function cu { 
    if (-not (Test-ComposerProject)) { return }
    Write-Host "🔄 Composer update..." -ForegroundColor Yellow
    composer update
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✅ Dépendances mises à jour" -ForegroundColor Green
    } else {
        Write-Host "❌ Erreur lors de la mise à jour" -ForegroundColor Red
    }
}

function cr { 
    if (-not (Test-ComposerProject)) { return }
    if ($args.Count -eq 0) {
        Write-Host "Usage: cr [vendor/package]" -ForegroundColor Yellow
        Write-Host "  Exemple: cr laravel/sanctum" -ForegroundColor Gray
        return
    }
    
    Write-Host "📦 Installation de $args..." -ForegroundColor Cyan
    composer require $args
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✅ Package installé" -ForegroundColor Green
    } else {
        Write-Host "❌ Erreur lors de l'installation" -ForegroundColor Red
    }
}

function crm { 
    if (-not (Test-ComposerProject)) { return }
    if ($args.Count -eq 0) {
        Write-Host "Usage: crm [vendor/package]" -ForegroundColor Yellow
        return
    }
    
    Write-Host "🗑️ Suppression de $args..." -ForegroundColor Yellow
    composer remove $args
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✅ Package supprimé" -ForegroundColor Green
    } else {
        Write-Host "❌ Erreur lors de la suppression" -ForegroundColor Red
    }
}

# =========================
# 📊 STATUS & DIAGNOSTICS
# =========================

function comp-show {
    if (-not (Test-ComposerProject)) { return }
    Write-Host "📋 Packages Composer installés:" -ForegroundColor Cyan
    Write-Host ""
    composer show $args
}

function comp-outdated {
    if (-not (Test-ComposerProject)) { return }
    Write-Host "🔄 Packages outdated:" -ForegroundColor Yellow
    Write-Host ""
    composer outdated
}

function comp-validate {
    if (-not (Test-ComposerProject)) { return }
    Write-Host "✓ Validation composer.json..." -ForegroundColor Cyan
    composer validate
}

function comp-check-platform {
    if (-not (Test-ComposerProject)) { return }
    Write-Host "🔍 Vérification des dépendances platform..." -ForegroundColor Cyan
    composer check-platform-reqs
}

# =========================
# 🧹 CLEANUP
# =========================

function comp-cleanup {
    if (-not (Test-ComposerProject)) { return }
    Write-Host "🧹 Nettoyage de composer..." -ForegroundColor Yellow
    composer dumpautoload -o
    Write-Host "✅ Autoloader optimisé" -ForegroundColor Green
}

function vendor-clear {
    param([switch]$force)
    if (-not (Test-ComposerProject)) { return }

    Write-Host "🗑️ Suppression du dossier vendor..." -ForegroundColor Yellow
    if (-not $force) {
        $confirm = Read-Host "Confirmer vendor-clear (vendor + composer.lock) ? (oui/non)"
        if ($confirm -notin @("oui", "o", "yes", "y")) {
            Write-Host "❌ Annulé" -ForegroundColor Red
            return
        }
    }
    
    if (Test-Path "vendor") {
        Remove-Item vendor -Recurse -Force
        Write-Host "✓ vendor supprimé" -ForegroundColor Green
    }
    
    if (Test-Path "composer.lock") {
        Remove-Item composer.lock -Force
        Write-Host "✓ composer.lock supprimé" -ForegroundColor Green
    }
    
    Write-Host ""
    Write-Host "📥 Réinstallation..." -ForegroundColor Cyan
    composer install
    Write-Host "✅ Réinstallation terminée" -ForegroundColor Green
}

# =========================
# 🔍 SEARCH & INFO
# =========================

function comp-search {
    param([string]$query)
    
    if (-not $query) {
        Write-Host "Usage: comp-search [query]" -ForegroundColor Yellow
        return
    }
    
    Write-Host "🔍 Recherche de '$query' sur packagist..." -ForegroundColor Cyan
    composer search $query
}

function comp-why {
    param([string]$package)
    if (-not (Test-ComposerProject)) { return }
    
    if (-not $package) {
        Write-Host "Usage: comp-why [package]" -ForegroundColor Yellow
        return
    }
    
    Write-Host "🔍 Dépendances pour '$package':" -ForegroundColor Cyan
    composer why $package
}

# =========================
# 🚀 SCRIPTS COMPOSER
# =========================

function comp-scripts {
    if (-not (Test-ComposerProject)) { return }
    
    Write-Host "📜 Scripts disponibles dans composer.json:" -ForegroundColor Cyan
    Write-Host ""
    
    $json = Get-Content composer.json | ConvertFrom-Json
    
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

# =========================
# 📦 LARAVEL SPECIFIC
# =========================

function comp-laravel {
    Write-Host "🎯 Packages Laravel recommandés:" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "  Testing & Debug:" -ForegroundColor Yellow
    Write-Host "    • laravel/tinker" -ForegroundColor Gray
    Write-Host "    • laravel/telescope" -ForegroundColor Gray
    Write-Host "    • barryvdh/laravel-debugbar" -ForegroundColor Gray
    Write-Host ""
    Write-Host "  Auth & Security:" -ForegroundColor Yellow
    Write-Host "    • laravel/sanctum" -ForegroundColor Gray
    Write-Host "    • laravel/passport" -ForegroundColor Gray
    Write-Host ""
    Write-Host "  API & Tools:" -ForegroundColor Yellow
    Write-Host "    • laravel/framework" -ForegroundColor Gray
    Write-Host "    • spatie/laravel-permission" -ForegroundColor Gray
}
