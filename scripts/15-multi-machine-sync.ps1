# =========================
# 🔄 MULTI-MACHINE SYNC
# =========================

$global:SyncConfig = @{
    enabled = $false
    repo = ""
    branch = "master"
    lastSync = $null
}

function Init-ProfileSync {
    param([string]$gitUrl)
    
    if ([string]::IsNullOrWhiteSpace($gitUrl)) {
        Write-Host "Usage: sync-init https://github.com/user/powershell-profile.git" -ForegroundColor Yellow
        return
    }
    
    $profileDir = Split-Path $PROFILE
    $syncDir = Join-Path $profileDir ".sync"
    
    if (-not (Test-Path $syncDir)) {
        New-Item -ItemType Directory -Path $syncDir -Force | Out-Null
    }
    
    Write-Host ""
    Write-Host "🔄 Initialisation sync..." -ForegroundColor Cyan
    
    Push-Location $syncDir
    
    git clone $gitUrl . 2>$null
    
    if ($LASTEXITCODE -eq 0) {
        # Detecter automatiquement la branche par defaut du remote
        $detectedBranch = git symbolic-ref --short refs/remotes/origin/HEAD 2>$null
        if ($LASTEXITCODE -eq 0 -and $detectedBranch) {
            $global:SyncConfig.branch = ($detectedBranch -replace "^origin/", "")
        } else {
            $currentBranch = git rev-parse --abbrev-ref HEAD 2>$null
            if ($LASTEXITCODE -eq 0 -and $currentBranch) {
                $global:SyncConfig.branch = $currentBranch
            }
        }

        $global:SyncConfig.enabled = $true
        $global:SyncConfig.repo = $gitUrl
        Write-Host "✅ Sync initialisé (branche: $($global:SyncConfig.branch))" -ForegroundColor Green
    } else {
        Write-Host "❌ Erreur lors du clone" -ForegroundColor Red
    }
    
    Pop-Location
}

function Sync-ProfileChanges {
    if (-not $global:SyncConfig.enabled) {
        Write-Host "❌ Sync n'est pas initialisé" -ForegroundColor Red
        Write-Host "   Utilise: sync-init [git-url]" -ForegroundColor Yellow
        return
    }
    
    $profileDir = Split-Path $PROFILE
    $syncDir = Join-Path $profileDir ".sync"
    
    Write-Host ""
    Write-Host "🔄 Synchronisation..." -ForegroundColor Cyan
    
    Push-Location $syncDir
    
    # Pull latest changes
    git pull origin $global:SyncConfig.branch 2>$null
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✅ Sync complétée" -ForegroundColor Green
        $global:SyncConfig.lastSync = Get-Date
    } else {
        Write-Host "⚠️  Sync partielle ou en conflit" -ForegroundColor Yellow
    }
    
    Pop-Location
}

function Push-ProfileChanges {
    param([string]$message = "Update profile")
    
    if (-not $global:SyncConfig.enabled) {
        Write-Host "❌ Sync n'est pas initialisé" -ForegroundColor Red
        return
    }
    
    $profileDir = Split-Path $PROFILE
    $syncDir = Join-Path $profileDir ".sync"
    
    Write-Host ""
    Write-Host "📤 Push des changements..." -ForegroundColor Cyan
    
    Push-Location $syncDir
    
    git add .
    git commit -m $message
    git push origin $global:SyncConfig.branch 2>$null
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✅ Push complété" -ForegroundColor Green
    } else {
        Write-Host "⚠️  Pas de changements ou erreur" -ForegroundColor Yellow
    }
    
    Pop-Location
}

function Get-SyncStatus {
    if (-not $global:SyncConfig.enabled) {
        Write-Host "❌ Sync désactivé" -ForegroundColor Red
        return
    }
    
    Write-Host ""
    Write-Host "🔄 Status Sync:" -ForegroundColor Cyan
    Write-Host "   Repo: $($global:SyncConfig.repo)" -ForegroundColor Green
    Write-Host "   Branch: $($global:SyncConfig.branch)" -ForegroundColor Green
    Write-Host "   Enabled: true" -ForegroundColor Green
    
    if ($null -ne $global:SyncConfig.lastSync) {
        $elapsed = (Get-Date) - $global:SyncConfig.lastSync
        Write-Host "   Last sync: $($elapsed.TotalMinutes -as [int])m ago" -ForegroundColor Gray
    }
    
    Write-Host ""
}

Set-Alias -Name sync-init -Value Init-ProfileSync -Force
Set-Alias -Name sync-pull -Value Sync-ProfileChanges -Force
Set-Alias -Name sync-push -Value Push-ProfileChanges -Force
Set-Alias -Name sync-status -Value Get-SyncStatus -Force

Write-Host "✓ Profile sync module loaded" -ForegroundColor Green
