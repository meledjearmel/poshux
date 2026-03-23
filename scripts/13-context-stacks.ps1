# =========================
# 📦 CONTEXT STACKS & LOADERS
# =========================

# Define stacks
$global:StackDefinitions = @{
    "web" = @{
        desc = "Vue/Nuxt/Next.js stack"
        modules = @("npm-node", "git")
        commands = @("npm", "nuxt", "nest", "next", "dev-status")
    }
    "laravel" = @{
        desc = "Laravel + PHP + Composer stack"
        modules = @("laravel", "composer", "git")
        commands = @("art", "ci", "serve")
    }
    "python" = @{
        desc = "Python + venv stack"
        modules = @("git")
        commands = @("py", "python", "pip")
    }
    "fullstack" = @{
        desc = "Web + Laravel + Python"
        modules = @("npm-node", "laravel", "composer", "git")
        commands = @()
    }
    "network" = @{
        desc = "Outils réseau et diagnostic"
        modules = @("network", "git")
        commands = @()
    }
    "reactnative" = @{
        desc = "React Native + Expo"
        modules = @("react-native", "npm-node", "git")
        commands = @()
    }
}

function Get-CurrentStack {
    return $global:CurrentStack
}

function Set-Stack {
    param([string]$stackName, [switch]$Silent)
    
    if ([string]::IsNullOrWhiteSpace($stackName)) {
        Show-Stacks
        return
    }

    $stackName = $stackName.Trim()
    if ($stackName -eq "pentest") {
        $stackName = "network"
    }
    
    if (-not $global:StackDefinitions.ContainsKey($stackName)) {
        if (-not $Silent) {
            Write-Host "❌ Stack '$stackName' non trouvée" -ForegroundColor Red
            Show-Stacks
        }
        return
    }
    
    $stack = $global:StackDefinitions[$stackName]
    
    if (-not $Silent) {
        Write-Host ""
        Write-Host "📦 Activation de la stack: $stackName" -ForegroundColor Cyan
        Write-Host "   $($stack.desc)" -ForegroundColor Gray
        Write-Host ""
    }
    
    $global:CurrentStack = $stackName
    $global:LoadedModules = $stack.modules
    
    if (-not $Silent) {
        Write-Host "✅ Stack changée en: $stackName" -ForegroundColor Green
        Write-Host ""
    }
}

function Show-Stacks {
    Write-Host ""
    Write-Host "📦 Stacks disponibles:" -ForegroundColor Cyan
    Write-Host ""
    
    $i = 1
    foreach ($name in $global:StackDefinitions.Keys | Sort-Object) {
        $stack = $global:StackDefinitions[$name]
        $mark = if ($name -eq $global:CurrentStack) { "✓" } else { " " }
        Write-Host "  [$mark] $i. $name" -NoNewline -ForegroundColor Green
        Write-Host " - $($stack.desc)" -ForegroundColor Gray
        $i++
    }
    
    Write-Host ""
}

Set-Alias -Name stack -Value Set-Stack -Force
Set-Alias -Name stacks -Value Show-Stacks -Force

# Detect project type and auto-load stack
function Test-ProjectStack {
    # Cache results for 5 seconds
    if ($null -ne $global:LastProjectCheck -and ((Get-Date) - $global:LastProjectCheck).TotalSeconds -lt 5) {
        return $global:CachedStack
    }
    
    $global:LastProjectCheck = Get-Date
    
    $indicators = @{
        "laravel"      = @("artisan", "composer.json", "app/Http/Kernel.php")
        "web"          = @("package.json", "nuxt.config.ts", "nuxt.config.js", "next.config.js", "vite.config.ts")
        "reactnative"  = @("app.json", "react-native.config.js")
        "python"       = @("requirements.txt", "pyproject.toml", "setup.py", ".venv")
    }
    
    foreach ($stack in $indicators.Keys) {
        foreach ($indicator in $indicators[$stack]) {
            if (Test-Path $indicator) {
                $global:CachedStack = $stack
                return $stack
            }
        }
    }
    
    $global:CachedStack = "default"
    return "default"
}

function Update-StackOnLocation {
    # Silencieuse, ne change de stack que si vraiment nécessaire
    $detected = Test-ProjectStack
    
    if ($detected -ne "default" -and $detected -ne $global:CurrentStack) {
        # Mode silencieux - juste un petit message
        Write-Host "📦 $detected" -ForegroundColor DarkYellow -NoNewline
        Write-Host " " -NoNewline
        Set-Stack $detected -Silent
    }
}

$global:LastProjectCheck = $null
$global:CachedStack = "default"

# Hook pour location changes - DÉACTIVÉ au démarrage pour performance
# Activé après le chargement du profil
$global:AutoStackDetectionEnabled = $false

function Enable-AutoStackDetection {
    $global:AutoStackDetectionEnabled = $true
    Write-Host "✓ Auto-stack detection enabled" -ForegroundColor Green
}

$OriginalLocationChangedAction = $ExecutionContext.InvokeCommand.LocationChangedAction
$ExecutionContext.InvokeCommand.LocationChangedAction = {
    param($source, $e)
    
    if ($global:AutoStackDetectionEnabled) {
        Update-StackOnLocation
    }
    
    if ($null -ne $OriginalLocationChangedAction) {
        $OriginalLocationChangedAction.Invoke($source, $e)
    }
}

Write-Host "✓ Context stacks module loaded" -ForegroundColor Green
