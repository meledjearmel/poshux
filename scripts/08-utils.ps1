# =========================
# 🛠 UTILS & HELPERS
# =========================

function find-recent {
    param([int]$count = 20)
    
    Write-Host "⏰ Fichiers récemment modifiés:" -ForegroundColor Cyan
    Get-ChildItem -Recurse -File -ErrorAction SilentlyContinue | 
        Sort-Object -Property LastWriteTime -Descending | 
        Select-Object -First $count | 
        ForEach-Object {
            Write-Host "  $(resolve-path -Relative $_.FullName)" -ForegroundColor Green
            Write-Host "    Modifié: $($_.LastWriteTime)" -ForegroundColor Gray
        }
}

# =========================
# 📄 FILE MANAGEMENT
# =========================

function touch {
    param([string]$file)
    
    if (-not $file) {
        Write-Host "Usage: touch [filename]" -ForegroundColor Yellow
        return
    }
    
    New-Item $file -ItemType File -Force | Out-Null
    Write-Host "✓ Fichier créé: $file" -ForegroundColor Green
}

function mkdir-open {
    param([string]$path)
    
    if (-not $path) {
        Write-Host "Usage: mkdir-open [path]" -ForegroundColor Yellow
        return
    }
    
    New-Item -ItemType Directory -Path $path -Force | Out-Null
    Set-Location $path
    Write-Host "📂 Dossier créé et ouvert: $path" -ForegroundColor Green
}

function copy-path {
    param([string]$path = ".")
    
    $fullPath = (Get-Item $path).FullName
    $fullPath | Set-Clipboard
    Write-Host "✓ Chemin copié: $fullPath" -ForegroundColor Green
}

function open-path {
    param([string]$path = ".")
    
    explorer.exe $path
}

# =========================
# 📊 PROJECT STATUS
# =========================

function dev-status {
    Write-Host ""
    Write-Host "════════════════════════════════════════════════════════════" -ForegroundColor Cyan
    Write-Host "                  📊 STATUS DU PROJET" -ForegroundColor Cyan
    Write-Host "════════════════════════════════════════════════════════════" -ForegroundColor Cyan
    Write-Host ""
    
    # Package.json
    if (Test-Path "package.json") {
        $pkg = Get-Content package.json | ConvertFrom-Json
        Write-Host "📦 Node/NPM:" -ForegroundColor Yellow
        Write-Host "   ├─ Project: $($pkg.name)" -ForegroundColor White
        Write-Host "   ├─ Version: $($pkg.version)" -ForegroundColor White
        $depCount = ($pkg.dependencies | Get-Member -MemberType NoteProperty | Measure-Object).Count
        $devDepCount = ($pkg.devDependencies | Get-Member -MemberType NoteProperty | Measure-Object).Count
        Write-Host "   └─ Dependencies: $depCount prod + $devDepCount dev" -ForegroundColor White
        Write-Host ""
    }
    
    # Composer.json
    if (Test-Path "composer.json") {
        $composer = Get-Content composer.json | ConvertFrom-Json
        Write-Host "🐘 PHP/Composer:" -ForegroundColor Yellow
        Write-Host "   ├─ Project: $($composer.name)" -ForegroundColor White
        Write-Host "   ├─ Version: $($composer.version)" -ForegroundColor White
        $depCount = ($composer.require | Get-Member -MemberType NoteProperty | Measure-Object).Count
        $devDepCount = ($composer."require-dev" | Get-Member -MemberType NoteProperty | Measure-Object).Count
        Write-Host "   └─ Dependencies: $depCount prod + $devDepCount dev" -ForegroundColor White
        Write-Host ""
    }
    
    # Git
    $gitBranch = git rev-parse --abbrev-ref HEAD 2>$null
    if ($LASTEXITCODE -eq 0) {
        Write-Host "🔧 Git:" -ForegroundColor Yellow
        Write-Host "   ├─ Branch: $gitBranch" -ForegroundColor Green
        $lastCommit = git log -1 --format="%h - %s (%ar)" 2>$null
        Write-Host "   ├─ Last: $lastCommit" -ForegroundColor Gray
        $uncommitted = git status --porcelain | Measure-Object | Select-Object -Expand Count
        Write-Host "   └─ Uncommitted: $uncommitted file(s)" -ForegroundColor Gray
        Write-Host ""
    }
    
    # Framework Detection
    Write-Host "🎯 Frameworks détectés:" -ForegroundColor Yellow
    if (Test-Path "app.json") { Write-Host "   ✓ Expo/React Native" -ForegroundColor Green }
    if (Test-Path "Dockerfile") { Write-Host "   ✓ Docker" -ForegroundColor Green }
    if (Test-Path ".env") { Write-Host "   ✓ Environment config" -ForegroundColor Green }
    if (Test-Path "vite.config.js" -o (Test-Path "vite.config.ts")) { Write-Host "   ✓ Vite" -ForegroundColor Green }
    
    # Directories
    Write-Host ""
    Write-Host "📁 Dossiers:" -ForegroundColor Yellow
    if (Test-Path "node_modules") { Write-Host "   ✓ node_modules" -ForegroundColor Green }
    else { Write-Host "   ✗ node_modules (manquant)" -ForegroundColor Yellow }
    
    if (Test-Path "vendor") { Write-Host "   ✓ vendor" -ForegroundColor Green }
    else { Write-Host "   ✗ vendor (manquant)" -ForegroundColor Yellow }
    
    if (Test-Path ".git") { Write-Host "   ✓ .git" -ForegroundColor Green }
    
    Write-Host ""
}

# =========================
# 🧹 CLEANUP
# =========================

function cleanup {
    param([switch]$force)

    Write-Host ""
    Write-Host "🧹 Nettoyage complet en cours..." -ForegroundColor Yellow
    Write-Host ""

    if (-not $force) {
        $confirm = Read-Host "Confirmer le cleanup complet ? (oui/non)"
        if ($confirm -notin @("oui", "o", "yes", "y")) {
            Write-Host "❌ Annulé" -ForegroundColor Red
            return
        }
    }
    
    $items = @(
        @{ path = "node_modules"; name = "📦 node_modules" },
        @{ path = "package-lock.json"; name = "📄 package-lock.json" },
        @{ path = "vendor"; name = "🐘 vendor" },
        @{ path = "composer.lock"; name = "📄 composer.lock" },
        @{ path = ".DS_Store"; name = "🍎 .DS_Store" },
        @{ path = "Thumbs.db"; name = "🖼️ Thumbs.db" }
    )
    
    $items | ForEach-Object {
        if (Test-Path $_.path) {
            Write-Host "   Suppression de $($_.name)..." -ForegroundColor Gray
            Remove-Item $_.path -Recurse -Force -ErrorAction SilentlyContinue
            Write-Host "   ✓ Supprimé" -ForegroundColor Green
        }
    }
    
    Write-Host ""
    Write-Host "📥 Réinstallation des dépendances..." -ForegroundColor Cyan
    
    if (Test-Path "composer.json") {
        Write-Host "   Composer install..." -ForegroundColor Gray
        composer install 2>&1 | Out-Null
        Write-Host "   ✓ Composer réinstallé" -ForegroundColor Green
    }
    
    if (Test-Path "package.json") {
        Write-Host "   npm install..." -ForegroundColor Gray
        npm install 2>&1 | Out-Null
        Write-Host "   ✓ NPM réinstallé" -ForegroundColor Green
    }
    
    Write-Host ""
    Write-Host "✅ Cleanup terminé!" -ForegroundColor Green
    Write-Host ""
}

function cleanup-dry-run {
    Write-Host "🔍 Simulation de cleanup:" -ForegroundColor Yellow
    Write-Host ""
    
    $items = @("node_modules", "vendor", "package-lock.json", "composer.lock", ".DS_Store", "Thumbs.db")
    
    $items | ForEach-Object {
        if (Test-Path $_) {
            $size = if (Test-Path $_ -PathType Container) {
                $sz = (Get-ChildItem -Recurse -Path $_ -File | Measure-Object -Property Length -Sum).Sum / 1MB
                "$('{0:N2}' -f $sz) MB"
            } else {
                "fichier"
            }
            Write-Host "   ✓ $_" -NoNewline -ForegroundColor Green
            Write-Host " ($size)" -ForegroundColor Gray
        }
    }
    
    Write-Host ""
}

# =========================
# ⚙️ SYSTEM INFO
# =========================

function sys-info {
    Write-Host "ℹ️ System Info:" -ForegroundColor Cyan
    Write-Host ""
    
    $os = Get-CimInstance -ClassName Win32_OperatingSystem
    Write-Host "  OS: $($os.Caption)" -ForegroundColor Green
    Write-Host "  Version: $($os.Version)" -ForegroundColor Green
    
    Write-Host ""
    $proc = Get-CimInstance -ClassName Win32_Processor
    Write-Host "  Processor: $($proc.Name)" -ForegroundColor Green
    Write-Host "  Cores: $($proc.NumberOfCores)" -ForegroundColor Green
    
    Write-Host ""
    $mem = Get-CimInstance -ClassName Win32_ComputerSystemProduct
    $totalMem = (Get-CimInstance -ClassName Win32_PhysicalMemory | Measure-Object -Property Capacity -Sum).Sum / 1GB
    Write-Host "  RAM: $('{0:N2}' -f $totalMem) GB" -ForegroundColor Green
}

# =========================
# 🔗 SHORTCUTS
# =========================

function Get-EditorsList {
    @(
        # Light Editors
        @{ name = "Visual Studio Code"; cmd = "code" },
        @{ name = "VS Code Insiders"; cmd = "code-insiders" },
        @{ name = "VSCodium"; cmd = "codium" },
        @{ name = "Sublime Text"; cmd = "subl" },
        @{ name = "Notepad++"; cmd = "notepad++" },
        @{ name = "Cursor"; cmd = "cursor" },
        @{ name = "Windsurf"; cmd = "windsurf" },
        @{ name = "Zed"; cmd = "zed" },
        @{ name = "Lapce"; cmd = "lapce" },
        @{ name = "UltraEdit"; cmd = "uedit32" },
        @{ name = "Geany"; cmd = "geany" },
        @{ name = "Brackets"; cmd = "brackets" },
        @{ name = "CudaText"; cmd = "cudatext" },
        @{ name = "EditPlus"; cmd = "editplus" },
        @{ name = "EmEditor"; cmd = "emeditor" },
        @{ name = "BowPad"; cmd = "bowpad" },
        @{ name = "Aptana Studio"; cmd = "aptana" },
        @{ name = "Komodo Edit"; cmd = "komodo" },
        
        # JetBrains IDEs
        @{ name = "IntelliJ IDEA"; cmd = "idea" },
        @{ name = "WebStorm"; cmd = "webstorm" },
        @{ name = "PhpStorm"; cmd = "phpstorm" },
        @{ name = "PyCharm"; cmd = "pycharm" },
        @{ name = "CLion"; cmd = "clion" },
        @{ name = "GoLand"; cmd = "goland" },
        @{ name = "RubyMine"; cmd = "rubymine" },
        @{ name = "Rider"; cmd = "rider" },
        @{ name = "DataGrip"; cmd = "datagrip" },
        @{ name = "AppCode"; cmd = "appcode" },
        @{ name = "Fleet"; cmd = "fleet" },
        
        # Heavy IDEs
        @{ name = "Visual Studio"; cmd = "devenv" },
        @{ name = "Android Studio"; cmd = "studio" },
        @{ name = "Eclipse"; cmd = "eclipse" },
        @{ name = "NetBeans"; cmd = "netbeans" },
        @{ name = "Rad Studio"; cmd = "radstudio" },
        @{ name = "Qt Creator"; cmd = "qtcreator" },
        @{ name = "Lazarus"; cmd = "lazarus" },
        @{ name = "Zend Studio"; cmd = "zendstudio" },
        
        # Terminal Editors (CLI)
        @{ name = "Vim"; cmd = "vim" },
        @{ name = "Neovim"; cmd = "nvim" },
        @{ name = "GNU Emacs"; cmd = "emacs" },
        @{ name = "Nano"; cmd = "nano" },
        @{ name = "Helix"; cmd = "hx" },
        @{ name = "Micro"; cmd = "micro" },
        @{ name = "JOE"; cmd = "joe" },
        
        # Scientific/Data IDEs (Windows)
        @{ name = "Spyder"; cmd = "spyder" },
        @{ name = "RStudio"; cmd = "rstudio" },
        @{ name = "Thonny"; cmd = "thonny" },
        @{ name = "Mu Editor"; cmd = "mu" },
        @{ name = "Jupyter Lab"; cmd = "jupyter-lab" },
        
        # Creative & IoT
        @{ name = "Processing"; cmd = "processing" },
        @{ name = "Arduino IDE"; cmd = "arduino" },
        @{ name = "PlatformIO"; cmd = "platformio" },
        
        # Cloud IDEs
        @{ name = "GitPod"; cmd = "gitpod" },
        
        # Language-Specific (Windows)
        @{ name = "Code::Blocks"; cmd = "codeblocks" },
        @{ name = "Dev-C++"; cmd = "devcpp" },
        @{ name = "BlueJ"; cmd = "bluej" },
        @{ name = "Greenfoot"; cmd = "greenfoot" },
        @{ name = "Adobe Dreamweaver"; cmd = "dreamweaver" }
    )
}

function edit-profile {
    $profilePath = $PROFILE
    $profileDir = Split-Path -Parent $profilePath
    
    $editors = Get-EditorsList
    
    # Chercher les éditeurs disponibles
    $availableEditors = @()
    foreach ($editor in $editors) {
        if (Get-Command $editor.cmd -ErrorAction SilentlyContinue) {
            $availableEditors += $editor
        }
    }
    
    if ($availableEditors.Count -gt 0) {
        Write-Host ""
        Write-Host "📝 Éditeurs trouvés:" -ForegroundColor Cyan
        Write-Host ""
        
        Write-Host "  [0] ❌ Cancel" -ForegroundColor Red
        
        for ($i = 0; $i -lt $availableEditors.Count; $i++) {
            Write-Host "  [$($i + 1)] $($availableEditors[$i].name)" -ForegroundColor Green
        }
        
        Write-Host ""
        $choice = Read-Host "Choisir un éditeur (numéro)"
        
        if ($choice -eq "0") {
            Write-Host "❌ Annulé" -ForegroundColor Yellow
            return
        }
        
        if ($choice -match '^\d+$' -and [int]$choice -ge 1 -and [int]$choice -le $availableEditors.Count) {
            $selectedEditor = $availableEditors[[int]$choice - 1]
            Write-Host ""
            Write-Host "🔓 Ouverture de $($selectedEditor.name)..." -ForegroundColor Yellow
            & $selectedEditor.cmd $profileDir
        } else {
            Write-Host "❌ Choix invalide" -ForegroundColor Red
        }
    } else {
        Write-Host ""
        Write-Host "📁 Aucun éditeur trouvé" -ForegroundColor Yellow
        Write-Host ""
        Write-Host "📂 Dossier profil:" -ForegroundColor Cyan
        Write-Host "   $profileDir" -ForegroundColor Green
        Write-Host ""
        Write-Host "📄 Fichier profil:" -ForegroundColor Cyan
        Write-Host "   $profilePath" -ForegroundColor Green
        Write-Host ""
    }
}

function reload-profile {
    Write-Host "🔄 Rechargement du profil..." -ForegroundColor Cyan
    & $PROFILE
    Write-Host "✅ Profil rechargé" -ForegroundColor Green
}

function zcode {
    param([string]$folderName)
    
    if (-not $folderName) {
        Write-Host "Usage: zcode [folder-name]" -ForegroundColor Yellow
        return
    }
    
    # Essayer de naviguer avec zoxide
    z $folderName 2>$null
    
    # Récupérer le répertoire courant après la navigation
    $targetDir = Get-Location
    
    if (-not (Test-Path $targetDir -PathType Container)) {
        Write-Host "❌ Dossier '$folderName' introuvable" -ForegroundColor Red
        return
    }
    
    $editors = Get-EditorsList
    
    # Chercher les éditeurs disponibles
    $availableEditors = @()
    foreach ($editor in $editors) {
        if (Get-Command $editor.cmd -ErrorAction SilentlyContinue) {
            $availableEditors += $editor
        }
    }
    
    if ($availableEditors.Count -gt 0) {
        Write-Host ""
        Write-Host "📝 Éditeurs trouvés:" -ForegroundColor Cyan
        Write-Host ""
        
        Write-Host "  [0] ❌ Cancel" -ForegroundColor Red
        
        for ($i = 0; $i -lt $availableEditors.Count; $i++) {
            Write-Host "  [$($i + 1)] $($availableEditors[$i].name)" -ForegroundColor Green
        }
        
        Write-Host ""
        $choice = Read-Host "Choisir un éditeur (numéro)"
        
        if ($choice -eq "0") {
            Write-Host "❌ Annulé" -ForegroundColor Yellow
            return
        }
        
        if ($choice -match '^\d+$' -and [int]$choice -ge 1 -and [int]$choice -le $availableEditors.Count) {
            $selectedEditor = $availableEditors[[int]$choice - 1]
            Write-Host ""
            Write-Host "🔓 Ouverture de $($selectedEditor.name)..." -ForegroundColor Yellow
            & $selectedEditor.cmd $targetDir
        } else {
            Write-Host "❌ Choix invalide" -ForegroundColor Red
        }
    } else {
        Write-Host "❌ Aucun éditeur trouvé" -ForegroundColor Red
        Write-Host ""
        Write-Host "📂 Dossier:" -ForegroundColor Cyan
        Write-Host "   $targetDir" -ForegroundColor Green
        Write-Host ""
    }
}

function show-path {
    Write-Host "📂 Dossiers dans PATH:" -ForegroundColor Cyan
    $env:PATH -split ";" | ForEach-Object {
        Write-Host "  $_" -ForegroundColor Green
    }
}

# =========================
# 📋 CLIPBOARD HELPERS
# =========================

function paste { 
    Get-Clipboard 
}

function copy-text {
    param([string]$text)
    
    $text | Set-Clipboard
    Write-Host "✓ Texte copié" -ForegroundColor Green
}

# =========================
# ✅ PROFILE HEALTH CHECK
# =========================

function profile-check {
    param([switch]$fix)

    Write-Host ""
    Write-Host "🔎 Vérification du profil..." -ForegroundColor Cyan
    Write-Host ""

    $requiredCommands = @(
        @{ cmd = "git"; id = "Git.Git" },
        @{ cmd = "oh-my-posh"; id = "JanDeDobbeleer.OhMyPosh" },
        @{ cmd = "fzf"; id = "junegunn.fzf" },
        @{ cmd = "bat"; id = "sharkdp.bat" },
        @{ cmd = "zoxide"; id = "ajeetdsouza.zoxide" },
        @{ cmd = "eza"; id = "atjson.eza" },
        @{ cmd = "lazygit"; id = "jesseduffield.lazygit" },
        @{ cmd = "hx"; id = "Helix.Helix" }
    )
    $requiredModules = @("PSReadLine", "posh-git", "Terminal-Icons", "PSFzf")
    $wingetAvailable = [bool](Get-Command winget -ErrorAction SilentlyContinue)

    Write-Host "📦 Commandes requises" -ForegroundColor Yellow
    foreach ($item in $requiredCommands) {
        if (Get-Command $item.cmd -ErrorAction SilentlyContinue) {
            Write-Host "   ✓ $($item.cmd)" -ForegroundColor Green
        } else {
            Write-Host "   ✗ $($item.cmd)" -ForegroundColor Red
            if ($fix) {
                if ($wingetAvailable) {
                    Write-Host "     ↳ Installation $($item.id)..." -ForegroundColor DarkGray
                    winget install --id $item.id --exact --silent --disable-interactivity --accept-package-agreements --accept-source-agreements --no-upgrade | Out-Null
                } else {
                    Write-Host "     ↳ winget indisponible (skip)" -ForegroundColor DarkYellow
                }
            }
        }
    }

    Write-Host ""
    Write-Host "🧩 Modules requis" -ForegroundColor Yellow
    foreach ($mod in $requiredModules) {
        if (Get-Module -ListAvailable -Name $mod) {
            Write-Host "   ✓ $mod" -ForegroundColor Green
        } else {
            Write-Host "   ✗ $mod" -ForegroundColor Red
            if ($fix) {
                Write-Host "     ↳ Installation module $mod..." -ForegroundColor DarkGray
                Install-Module -Name $mod -Repository PSGallery -Scope CurrentUser -Force -AllowClobber -AcceptLicense -ErrorAction SilentlyContinue
            }
        }
    }

    Write-Host ""
    Write-Host "🎯 Overrides clés" -ForegroundColor Yellow
    $overrideCommands = @("cat", "ls", "gc", "build", "gbn")
    foreach ($name in $overrideCommands) {
        $cmd = Get-Command $name -ErrorAction SilentlyContinue
        if ($cmd) {
            Write-Host "   • $name => $($cmd.CommandType) ($($cmd.Definition))" -ForegroundColor Gray
        } else {
            Write-Host "   • $name => introuvable" -ForegroundColor Red
        }
    }

    if ($fix) {
        Write-Host ""
        Write-Host "🔁 Recharge le profil pour appliquer tous les changements: reload-profile" -ForegroundColor Cyan
    }

    Write-Host ""
}

# =========================
# ⏱️ TIME & CONVERSION
# =========================

function unix-timestamp {
    param([DateTime]$date = (Get-Date))
    
    $timestamp = [int]($date - (Get-Date -Date "1970-01-01Z")).TotalSeconds
    Write-Host "🕐 Timestamp Unix: $timestamp" -ForegroundColor Cyan
}

function from-timestamp {
    param([long]$timestamp)
    
    if (-not $timestamp) {
        Write-Host "Usage: from-timestamp [timestamp]" -ForegroundColor Yellow
        return
    }
    
    $date = (Get-Date -Date "1970-01-01Z").AddSeconds($timestamp)
    Write-Host "🕐 Date: $date" -ForegroundColor Cyan
}
