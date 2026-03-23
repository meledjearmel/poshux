# =========================
# 📊 DASHBOARD & MONITORING
# =========================

function Get-ProfileLoadMetrics {
    $endTime = Get-Date
    $elapsed = $endTime - $global:ProfileStartTime
    $ms = $elapsed.TotalMilliseconds
    
    return @{
        loadTime = $ms
        isWarning = $ms -gt 500
        isCritical = $ms -gt 1000
    }
}

function Show-Dashboard {
    Write-Host ""
    Write-Host "╔════════════════════════════════════════════════════════════╗" -ForegroundColor Cyan
    Write-Host "║               📊 POWERSH ELL PROFIL DASHBOARD             ║" -ForegroundColor Cyan
    Write-Host "╚════════════════════════════════════════════════════════════╝" -ForegroundColor Cyan
    Write-Host ""
    
    # Performance
    $metrics = Get-ProfileLoadMetrics
    $loadColor = if ($metrics.isCritical) { "Red" } elseif ($metrics.isWarning) { "Yellow" } else { "Green" }
    Write-Host "⏱️  PERFORMANCE" -ForegroundColor Yellow
    Write-Host "   Load time: $('{0:N0}' -f $metrics.loadTime)ms" -ForegroundColor $loadColor
    Write-Host ""
    
    # Stack
    Write-Host "📦 STACK ACTIF" -ForegroundColor Yellow
    Write-Host "   Stack: $($global:CurrentStack)" -ForegroundColor Green
    Write-Host "   Modules: $($global:LoadedModules -join ', ')" -ForegroundColor Gray
    Write-Host ""
    
    # Git
    if (Get-Command git -ErrorAction SilentlyContinue) {
        $branch = git rev-parse --abbrev-ref HEAD 2>$null
        $status = git status --porcelain 2>$null
        $changes = @($status) | Measure-Object | Select-Object -ExpandProperty Count
        
        Write-Host "🔧 GIT" -ForegroundColor Yellow
        Write-Host "   Branch: $branch" -ForegroundColor Green
        Write-Host "   Changes: $changes fichier(s)" -ForegroundColor Gray
        Write-Host ""
    }
    
    # Environments
    Write-Host "🌍 ENVIRONNEMENTS" -ForegroundColor Yellow
    
    $envItems = @(
        @{ name = "PHP"; cmd = "php"; format = "php -v | Select-Object -First 1" }
        @{ name = "Node"; cmd = "node"; format = "node --version" }
        @{ name = "Python"; cmd = "python"; format = "python --version" }
        @{ name = "Git"; cmd = "git"; format = "git --version" }
    )
    
    foreach ($item in $envItems) {
        if (Get-Command $item.cmd -ErrorAction SilentlyContinue) {
            $version = Invoke-Expression $item.format 2>$null
            Write-Host "   ✓ $($item.name): $version" -ForegroundColor Green
        } else {
            Write-Host "   ✗ $($item.name): not installed" -ForegroundColor Gray
        }
    }
    
    Write-Host ""
    
    # Theme
    $activeThemePath = if ($global:CurrentTheme) { $global:CurrentTheme } else { $env:OH_MY_POSH_CONFIG }
    $themeName = $activeThemePath -Split "/" | Select-Object -Last 1 | ForEach-Object { $_ -replace "\.omp\.json$", "" }
    Write-Host "🎨 THEME" -ForegroundColor Yellow
    Write-Host "   Current: $themeName" -ForegroundColor Green
    Write-Host ""
    
    # Quick commands
    Write-Host "⚡ QUICK COMMANDS" -ForegroundColor Yellow
    Write-Host "   fz [query]           - Fuzzy search commands" -ForegroundColor Gray
    Write-Host "   theme [name]         - Switch theme" -ForegroundColor Gray
    Write-Host "   stack [name]         - Switch stack" -ForegroundColor Gray
    Write-Host "   builder              - CLI command builder" -ForegroundColor Gray
    Write-Host "   download-theme [url] - Download theme from GitHub" -ForegroundColor Gray
    Write-Host ""
}

Set-Alias -Name dashboard -Value Show-Dashboard -Force

function Measure-Profile {
    $metrics = Get-ProfileLoadMetrics
    
    Write-Host ""
    if ($metrics.isCritical) {
        Write-Host "🔴 PROFIL TROP LENT" -ForegroundColor Red
        Write-Host "   Load time: $('{0:N0}' -f $metrics.loadTime)ms (> 1000ms)" -ForegroundColor Red
        Write-Host ""
        Write-Host "   Suggestions:" -ForegroundColor Yellow
        Write-Host "   - Vérifier les modules chargés" -ForegroundColor Gray
        Write-Host "   - Limiter les stacks activés" -ForegroundColor Gray
        Write-Host "   - Vérifier les outils externes" -ForegroundColor Gray
    } elseif ($metrics.isWarning) {
        Write-Host "🟡 PROFIL UN PEU LENT" -ForegroundColor Yellow
        Write-Host "   Load time: $('{0:N0}' -f $metrics.loadTime)ms (> 500ms)" -ForegroundColor Yellow
        Write-Host ""
        Write-Host "   À vérifier:" -ForegroundColor Gray
        Write-Host "   - Stacks chargés automatiquement" -ForegroundColor Gray
        Write-Host "   - Dépendances externes" -ForegroundColor Gray
    } else {
        Write-Host "🟢 PROFIL RAPIDE" -ForegroundColor Green
        Write-Host "   Load time: $('{0:N0}' -f $metrics.loadTime)ms" -ForegroundColor Green
    }
    
    Write-Host ""
}

Set-Alias -Name perf -Value Measure-Profile -Force

Write-Host "✓ Dashboard module loaded" -ForegroundColor Green
