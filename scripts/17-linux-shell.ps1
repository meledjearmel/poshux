# =========================
# 🐧 LINUX-LIKE SHELL LAYER
# =========================

function Show-LinuxShellHelp {
    Write-Host ""
    Write-Host "🐧 Linux shell layer (backed by winget)" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Usage:" -ForegroundColor Yellow
    Write-Host "  apt install <package>      -> winget install <package>" -ForegroundColor Gray
    Write-Host "  apt remove <package>       -> winget uninstall <package>" -ForegroundColor Gray
    Write-Host "  apt search <query>         -> winget search <query>" -ForegroundColor Gray
    Write-Host "  apt show <package>         -> winget show <package>" -ForegroundColor Gray
    Write-Host "  apt list                   -> winget list" -ForegroundColor Gray
    Write-Host "  apt update                 -> winget source update" -ForegroundColor Gray
    Write-Host "  apt upgrade [package]      -> winget upgrade [package|--all]" -ForegroundColor Gray
    Write-Host ""
    Write-Host "Alias équivalent: pkg <subcommand> ..." -ForegroundColor Green
    Write-Host ""
    Write-Host "Linux-like utils:" -ForegroundColor Yellow
    Write-Host "  which / grep / ps / psgrep / pkill   (si dispo)" -ForegroundColor Gray
    Write-Host "  df / free / uname / top              (si dispo)" -ForegroundColor Gray
    Write-Host "  ifconfig / ip / env / export / source (si dispo)" -ForegroundColor Gray
    Write-Host "  head / tail / wc / whoami / pwd      (si dispo)" -ForegroundColor Gray
    Write-Host "  clear / sleep / mkdirp / ln          (si dispo)" -ForegroundColor Gray
    Write-Host ""
}

function Invoke-LinuxPackageManager {
    param(
        [string]$ManagerName = "apt",
        [string[]]$Arguments = @()
    )

    if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
        Write-Host "❌ winget n'est pas disponible sur cette machine." -ForegroundColor Red
        Write-Host "   Installe App Installer (Microsoft Store) pour activer winget." -ForegroundColor Yellow
        return
    }

    if (-not $Arguments -or $Arguments.Count -eq 0) {
        Show-LinuxShellHelp
        return
    }

    $action = $Arguments[0].ToLowerInvariant()
    $rest = @()
    if ($Arguments.Count -gt 1) {
        $rest = $Arguments[1..($Arguments.Count - 1)]
    }

    switch ($action) {
        { $_ -in @("install", "i", "add") } {
            if ($rest.Count -eq 0) {
                Write-Host "Usage: $ManagerName install <package>" -ForegroundColor Yellow
                return
            }
            & winget install @rest
            return
        }

        { $_ -in @("remove", "rm", "uninstall", "purge") } {
            if ($rest.Count -eq 0) {
                Write-Host "Usage: $ManagerName remove <package>" -ForegroundColor Yellow
                return
            }
            & winget uninstall @rest
            return
        }

        { $_ -in @("search", "find") } {
            if ($rest.Count -eq 0) {
                Write-Host "Usage: $ManagerName search <query>" -ForegroundColor Yellow
                return
            }
            & winget search @rest
            return
        }

        { $_ -in @("show", "info") } {
            if ($rest.Count -eq 0) {
                Write-Host "Usage: $ManagerName show <package>" -ForegroundColor Yellow
                return
            }
            & winget show @rest
            return
        }

        "list" {
            & winget list @rest
            return
        }

        "update" {
            & winget source update
            return
        }

        { $_ -in @("upgrade", "up") } {
            if ($rest.Count -eq 0) {
                & winget upgrade --all
            } else {
                & winget upgrade @rest
            }
            return
        }

        { $_ -in @("help", "-h", "--help") } {
            Show-LinuxShellHelp
            return
        }

        default {
            # Fallback: passthrough direct to winget for advanced usage.
            & winget @Arguments
            return
        }
    }
}

function apt {
    param(
        [Parameter(ValueFromRemainingArguments = $true)]
        [string[]]$Args
    )
    Invoke-LinuxPackageManager -ManagerName "apt" -Arguments $Args
}

function pkg {
    param(
        [Parameter(ValueFromRemainingArguments = $true)]
        [string[]]$Args
    )
    Invoke-LinuxPackageManager -ManagerName "pkg" -Arguments $Args
}

function which {
    param([string]$CommandName)

    if ([string]::IsNullOrWhiteSpace($CommandName)) {
        Write-Host "Usage: which <commande>" -ForegroundColor Yellow
        return
    }

    $resolved = Get-Command $CommandName -ErrorAction SilentlyContinue
    if (-not $resolved) {
        Write-Host "❌ '$CommandName' introuvable" -ForegroundColor Red
        return
    }

    $resolved | ForEach-Object {
        Write-Host "$($_.Name) => $($_.Source)" -ForegroundColor Green
    }
}

function grep {
    param(
        [string]$Pattern,
        [string]$Path = "."
    )

    if ([string]::IsNullOrWhiteSpace($Pattern)) {
        Write-Host "Usage: grep <pattern> [path]" -ForegroundColor Yellow
        return
    }

    Select-String -Pattern $Pattern -Path $Path -SimpleMatch
}

function ps {
    param(
        [string]$Name,
        [int]$Top = 20
    )

    $processes = if ($Name) {
        Get-Process -Name "*$Name*" -ErrorAction SilentlyContinue
    } else {
        Get-Process | Sort-Object -Property CPU -Descending | Select-Object -First $Top
    }

    if (-not $processes) {
        Write-Host "Aucun processus trouvé." -ForegroundColor Yellow
        return
    }

    $processes | Select-Object Id, ProcessName, CPU, WorkingSet, StartTime
}

function psgrep {
    param([string]$Name)

    if ([string]::IsNullOrWhiteSpace($Name)) {
        Write-Host "Usage: psgrep <nom>" -ForegroundColor Yellow
        return
    }

    Get-Process -Name "*$Name*" -ErrorAction SilentlyContinue | Select-Object Id, ProcessName, CPU, WorkingSet
}

function pkill {
    param(
        [string]$Name,
        [switch]$Force
    )

    if ([string]::IsNullOrWhiteSpace($Name)) {
        Write-Host "Usage: pkill <nom-process>" -ForegroundColor Yellow
        return
    }

    $targets = Get-Process -Name "*$Name*" -ErrorAction SilentlyContinue
    if (-not $targets) {
        Write-Host "Aucun processus correspondant à '$Name'." -ForegroundColor Yellow
        return
    }

    $targets | Stop-Process -Force:$Force
    Write-Host "✓ Processus stoppés: $($targets.Count)" -ForegroundColor Green
}

function df {
    Get-PSDrive -PSProvider FileSystem | Select-Object Name,
        @{Name = "UsedGB"; Expression = { [Math]::Round(($_.Used / 1GB), 2) } },
        @{Name = "FreeGB"; Expression = { [Math]::Round(($_.Free / 1GB), 2) } },
        @{Name = "TotalGB"; Expression = { [Math]::Round((($_.Used + $_.Free) / 1GB), 2) } }
}

function free {
    $os = Get-CimInstance -ClassName Win32_OperatingSystem
    $total = [Math]::Round(($os.TotalVisibleMemorySize / 1MB), 2)
    $freeMem = [Math]::Round(($os.FreePhysicalMemory / 1MB), 2)
    $used = [Math]::Round(($total - $freeMem), 2)

    [PSCustomObject]@{
        TotalGB = $total
        UsedGB  = $used
        FreeGB  = $freeMem
    }
}

function uname {
    param([string]$Option = "")

    $os = Get-CimInstance -ClassName Win32_OperatingSystem
    $arch = $env:PROCESSOR_ARCHITECTURE

    switch ($Option) {
        "-a" { "$($os.Caption) $($os.Version) $arch"; return }
        "-r" { "$($os.Version)"; return }
        "-m" { "$arch"; return }
        default { "Windows_NT" }
    }
}

function top {
    param([int]$Top = 15)
    Get-Process | Sort-Object -Property CPU -Descending | Select-Object -First $Top Id, ProcessName, CPU, WorkingSet
}

function ifconfig {
    Get-NetIPAddress -AddressFamily IPv4 -ErrorAction SilentlyContinue |
        Where-Object { $_.IPAddress -ne "127.0.0.1" } |
        Select-Object InterfaceAlias, IPAddress, PrefixLength
}

function ip {
    param(
        [Parameter(ValueFromRemainingArguments = $true)]
        [string[]]$Args
    )

    $action = if ($Args.Count -gt 0) { $Args[0].ToLowerInvariant() } else { "addr" }
    switch ($action) {
        "addr" { ifconfig; return }
        "route" {
            Get-NetRoute -AddressFamily IPv4 -ErrorAction SilentlyContinue |
                Select-Object DestinationPrefix, NextHop, InterfaceAlias, RouteMetric
            return
        }
        default {
            Write-Host "Usage: ip addr | ip route" -ForegroundColor Yellow
            return
        }
    }
}

function env {
    Get-ChildItem Env: | Sort-Object Name
}

function export {
    param([string]$Assignment)

    if ([string]::IsNullOrWhiteSpace($Assignment) -or -not ($Assignment -match "=")) {
        Write-Host "Usage: export KEY=VALUE" -ForegroundColor Yellow
        return
    }

    $parts = $Assignment -split "=", 2
    $name = $parts[0]
    $value = $parts[1]

    Set-Item -Path ("Env:{0}" -f $name) -Value $value
    Write-Host "✓ Variable exportée: $name" -ForegroundColor Green
}

function source {
    param([string]$ScriptPath)

    if ([string]::IsNullOrWhiteSpace($ScriptPath)) {
        Write-Host "Usage: source <script.ps1>" -ForegroundColor Yellow
        return
    }

    if (-not (Test-Path $ScriptPath)) {
        Write-Host "❌ Fichier introuvable: $ScriptPath" -ForegroundColor Red
        return
    }

    . $ScriptPath
}

function head {
    param(
        [string]$Path,
        [int]$Lines = 10
    )

    if ([string]::IsNullOrWhiteSpace($Path)) {
        Write-Host "Usage: head <fichier> [lignes]" -ForegroundColor Yellow
        return
    }

    if (-not (Test-Path $Path)) {
        Write-Host "❌ Fichier introuvable: $Path" -ForegroundColor Red
        return
    }

    Get-Content -Path $Path -TotalCount $Lines
}

function tail {
    param(
        [string]$Path,
        [int]$Lines = 10,
        [switch]$f
    )

    if ([string]::IsNullOrWhiteSpace($Path)) {
        Write-Host "Usage: tail <fichier> [-Lines 10] [-f]" -ForegroundColor Yellow
        return
    }

    if (-not (Test-Path $Path)) {
        Write-Host "❌ Fichier introuvable: $Path" -ForegroundColor Red
        return
    }

    if ($f) {
        Get-Content -Path $Path -Tail $Lines -Wait
    } else {
        Get-Content -Path $Path -Tail $Lines
    }
}

function wc {
    param([string]$Path)

    if ([string]::IsNullOrWhiteSpace($Path)) {
        Write-Host "Usage: wc <fichier>" -ForegroundColor Yellow
        return
    }

    if (-not (Test-Path $Path)) {
        Write-Host "❌ Fichier introuvable: $Path" -ForegroundColor Red
        return
    }

    $content = Get-Content -Path $Path -Raw
    $lines = (Get-Content -Path $Path).Count
    $words = ([regex]::Matches($content, "\S+")).Count
    $chars = $content.Length
    $bytes = (Get-Item $Path).Length

    [PSCustomObject]@{
        Lines = $lines
        Words = $words
        Chars = $chars
        Bytes = $bytes
        File  = $Path
    }
}

function whoami {
    $id = [System.Security.Principal.WindowsIdentity]::GetCurrent()
    if ($id -and $id.Name) {
        $id.Name
    } else {
        & "$env:SystemRoot\System32\whoami.exe"
    }
}


function ln {
    param(
        [string]$Source,
        [string]$Target,
        [switch]$s,
        [switch]$f
    )

    if ([string]::IsNullOrWhiteSpace($Source) -or [string]::IsNullOrWhiteSpace($Target)) {
        Write-Host "Usage: ln [-s] <source> <target>" -ForegroundColor Yellow
        return
    }

    if (-not (Test-Path $Source)) {
        Write-Host "❌ Source introuvable: $Source" -ForegroundColor Red
        return
    }

    if ((Test-Path $Target) -and -not $f) {
        Write-Host "❌ Target existe déjà: $Target (utilise -f pour forcer)" -ForegroundColor Red
        return
    }

    if ((Test-Path $Target) -and $f) {
        Remove-Item $Target -Force -Recurse -ErrorAction SilentlyContinue
    }

    $itemType = if ($s) { "SymbolicLink" } else { "HardLink" }

    try {
        New-Item -ItemType $itemType -Path $Target -Value $Source -Force | Out-Null
        Write-Host "✓ Lien créé ($itemType): $Target -> $Source" -ForegroundColor Green
    } catch {
        Write-Host "❌ Impossible de créer le lien: $($_.Exception.Message)" -ForegroundColor Red
    }
}


# Snapshot des commandes existantes pour éviter la surcharge et les faux "CommandNotFound".
$script:LinuxExistingCommands = @{}
Get-Command -ErrorAction SilentlyContinue | ForEach-Object {
    $script:LinuxExistingCommands[$_.Name.ToLowerInvariant()] = $true
}

if ($global:AvailableCommands) {
    $global:AvailableCommands["apt"] = @{
        desc  = "APT-like wrapper vers winget"
        usage = "apt install|remove|search|show|list|update|upgrade"
    }
    $global:AvailableCommands["pkg"] = @{
        desc  = "Alias package manager Linux-like"
        usage = "pkg <mêmes sous-commandes que apt>"
    }
}

Write-Host "✓ Linux shell layer loaded (apt/pkg -> winget)" -ForegroundColor Green
