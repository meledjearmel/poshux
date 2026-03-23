# =========================
# 🔧 GIT & LAZYGIT
# =========================

# Vérification Git
if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    Write-Host ""
    Write-Host "⚠️  Git n'est pas installé" -ForegroundColor Yellow
    Write-Host "   Pour installer Git:" -ForegroundColor Gray
    Write-Host ""
    Write-Host "   winget install Git.Git" -ForegroundColor Cyan
    Write-Host ""
}

# posh-git (Git integration)
if (-not (Get-Module -ListAvailable -Name posh-git)) {
    Write-Host ""
    Write-Host "⚠️  Module posh-git n'est pas installé" -ForegroundColor Yellow
    Write-Host "   Pour installer posh-git (intégration Git):" -ForegroundColor Gray
    Write-Host ""
    Write-Host "   Install-Module -Name posh-git -Repository PSGallery -Force" -ForegroundColor Cyan
    Write-Host ""
} else {
    Import-Module posh-git -ErrorAction SilentlyContinue
}

# =========================
# 📊 STATUS COMMANDS
# =========================

if (Get-Command git -ErrorAction SilentlyContinue) {
    function gs { 
        Write-Host "📊 Git status:" -ForegroundColor Cyan
        git status 
    }

    function gst { 
        Write-Host "📊 Status compact:" -ForegroundColor Cyan
        git status --short 
    }

    function gll {
        Write-Host "📋 Status porcelain:" -ForegroundColor Cyan
        git status --porcelain
    }
}

# =========================
# ➕ STAGING CHANGES
# =========================

function ga { 
    git add .
    Write-Host "✅ Tous les fichiers ajoutés" -ForegroundColor Green
}

function gaa {
    Write-Host "📋 Fichiers à ajouter:" -ForegroundColor Cyan
    git status --short
    $file = Read-Host "Fichier à ajouter"
    if ($file) {
        git add $file
        Write-Host "✅ $file ajouté" -ForegroundColor Green
    }
}

function gadd {
    param([string]$file)
    
    if (-not $file) {
        Write-Host "Usage: gadd [file]" -ForegroundColor Yellow
        return
    }
    
    git add $file
    Write-Host "✅ $file ajouté" -ForegroundColor Green
}

# =========================
# 📝 COMMIT COMMANDS
# =========================

function gc { 
    if ($args.Count -eq 0) {
        Write-Host "Usage: gc 'message'" -ForegroundColor Yellow
        return
    }
    
    git commit -m "$args"
}

function gca {
    if ($args.Count -eq 0) {
        Write-Host "Usage: gca 'message'" -ForegroundColor Yellow
        return
    }
    
    Write-Host "📝 Amend commit..." -ForegroundColor Yellow
    git commit --amend -m "$args"
}

function gcam {
    if ($args.Count -eq 0) {
        Write-Host "Usage: gcam 'message'" -ForegroundColor Yellow
        return
    }
    
    git add .
    git commit -m "$args"
}

# =========================
# 🔄 PUSH / PULL
# =========================

function gp { 
    Write-Host "📤 Push en cours..." -ForegroundColor Cyan
    git push 
}

function gpl {
    param([switch]$force)

    if (-not $force) {
        Write-Host "⚠️  Push forcé détecté (--force-with-lease)" -ForegroundColor Yellow
        $confirm = Read-Host "Confirmer le push forcé ? (oui/non)"
        if ($confirm -notin @("oui", "o", "yes", "y")) {
            Write-Host "❌ Annulé" -ForegroundColor Red
            return
        }
    }
    Write-Host "📤 Push forcé en cours..." -ForegroundColor Yellow
    git push --force-with-lease
}

function gl { 
    Write-Host "📥 Pull en cours..." -ForegroundColor Cyan
    git pull 
}

function glr {
    Write-Host "📥 Pull avec rebase..." -ForegroundColor Cyan
    git pull --rebase
}

# =========================
# 🌳 BRANCH COMMANDS
# =========================

function gbr { 
    Write-Host "🌳 Branches disponibles:" -ForegroundColor Cyan
    if (Get-Command fzf -ErrorAction SilentlyContinue) {
        $branch = git branch -a | fzf
    } else {
        git branch -a
        $branch = Read-Host "Branche à utiliser"
    }
    
    if ($branch) { 
        $cleanBranch = $branch -replace '^\s*[\*\+]?\s*|remotes/origin/', ''
        Write-Host "🔄 Checkout: $cleanBranch" -ForegroundColor Yellow
        git checkout $cleanBranch 
    }
}

function gb {
    Write-Host "🌳 Branches locales:" -ForegroundColor Cyan
    git branch -v
}

function gba {
    Write-Host "🌳 Toutes les branches:" -ForegroundColor Cyan
    git branch -av
}

function gbn {
    param([string]$name)
    
    if (-not $name) {
        Write-Host "Usage: gbn [branch-name]" -ForegroundColor Yellow
        return
    }
    
    Write-Host "✚ Création branche: $name" -ForegroundColor Green
    git checkout -b $name
}

function gbd {
    param([string]$name)
    
    if (-not $name) {
        Write-Host "Usage: gbd [branch-name]" -ForegroundColor Yellow
        return
    }
    
    Write-Host "🗑️ Suppression branche: $name" -ForegroundColor Yellow
    git branch -d $name
}

# =========================
# 📝 DIFF COMMANDS
# =========================

function gd { 
    Write-Host "📝 Diff HEAD:" -ForegroundColor Cyan
    git diff HEAD 
}

function gds {
    Write-Host "📝 Diff staged:" -ForegroundColor Cyan
    git diff --cached
}

function gdt {
    param([string]$file)
    
    if (-not $file) {
        Write-Host "Usage: gdt [file]" -ForegroundColor Yellow
        return
    }
    
    git diff $file
}

# =========================
# 📋 LOG COMMANDS
# =========================

function glog { 
    Write-Host "📋 Git log:" -ForegroundColor Cyan
    git log --oneline -10
}

function glogv {
    Write-Host "📋 Git log (verbose):" -ForegroundColor Cyan
    git log --format="%h - %s (%ar)" --date=relative -10
}

function gloga {
    Write-Host "📋 Git log (toutes branches):" -ForegroundColor Cyan
    git log --all --oneline --graph -15
}

# =========================
# ↩️ UNDO COMMANDS
# =========================

function greset {
    param([string]$file)
    
    if (-not $file) {
        Write-Host "Usage: greset [file]" -ForegroundColor Yellow
        return
    }
    
    Write-Host "↩️ Reset: $file" -ForegroundColor Yellow
    git reset $file
}

function grevert {
    if ($args.Count -eq 0) {
        Write-Host "Usage: grevert [commit]" -ForegroundColor Yellow
        return
    }
    
    Write-Host "↩️ Revert: $args" -ForegroundColor Yellow
    git revert $args
}

# =========================
# 🎯 STASH COMMANDS
# =========================

function gstash { git stash }

function gstashp { git stash pop }

function gstashl { 
    Write-Host "📦 Stash list:" -ForegroundColor Cyan
    git stash list 
}

# =========================
# 🚀 LAZYGIT
# =========================

if (Get-Command lazygit -ErrorAction SilentlyContinue) {
    function lg { 
        Write-Host "🚀 Démarrage LazyGit..." -ForegroundColor Cyan
        lazygit 
    }
} else {
    Write-Host ""
    Write-Host "⚠️  lazygit n'est pas installé" -ForegroundColor Yellow
    Write-Host "   Pour installer lazygit (UI Git avancée):" -ForegroundColor Gray
    Write-Host ""
    Write-Host "   winget install jesseduffield.lazygit" -ForegroundColor Cyan
    Write-Host ""
}

# =========================
# 🎯 ADVANCED GIT WORKFLOW
# =========================

if (Get-Command git -ErrorAction SilentlyContinue) {
    
    # Quick commit with type
    function g-commit-type {
        param([string]$type = "", [string]$message = "")
        
        $types = @("feat", "fix", "docs", "style", "refactor", "perf", "test", "chore")
        
        if ([string]::IsNullOrWhiteSpace($type)) {
            Write-Host "📝 Types disponibles:" -ForegroundColor Cyan
            for ($i = 0; $i -lt $types.Count; $i++) {
                Write-Host "  [$($i + 1)] $($types[$i])" -ForegroundColor Green
            }
            $choice = Read-Host "Choisir un type (numéro)"
            
            if ($choice -match '^\d+$' -and [int]$choice -ge 1 -and [int]$choice -le $types.Count) {
                $type = $types[[int]$choice - 1]
            } else {
                Write-Host "❌ Choix invalide" -ForegroundColor Red
                return
            }
        }
        
        if ([string]::IsNullOrWhiteSpace($message)) {
            $message = Read-Host "Message"
        }
        
        git commit -m "${type}: ${message}"
        Write-Host "✅ Commit: ${type}: ${message}" -ForegroundColor Green
    }
    
    # Switch branch with fzf
    function g-branch-switch {
        if (Get-Command fzf -ErrorAction SilentlyContinue) {
            $branch = git branch -a | fzf --preview 'git log -1 --format=%b {1}' | % { $_.Trim() -replace '^\* ', '' }
            if ($branch) {
                Write-Host "🔄 Switch to: $branch" -ForegroundColor Yellow
                git checkout $branch
            }
        } else {
            Write-Host "⚠️  fzf n'est pas installé pour le preview" -ForegroundColor Yellow
            gb
        }
    }
    
    Set-Alias -Name gbsw -Value g-branch-switch -Force
    
    # Show changed files
    function g-changes {
        Write-Host "📄 Fichiers changés:" -ForegroundColor Cyan
        git diff --name-status HEAD
    }
    
    # Recent commits
    function g-recent {
        param([int]$count = 5)
        Write-Host "📋 $count derniers commits:" -ForegroundColor Cyan
        git log --oneline -n $count
    }
    
    # Show tag
    function g-tag-list {
        Write-Host "🏷️  Tags:" -ForegroundColor Cyan
        git tag -l
    }
    
    # Current branch name
    function g-branch-name {
        $branch = git rev-parse --abbrev-ref HEAD 2>$null
        if ($LASTEXITCODE -eq 0) {
            Write-Host "🌳 Branch: $branch" -ForegroundColor Green
        }
    }
    
    Set-Alias -Name gbname -Value g-branch-name -Force
}

