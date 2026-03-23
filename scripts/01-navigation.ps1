# =========================
# 🧭 NAVIGATION OPTIMIZED
# =========================

# Vérification eza
if (-not (Get-Command eza -ErrorAction SilentlyContinue)) {
    Write-Host ""
    Write-Host "⚠️  eza n'est pas installé" -ForegroundColor Yellow
    Write-Host "   Pour installer eza (meilleur que ls):" -ForegroundColor Gray
    Write-Host ""
    Write-Host "   winget install atjson.eza" -ForegroundColor Cyan
    Write-Host ""
}

# PSFzf (optionnel - nécessite fzf en PATH)
if (Get-Command fzf -ErrorAction SilentlyContinue) {
    Import-Module PSFzf -ErrorAction SilentlyContinue

    if ($?) {
        Set-PsFzfOption -PSReadlineChordProvider 'Ctrl+t'
        Set-PsFzfOption -PSReadlineChordReverseHistory 'Ctrl+r'
        Set-PsFzfOption -PSReadlineChordSetLocation 'Alt+c'
    }
} else {
    Write-Host ""
    Write-Host "⚠️  fzf n'est pas installé" -ForegroundColor Yellow
    Write-Host "   Pour installer fzf (recherche interactive):" -ForegroundColor Gray
    Write-Host ""
    Write-Host "   winget install junegunn.fzf" -ForegroundColor Cyan
    Write-Host ""
}

# =========================
# 📁 ZOXIDE INTEGRATION
# =========================

if (Get-Command zoxide -ErrorAction SilentlyContinue) {
    function zi {
        if (Get-Command fzf -ErrorAction SilentlyContinue) {
            $dir = zoxide query -l | fzf
        } else {
            $dir = zoxide query -l | Select-Object -First 1
        }
        if ($dir) { 
            Set-Location $dir
            Write-Host "→ $(Get-Location)" -ForegroundColor Cyan
        }
    }

    function zoxide-frecent {
        Write-Host "🔥 Répertoires fréquents:" -ForegroundColor Cyan
        zoxide query -l
    }
} else {
    Write-Host ""
    Write-Host "⚠️  zoxide n'est pas installé" -ForegroundColor Yellow
    Write-Host "   Pour installer zoxide (navigation intelligente):" -ForegroundColor Gray
    Write-Host ""
    Write-Host "   winget install ajeetdsouza.zoxide" -ForegroundColor Cyan
    Write-Host ""
}

# =========================
# 📂 LISTING COMMANDS (EZA)
# =========================

if (Get-Command eza -ErrorAction SilentlyContinue) {
    function ls { eza --icons --group-directories-first }

    function ll { 
        Write-Host "📂 Listing détaillé:" -ForegroundColor Cyan
        eza -l --icons --git 
    }

    function lt { 
        Write-Host "🌳 Tree view:" -ForegroundColor Cyan
        eza --tree --level=2 --icons 
    }

    function lta { 
        Write-Host "🌳 Tree view (tout):" -ForegroundColor Cyan
        eza --tree --icons 
    }

    function la { 
        Write-Host "📂 Fichiers cachés:" -ForegroundColor Cyan
        eza -la --icons --group-directories-first 
    }

    function lah { 
        Write-Host "📂 Fichiers cachés (human-readable):" -ForegroundColor Cyan
        eza -lah --icons --group-directories-first
    }
}

# =========================
# 📄 FILE PREVIEW (BAT)
# =========================

function Invoke-Cat {
    if (Get-Command bat -ErrorAction SilentlyContinue) {
        bat --paging=never $args
        return
    }

    # Fallback natif si bat n'est pas encore disponible
    Get-Content @args
}

if (Test-Path Alias:cat) {
    Remove-Item Alias:cat -Force -ErrorAction SilentlyContinue
}
Set-Alias -Name cat -Value Invoke-Cat -Force -Scope Global

# =========================
# 🔍 SEARCH FUNCTIONS
# =========================

function find-dir {
    param([string]$name = "*")
    
    if ($name -eq "*") {
        Write-Host "Usage: find-dir [pattern]" -ForegroundColor Yellow
        return
    }
    
    Write-Host "🔍 Répertoires correspondant à '$name':" -ForegroundColor Cyan
    Get-ChildItem -Path . -Recurse -Directory -Filter "*$name*" -ErrorAction SilentlyContinue | ForEach-Object {
        Write-Host "  $(resolve-path -Relative $_)" -ForegroundColor Green
    }
}

function find-file {
    param([string]$name = "*")
    
    if ($name -eq "*") {
        Write-Host "Usage: find-file [pattern]" -ForegroundColor Yellow
        return
    }
    
    Write-Host "🔍 Fichiers correspondant à '$name':" -ForegroundColor Cyan
    Get-ChildItem -Path . -Recurse -File -Filter "*$name*" -ErrorAction SilentlyContinue | ForEach-Object {
        Write-Host "  $(resolve-path -Relative $_)" -ForegroundColor Green
    }
}

# =========================
# 📊 FOLDER STATISTICS
# =========================

function du-max {
    param([int]$count = 10)
    
    Write-Host "📊 Dossiers les plus volumineux:" -ForegroundColor Cyan
    Write-Host ""
    Get-ChildItem -Directory | Sort-Object { (Get-ChildItem $_ -Recurse -File | Measure-Object -Property Length -Sum).Sum } -Descending | Select-Object -First $count | ForEach-Object {
        $size = (Get-ChildItem $_ -Recurse -File | Measure-Object -Property Length -Sum).Sum / 1MB
        Write-Host "  $('{0:N2}' -f $size) MB - $($_.Name)" -ForegroundColor Green
    }
}

# =========================
# 💾 SIZE & USAGE
# =========================

function size {
    if ($args.Count -eq 0) {
        Write-Host "Usage: size [path]" -ForegroundColor Yellow
        return
    }
    
    $path = $args[0]
    $size = (Get-ChildItem -Recurse $path -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum / 1MB
    Write-Host "📦 Taille de $(Split-Path -Leaf $path): $('{0:N2}' -f $size) MB" -ForegroundColor Green
}

# =========================
# 🔍 FZF FILE SEARCH (optionnel)
# =========================

if (Get-Command fzf -ErrorAction SilentlyContinue) {
    function ff {
        Write-Host "🔍 Sélectionner un fichier..." -ForegroundColor Cyan
        Get-ChildItem -Recurse -File -ErrorAction SilentlyContinue | 
            Select-Object -Expand FullName | fzf
    }

    function fo {
        Write-Host "🔎 Chercher et ouvrir un fichier..." -ForegroundColor Cyan
        $f = ff
        if ($f) { 
            Write-Host "📂 Ouverture: $f" -ForegroundColor Green
            code $f 
        }
    }

    function ffd {
        Write-Host "📁 Sélectionner un dossier..." -ForegroundColor Cyan
        Get-ChildItem -Recurse -Directory -ErrorAction SilentlyContinue | 
            Select-Object -Expand FullName | fzf
    }
}
