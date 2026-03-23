# =========================
#  Global Variables
# =========================
function Get-ConsoleConfigPath {
    $profileRoot = Split-Path -Parent $PSScriptRoot
    return Join-Path $profileRoot "config\console.json"
}

function Get-ConsoleConfig {
    $configPath = Get-ConsoleConfigPath
    $configDir = Split-Path -Parent $configPath

    if (-not (Test-Path $configDir)) {
        New-Item -ItemType Directory -Path $configDir -Force | Out-Null
    }

    if (-not (Test-Path $configPath)) {
        "{}" | Set-Content -Path $configPath -Encoding UTF8
    }

    try {
        $rawContent = Get-Content -Path $configPath -Raw -ErrorAction Stop
        if ([string]::IsNullOrWhiteSpace($rawContent)) {
            return @{}
        }

        $parsed = $rawContent | ConvertFrom-Json -ErrorAction Stop
        $config = @{}
        if ($parsed) {
            foreach ($property in $parsed.PSObject.Properties) {
                $config[$property.Name] = $property.Value
            }
        }

        return $config
    } catch {
        return @{}
    }
}

function Set-ConsoleConfigValue {
    param(
        [Parameter(Mandatory = $true)][string]$Key,
        [Parameter(Mandatory = $true)]$Value
    )

    $configPath = Get-ConsoleConfigPath
    $config = Get-ConsoleConfig
    $config[$Key] = $Value
    $config | ConvertTo-Json -Depth 20 | Set-Content -Path $configPath -Encoding UTF8
}

function Get-ConsoleConfigValue {
    param(
        [Parameter(Mandatory = $true)][string]$Key,
        $DefaultValue = $null
    )

    $config = Get-ConsoleConfig
    if ($config.ContainsKey($Key)) {
        return $config[$Key]
    }

    return $DefaultValue
}

# =========================
# 🎨 UI / Prompt
# =========================

# Vérification oh-my-posh
if (-not (Get-Command oh-my-posh -ErrorAction SilentlyContinue)) {
    Write-Host ""
    Write-Host "⚠️  oh-my-posh n'est pas installé" -ForegroundColor Yellow
    Write-Host "   Pour installer oh-my-posh avec le thème:" -ForegroundColor Gray
    Write-Host ""
    Write-Host "   winget install JanDeDobbeleer.OhMyPosh" -ForegroundColor Cyan
    Write-Host ""
} else {
    $savedTheme = Get-ConsoleConfigValue -Key "CurrentTheme" -DefaultValue ""
    $legacyTheme = [Environment]::GetEnvironmentVariable("CurrentTheme", "User")

    if ([string]::IsNullOrWhiteSpace($savedTheme) -and -not [string]::IsNullOrWhiteSpace($legacyTheme)) {
        $savedTheme = $legacyTheme
        Set-ConsoleConfigValue -Key "CurrentTheme" -Value $savedTheme
    }

    if ([string]::IsNullOrWhiteSpace($savedTheme) -or -not (Test-Path $savedTheme)) {
        $savedTheme = if (Test-Path "$HOME\OneDrive\Documents\PowerShell\poshux\themes\1_shell.omp.json") {
            "$HOME\OneDrive\Documents\PowerShell\poshux\themes\1_shell.omp.json"
        } else {
            "$HOME\Documents\PowerShell\poshux\themes\1_shell.omp.json"
        }
        Set-ConsoleConfigValue -Key "CurrentTheme" -Value $savedTheme
    }

    $global:CurrentTheme = $savedTheme
    
    $env:OH_MY_POSH_CONFIG = $global:CurrentTheme
    oh-my-posh init pwsh --config $global:CurrentTheme | Invoke-Expression
}

# Zoxide (optionnel)
if (Get-Command zoxide -ErrorAction SilentlyContinue) {
    Invoke-Expression (& { (zoxide init powershell | Out-String) })
}

# Terminal-Icons
if (Get-Module -ListAvailable -Name Terminal-Icons) {
    Import-Module Terminal-Icons -ErrorAction SilentlyContinue
} else {
    Write-Host ""
    Write-Host "⚠️  Module Terminal-Icons n'est pas installé" -ForegroundColor Yellow
    Write-Host "   Pour installer Terminal-Icons:" -ForegroundColor Gray
    Write-Host ""
    Write-Host "   Install-Module -Name Terminal-Icons -Repository PSGallery -Force" -ForegroundColor Cyan
    Write-Host ""
}

# =========================
# 🧠 PSReadLine Core
# =========================
Import-Module PSReadLine -ErrorAction SilentlyContinue

function Test-PredictionSupport {
    try {
        if ([Console]::IsOutputRedirected -or [Console]::IsInputRedirected) {
            return $false
        }
        if ($Host.UI -and $Host.UI.PSObject.Properties.Name -contains "SupportsVirtualTerminal" -and -not $Host.UI.SupportsVirtualTerminal) {
            return $false
        }
        return $true
    } catch {
        return $false
    }
}

if (Test-PredictionSupport) {
    Set-PSReadLineOption -PredictionSource History
    Set-PSReadLineOption -PredictionViewStyle ListView
}

Set-PSReadLineOption -EditMode Windows

# Historique amélioré
Set-PSReadLineOption -HistorySearchCursorMovesToEnd
Set-PSReadLineKeyHandler -Key UpArrow -Function HistorySearchBackward
Set-PSReadLineKeyHandler -Key DownArrow -Function HistorySearchForward

# =========================
# ⚡ AUTOCOMPLETE INTELLIGENT
# =========================

Set-PSReadLineKeyHandler -Key RightArrow -ScriptBlock {
    param($key, $arg)

    $line = $null
    $cursor = $null
    [Microsoft.PowerShell.PSConsoleReadLine]::GetBufferState([ref]$line, [ref]$cursor)

    if ($cursor -eq $line.Length) {
        [Microsoft.PowerShell.PSConsoleReadLine]::AcceptNextSuggestionWord()
    } else {
        [Microsoft.PowerShell.PSConsoleReadLine]::ForwardChar($key, $arg)
    }
}

# =========================
# 🔍 HISTORIQUE VISUEL (F7)
# =========================
Set-PSReadLineKeyHandler -Key F7 -ScriptBlock {
    $history = Get-History | Sort-Object Id -Descending
    $command = $history | Out-GridView -Title "Historique PowerShell" -PassThru

    if ($command) {
        [Microsoft.PowerShell.PSConsoleReadLine]::Replace(0, $command.CommandLine.Length, $command.CommandLine)
    }
}

# =========================
# 🧠 SMART QUOTES
# =========================
Set-PSReadLineKeyHandler -Key '"' -ScriptBlock {
    param($key, $arg)

    [Microsoft.PowerShell.PSConsoleReadLine]::Insert('"')
    [Microsoft.PowerShell.PSConsoleReadLine]::Insert('"')
    [Microsoft.PowerShell.PSConsoleReadLine]::BackwardChar($key, $arg)
}

# =========================
# 🔁 TOGGLE QUOTES (Alt+')
# =========================
Set-PSReadLineKeyHandler -Chord "Alt+'" -ScriptBlock {
    param($key, $arg)

    $line = $null
    $cursor = $null
    [Microsoft.PowerShell.PSConsoleReadLine]::GetBufferState([ref]$line, [ref]$cursor)

    if ($line -match '^".*"$') {
        $new = "'" + $line.Trim('"') + "'"
    } elseif ($line -match "^'.*'$") {
        $new = $line.Trim("'")
    } else {
        $new = '"' + $line + '"'
    }

    [Microsoft.PowerShell.PSConsoleReadLine]::Replace(0, $line.Length, $new)
}

# =========================
# 📁 BOOKMARK DOSSIERS
# =========================
$global:PSBookmarks = @{}

Set-PSReadLineKeyHandler -Chord "Ctrl+j,Ctrl+s" -ScriptBlock {
    $name = Read-Host "Nom du bookmark"
    $global:PSBookmarks[$name] = (Get-Location).Path
}

Set-PSReadLineKeyHandler -Chord "Ctrl+j,Ctrl+j" -ScriptBlock {
    $name = $global:PSBookmarks.Keys | Out-GridView -PassThru
    if ($name) {
        Set-Location $global:PSBookmarks[$name]
    }
}

# =========================
# 🔧 EXPAND ALIAS (Alt+%)
# =========================
Set-PSReadLineKeyHandler -Chord "Alt+%" -ScriptBlock {
    param($key, $arg)

    $line = $null
    $cursor = $null
    [Microsoft.PowerShell.PSConsoleReadLine]::GetBufferState([ref]$line, [ref]$cursor)

    $expanded = (Invoke-Expression "echo $line")
    [Microsoft.PowerShell.PSConsoleReadLine]::Replace(0, $line.Length, $expanded)
}