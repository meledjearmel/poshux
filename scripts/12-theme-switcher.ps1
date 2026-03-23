# =========================
# 🎨 THEME SWITCHER & MANAGER
# =========================

function Get-AvailableThemes {
    $themePath = Get-ThemePath
    $themes = @()
    
    if (Test-Path $themePath) {
        Get-ChildItem $themePath -Filter "*.omp.json" | ForEach-Object {
            $themeName = $_.BaseName -replace "\.omp$", ""
            $themes += @{
                name = $themeName
                path = $_.FullName
            }
        }
    }
    
    return $themes | Sort-Object name
}

function Show-Themes {
    $themes = Get-AvailableThemes
    
    Write-Host ""
    Write-Host "🎨 Thèmes disponibles:" -ForegroundColor Cyan
    Write-Host ""
    
    $currentTheme = if ($global:CurrentTheme) {
        Split-Path $global:CurrentTheme -Leaf | ForEach-Object { $_ -replace "\.omp\.json$", "" }
    } else {
        $configPath = if ($env:OH_MY_POSH_CONFIG) { $env:OH_MY_POSH_CONFIG } else { "" }
        $configPath -Split "/" | Select-Object -Last 1 | ForEach-Object { $_ -replace "\.omp\.json$", "" }
    }
    
    for ($i = 0; $i -lt $themes.Count; $i++) {
        $mark = if ($themes[$i].name -eq $currentTheme) { "✓" } else { " " }
        Write-Host "  [$mark] $($i + 1). $($themes[$i].name)" -ForegroundColor Green
    }
    
    Write-Host ""
}

function Switch-Theme {
    param([string]$themeName)
    
    if ([string]::IsNullOrWhiteSpace($themeName)) {
        Show-Themes
        $choice = Read-Host "Sélectionner un thème (numéro)"
        
        $themes = Get-AvailableThemes
        if ($choice -match '^\d+$' -and [int]$choice -ge 1 -and [int]$choice -le $themes.Count) {
            $themeName = $themes[[int]$choice - 1].name
        } else {
            Write-Host "❌ Choix invalide" -ForegroundColor Red
            return
        }
    }
    
    $themes = Get-AvailableThemes
    $theme = $themes | Where-Object { $_.name -eq $themeName }
    
    if (-not $theme) {
        Write-Host "❌ Thème '$themeName' non trouvé" -ForegroundColor Red
        Show-Themes
        return
    }
    
    $global:CurrentTheme = $theme.path
    $env:OH_MY_POSH_CONFIG = $theme.path

    if (Get-Command Set-ConsoleConfigValue -ErrorAction SilentlyContinue) {
        Set-ConsoleConfigValue -Key "CurrentTheme" -Value $theme.path
    }
    
    Write-Host ""
    Write-Host "🎨 Thème changé en: $themeName" -ForegroundColor Green
    Write-Host "🔄 Recharger le profil pour appliquer..." -ForegroundColor Yellow
    Write-Host ""
}

Set-Alias -Name theme -Value Switch-Theme -Force

function Save-Theme {
    param([string]$url, [string]$themeName)
    
    if ([string]::IsNullOrWhiteSpace($url)) {
        Write-Host "Usage: download-theme https://raw.githubusercontent.com/.../theme.omp.json" -ForegroundColor Yellow
        return
    }
    
    if ([string]::IsNullOrWhiteSpace($themeName)) {
        # Extraire le nom du fichier depuis l'URL
        $themeName = $url -Split "/" | Select-Object -Last 1 | ForEach-Object { $_ -replace "\.omp\.json$", "" }
    }
    
    $themePath = Get-ThemePath
    $filePath = Join-Path $themePath "$themeName.omp.json"
    
    try {
        Write-Host ""
        Write-Host "📥 Téléchargement du thème: $themeName..." -ForegroundColor Cyan
        
        # Télécharger le thème
        $response = Invoke-WebRequest -Uri $url -UseBasicParsing
        $content = $response.Content
        
        # Valider que c'est du JSON valide
        try {
            $content | ConvertFrom-Json | Out-Null
            Write-Host "✅ JSON valide détecté" -ForegroundColor Green
        }
        catch {
            Write-Host "❌ Le contenu téléchargé n'est pas du JSON valide" -ForegroundColor Red
            Write-Host "Contenu reçu (aperçu): $($content.Substring(0, [Math]::Min(200, $content.Length)))..." -ForegroundColor Yellow
            return
        }
        
        # Sauvegarder le fichier
        $content | Set-Content -Path $filePath -Encoding UTF8 -Force
        
        Write-Host "✅ Thème téléchargé et sauvegardé: $filePath" -ForegroundColor Green
        Write-Host ""
        Write-Host "💡 Pour appliquer le thème:" -ForegroundColor Yellow
        Write-Host "   theme $themeName" -ForegroundColor Gray
        Write-Host "   reload-profile" -ForegroundColor Gray
        Write-Host ""
    }
    catch {
        Write-Host "❌ Erreur lors du téléchargement: $($_.Exception.Message)" -ForegroundColor Red
    }
}

Set-Alias -Name download-theme -Value Save-Theme -Force

Write-Host "✓ Theme switcher module loaded" -ForegroundColor Green
