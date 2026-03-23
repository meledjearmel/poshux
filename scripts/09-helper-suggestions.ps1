# =========================
# 🎯 HELPER & SUGGESTIONS
# =========================

# =========================
# 🔧 DEPENDENCY CHECKER
# =========================

function Check-Command {
    param(
        [string]$Command,
        [string]$PackageName,
        [string]$InstallCommand,
        [string]$Description = "cette fonctionnalité"
    )
    
    if (Get-Command $Command -ErrorAction SilentlyContinue) {
        return $true
    }
    
    Write-Host ""
    Write-Host "⚠️  $PackageName n'est pas installé" -ForegroundColor Yellow
    Write-Host "   Pour utiliser ${Description}:" -ForegroundColor Gray
    Write-Host ""
    Write-Host "   $InstallCommand" -ForegroundColor Cyan
    Write-Host ""
    
    return $false
}

function Import-ModuleSafe {
    param(
        [string]$ModuleName,
        [string]$PackageName,
        [string]$InstallCommand,
        [string]$Description = "cette fonctionnalité"
    )
    
    if (Get-Module -ListAvailable -Name $ModuleName) {
        Import-Module $ModuleName -ErrorAction SilentlyContinue
        return $true
    }
    
    Write-Host ""
    Write-Host "⚠️  Module $PackageName n'est pas installé" -ForegroundColor Yellow
    Write-Host "   Pour utiliser ${Description}:" -ForegroundColor Gray
    Write-Host ""
    Write-Host "   $InstallCommand" -ForegroundColor Cyan
    Write-Host ""
    
    return $false
}

# Registry centralisée de toutes les commandes
$global:AvailableCommands = @{
    # =========================
    # 🎯 LARAVEL - GENERAL
    # =========================
    "art" = @{ desc = "php artisan"; usage = "art migrate|tinker|serve" }
    "serve" = @{ desc = "Démarre serveur Laravel"; usage = "serve [--port=8000]" }
    "tinker" = @{ desc = "REPL Laravel"; usage = "tinker" }
    "test" = @{ desc = "Exécute les tests"; usage = "test [file]" }
    "about" = @{ desc = "Info application"; usage = "about" }
    "inspire" = @{ desc = "Citation inspirante"; usage = "inspire" }
    "docs" = @{ desc = "Ouvre documentation"; usage = "docs" }
    "optimize" = @{ desc = "Optimise le framework"; usage = "optimize" }
    "env-show" = @{ desc = "Montre l'environnement"; usage = "env-show" }
    "down" = @{ desc = "Maintenance ON"; usage = "down" }
    "up" = @{ desc = "Maintenance OFF"; usage = "up" }
    
    # =========================
    # 🎯 LARAVEL - MIGRATIONS
    # =========================
    "migrate" = @{ desc = "Applique migrations"; usage = "migrate" }
    "migrate-rollback" = @{ desc = "Rollback dernière migration"; usage = "migrate-rollback" }
    "migrate-refresh" = @{ desc = "Refresh + seeding"; usage = "migrate-refresh --seed" }
    "migrate-reset" = @{ desc = "Reset toutes migrations"; usage = "migrate-reset" }
    "migrate-status" = @{ desc = "Status migrations"; usage = "migrate-status" }
    "fresh" = @{ desc = "Reset DB + seed"; usage = "fresh" }
    "seed" = @{ desc = "Seed la BD"; usage = "seed [SeederName]" }
    
    # =========================
    # 🎯 LARAVEL - DATABASE
    # =========================
    "db-show" = @{ desc = "Info base données"; usage = "db-show" }
    "db-table" = @{ desc = "Info table"; usage = "db-table [table]" }
    "db-wipe" = @{ desc = "Supprime tables"; usage = "db-wipe --force" }
    
    # =========================
    # 🎯 LARAVEL - CACHE & ROUTES
    # =========================
    "clear-all" = @{ desc = "Vide TOUS caches"; usage = "clear-all" }
    "clear-cache" = @{ desc = "Cache app"; usage = "clear-cache" }
    "clear-config" = @{ desc = "Cache config"; usage = "clear-config" }
    "clear-route" = @{ desc = "Cache routes"; usage = "clear-route" }
    "clear-view" = @{ desc = "Cache views"; usage = "clear-view" }
    "cache-optimize" = @{ desc = "Optimise tous caches"; usage = "cache-optimize" }
    "config-cache" = @{ desc = "Cache config"; usage = "config-cache" }
    "config-show" = @{ desc = "Affiche config"; usage = "config-show [app]" }
    "route-cache" = @{ desc = "Cache routes"; usage = "route-cache" }
    "route-list" = @{ desc = "Liste routes"; usage = "route-list" }
    "view-cache" = @{ desc = "Cache templates"; usage = "view-cache" }
    "pail" = @{ desc = "Suivi logs temps réel"; usage = "pail" }
    
    # =========================
    # 🎯 LARAVEL - LOGS
    # =========================
    "logs" = @{ desc = "Affiche derniers logs"; usage = "logs" }
    "logs-follow" = @{ desc = "Suivi logs temps réel"; usage = "logs-follow" }
    
    # =========================
    # 🎯 LARAVEL - KEYS & ENV
    # =========================
    "key-generate" = @{ desc = "Génère clé APP"; usage = "key-generate" }
    "env-encrypt" = @{ desc = "Chiffre .env"; usage = "env-encrypt [.env]" }
    "env-decrypt" = @{ desc = "Déchiffre .env"; usage = "env-decrypt [.env.encrypted]" }
    
    # =========================
    # 🎯 LARAVEL - STORAGE
    # =========================
    "storage-link" = @{ desc = "Crée symlink storage"; usage = "storage-link" }
    "storage-unlink" = @{ desc = "Supprime symlink"; usage = "storage-unlink" }
    
    # =========================
    # 🎯 LARAVEL - MAKE (MODELS)
    # =========================
    "make-model" = @{ desc = "Modèle"; usage = "make-model ModelName [-m]" }
    "make-resource" = @{ desc = "Ressource API"; usage = "make-resource ResourceName" }
    "make-factory" = @{ desc = "Factory"; usage = "make-factory FactoryName" }
    "make-observer" = @{ desc = "Observer"; usage = "make-observer ObserverName" }
    
    # =========================
    # 🎯 LARAVEL - MAKE (CONTROLLERS)
    # =========================
    "make-controller" = @{ desc = "Contrôleur"; usage = "make-controller ControllerName [-r]" }
    "make-request" = @{ desc = "Form Request"; usage = "make-request RequestName" }
    
    # =========================
    # 🎯 LARAVEL - MAKE (DATABASE)
    # =========================
    "make-migration" = @{ desc = "Migration"; usage = "make-migration migration_name" }
    "make-seeder" = @{ desc = "Seeder"; usage = "make-seeder SeederName" }
    
    # =========================
    # 🎯 LARAVEL - MAKE (HTTP)
    # =========================
    "make-middleware" = @{ desc = "Middleware"; usage = "make-middleware MiddlewareName" }
    "make-policy" = @{ desc = "Policy"; usage = "make-policy PolicyName" }
    
    # =========================
    # 🎯 LARAVEL - MAKE (EVENTS)
    # =========================
    "make-event" = @{ desc = "Event"; usage = "make-event EventName" }
    "make-listener" = @{ desc = "Listener"; usage = "make-listener ListenerName" }
    
    # =========================
    # 🎯 LARAVEL - MAKE (JOBS & MAIL)
    # =========================
    "make-job" = @{ desc = "Queued Job"; usage = "make-job JobName" }
    "make-mail" = @{ desc = "Mailable"; usage = "make-mail MailName" }
    "make-notification" = @{ desc = "Notification"; usage = "make-notification NotificationName" }
    
    # =========================
    # 🎯 LARAVEL - MAKE (VIEWS)
    # =========================
    "make-component" = @{ desc = "Component"; usage = "make-component ComponentName" }
    "make-view" = @{ desc = "View"; usage = "make-view [path/]name" }
    
    # =========================
    # 🎯 LARAVEL - MAKE (VALIDATION)
    # =========================
    "make-rule" = @{ desc = "Validation Rule"; usage = "make-rule RuleName" }
    "make-cast" = @{ desc = "Eloquent Cast"; usage = "make-cast CastName" }
    
    # =========================
    # 🎯 LARAVEL - MAKE (OTHER)
    # =========================
    "make-test" = @{ desc = "Test"; usage = "make-test TestName" }
    "make-provider" = @{ desc = "Service Provider"; usage = "make-provider ProviderName" }
    "make-command" = @{ desc = "Artisan Command"; usage = "make-command CommandName" }
    "make-exception" = @{ desc = "Exception"; usage = "make-exception ExceptionName" }
    "make-channel" = @{ desc = "Broadcast Channel"; usage = "make-channel ChannelName" }
    
    # =========================
    # 🎯 LARAVEL - VENDOR
    # =========================
    "vendor-publish" = @{ desc = "Publie packages"; usage = "vendor-publish [--provider=...]" }
    "package-discover" = @{ desc = "Découvre packages"; usage = "package-discover" }
    
    # =========================
    # 🎼 COMPOSER
    # =========================
    "ci" = @{ desc = "composer install"; usage = "ci" }
    "cu" = @{ desc = "composer update"; usage = "cu" }
    "cr" = @{ desc = "composer require"; usage = "cr [vendor/package]" }
    "crm" = @{ desc = "composer remove"; usage = "crm [vendor/package]" }
    "comp-show" = @{ desc = "Liste les packages"; usage = "comp-show" }
    "comp-outdated" = @{ desc = "Packages outdated"; usage = "comp-outdated" }
    "comp-validate" = @{ desc = "Valide composer.json"; usage = "comp-validate" }
    "comp-cleanup" = @{ desc = "Optimise autoloader"; usage = "comp-cleanup" }
    "vendor-clear" = @{ desc = "Reset vendor complet"; usage = "vendor-clear" }
    "comp-search" = @{ desc = "Recherche sur packagist"; usage = "comp-search [query]" }
    "comp-scripts" = @{ desc = "Affiche les scripts"; usage = "comp-scripts" }
    "comp-laravel" = @{ desc = "Packages Laravel recommandés"; usage = "comp-laravel" }
    
    # =========================
    # 📦 NPM & NODE
    # =========================
    "ni" = @{ desc = "npm install"; usage = "ni" }
    "nid" = @{ desc = "npm install --save-dev"; usage = "nid [package]" }
    "dev" = @{ desc = "npm run dev"; usage = "dev" }
    "build" = @{ desc = "npm run build"; usage = "build" }
    "preview" = @{ desc = "npm run preview"; usage = "preview" }
    "reset-node" = @{ desc = "Reset node_modules"; usage = "reset-node" }
    "node-cache-clear" = @{ desc = "Vide le cache npm"; usage = "node-cache-clear" }
    "npm-scripts" = @{ desc = "Affiche les scripts"; usage = "npm-scripts" }
    "npm-list" = @{ desc = "Liste les packages"; usage = "npm-list" }
    "npm-outdated" = @{ desc = "Packages outdated"; usage = "npm-outdated" }
    "npm-audit" = @{ desc = "Vérifie vulnérabilités"; usage = "npm-audit" }
    "npm-audit-fix" = @{ desc = "Corrige vulnérabilités"; usage = "npm-audit-fix" }
    "npm-add" = @{ desc = "Ajoute un package"; usage = "npm-add [package]" }
    "npm-remove" = @{ desc = "Supprime un package"; usage = "npm-remove [package]" }
    "npm-info" = @{ desc = "Info sur un package"; usage = "npm-info [package]" }
    "npm-search" = @{ desc = "Recherche sur npm"; usage = "npm-search [query]" }
    "node-version" = @{ desc = "Versions Node/npm"; usage = "node-version" }
    
    # =========================
    # ⚛️ REACT NATIVE
    # =========================
    "rn-start" = @{ desc = "Metro bundler"; usage = "rn-start" }
    "rn-android" = @{ desc = "Build Android"; usage = "rn-android" }
    "rn-ios" = @{ desc = "Build iOS"; usage = "rn-ios" }
    "rn-reset" = @{ desc = "Reset Metro cache"; usage = "rn-reset" }
    "rn-clean-all" = @{ desc = "Nettoyage complet"; usage = "rn-clean-all" }
    "rn-clean-build" = @{ desc = "Reset des builds"; usage = "rn-clean-build" }
    "rn-doctor" = @{ desc = "Diagnostic RN"; usage = "rn-doctor" }
    "rn-status" = @{ desc = "Status du projet"; usage = "rn-status" }
    "rn-add-package" = @{ desc = "Ajoute un package"; usage = "rn-add-package [pkg]" }
    "rn-link" = @{ desc = "Link le package"; usage = "rn-link [pkg]" }
    
    # =========================
    # 🌐 EXPO
    # =========================
    "expo-start" = @{ desc = "Démarrage Expo"; usage = "expo-start" }
    "expo-web" = @{ desc = "Expo web"; usage = "expo-web" }
    "expo-ios" = @{ desc = "Expo iOS"; usage = "expo-ios" }
    "expo-android" = @{ desc = "Expo Android"; usage = "expo-android" }
    "expo-build" = @{ desc = "Build EAS"; usage = "expo-build" }
    "expo-submit" = @{ desc = "Submit build"; usage = "expo-submit" }
    "expo-doctor" = @{ desc = "Diagnostic Expo"; usage = "expo-doctor" }
    "expo-publish" = @{ desc = "Publish update"; usage = "expo-publish" }
    
    # =========================
    # 🔧 GIT
    # =========================
    "gs" = @{ desc = "git status"; usage = "gs" }
    "gst" = @{ desc = "git status compact"; usage = "gst" }
    "gll" = @{ desc = "git status porcelain"; usage = "gll" }
    "ga" = @{ desc = "git add ."; usage = "ga" }
    "gadd" = @{ desc = "Ajoute un fichier"; usage = "gadd [file]" }
    "gc" = @{ desc = "git commit"; usage = "gc 'message'" }
    "gca" = @{ desc = "Amend commit"; usage = "gca 'message'" }
    "gcam" = @{ desc = "Add + commit"; usage = "gcam 'message'" }
    "gp" = @{ desc = "git push"; usage = "gp" }
    "gpl" = @{ desc = "git push force"; usage = "gpl" }
    "gl" = @{ desc = "git pull"; usage = "gl" }
    "glr" = @{ desc = "git pull rebase"; usage = "glr" }
    "gbr" = @{ desc = "Choisir branche"; usage = "gbr" }
    "gb" = @{ desc = "Branches locales"; usage = "gb" }
    "gba" = @{ desc = "Toutes branches"; usage = "gba" }
    "gbn" = @{ desc = "Crée une branche"; usage = "gbn [name]" }
    "gbd" = @{ desc = "Supprime branche"; usage = "gbd [name]" }
    "gd" = @{ desc = "git diff HEAD"; usage = "gd" }
    "gds" = @{ desc = "git diff staged"; usage = "gds" }
    "glog" = @{ desc = "git log"; usage = "glog" }
    "gloga" = @{ desc = "git log graph"; usage = "gloga" }
    "gstash" = @{ desc = "git stash"; usage = "gstash" }
    "gstashp" = @{ desc = "git stash pop"; usage = "gstashp" }
    "gstashl" = @{ desc = "Lista stashes"; usage = "gstashl" }
    "lg" = @{ desc = "LazyGit UI"; usage = "lg" }
    
    # =========================
    # 🧭 NAVIGATION
    # =========================
    "zi" = @{ desc = "Zoxide + fzf"; usage = "zi" }
    "ls" = @{ desc = "eza listing"; usage = "ls" }
    "ll" = @{ desc = "eza detailed"; usage = "ll" }
    "lt" = @{ desc = "eza tree"; usage = "lt" }
    "la" = @{ desc = "Fichiers cachés"; usage = "la" }
    "find-dir" = @{ desc = "Cherche dossier"; usage = "find-dir [pattern]" }
    "find-file" = @{ desc = "Cherche fichier"; usage = "find-file [pattern]" }
    "du-max" = @{ desc = "Dossiers volumineux"; usage = "du-max [n]" }
    "size" = @{ desc = "Taille dossier"; usage = "size [path]" }
    
    # =========================
    # 🛠 UTILS
    # =========================
    "codehere" = @{ desc = "code ."; usage = "codehere" }
    "ff" = @{ desc = "fzf file finder"; usage = "ff" }
    "fo" = @{ desc = "Ouvre fichier"; usage = "fo" }
    "touch" = @{ desc = "Crée fichier"; usage = "touch [file]" }
    "dev-status" = @{ desc = "Project status"; usage = "dev-status" }
    "cleanup" = @{ desc = "Nettoyage complet"; usage = "cleanup" }
    
    # =========================
    # 🌐 NETWORK
    # =========================
    "ports" = @{ desc = "Scanne les ports"; usage = "ports [host] [start] [end]" }
    "ports-common" = @{ desc = "Scan ports courants"; usage = "ports-common [host]" }
    "headers" = @{ desc = "curl headers"; usage = "headers [url]" }
    "http" = @{ desc = "curl request"; usage = "http [url]" }
    "http-post" = @{ desc = "POST request"; usage = "http-post [url] [data]" }
    "http-status" = @{ desc = "HTTP status"; usage = "http-status [url]" }
    "dns" = @{ desc = "DNS lookup"; usage = "dns [domain]" }
    "dns-reverse" = @{ desc = "Reverse DNS"; usage = "dns-reverse [ip]" }
    "dns-whois" = @{ desc = "WHOIS lookup"; usage = "dns-whois [domain]" }
    "myip" = @{ desc = "Votre IP publique"; usage = "myip" }
    "myip-full" = @{ desc = "Infos IP complètes"; usage = "myip-full" }
    "local-ip" = @{ desc = "IPs locales"; usage = "local-ip" }
    "cert-info" = @{ desc = "Info SSL"; usage = "cert-info [host] [port]" }
    "netstat-listening" = @{ desc = "Ports écoutants"; usage = "netstat-listening" }
    "tracert-host" = @{ desc = "Traceroute"; usage = "tracert-host [host]" }
    "ping-host" = @{ desc = "Ping"; usage = "ping-host [host] [count]" }
    
    # =========================
    # 🛠 UTILS ADVANCED
    # =========================
    "code-file" = @{ desc = "Ouvre fichier"; usage = "code-file [file]" }
    "ffd" = @{ desc = "Cherche dossier"; usage = "ffd" }
    "find-recent" = @{ desc = "Fichiers récents"; usage = "find-recent [n]" }
    "mkdir-open" = @{ desc = "Crée + navigate"; usage = "mkdir-open [path]" }
    "copy-path" = @{ desc = "Copie le chemin"; usage = "copy-path [path]" }
    "open-path" = @{ desc = "Ouvre l'explorer"; usage = "open-path [path]" }
    "cleanup-dry-run" = @{ desc = "Aperçu cleanup"; usage = "cleanup-dry-run" }
    "sys-info" = @{ desc = "Info système"; usage = "sys-info" }
    "edit-profile" = @{ desc = "Édite le profil"; usage = "edit-profile" }
    "reload-profile" = @{ desc = "Recharge profil"; usage = "reload-profile" }
    "show-path" = @{ desc = "Affiche PATH"; usage = "show-path" }
    "paste" = @{ desc = "Clipboard content"; usage = "paste" }
    "copy-text" = @{ desc = "Copy text"; usage = "copy-text [text]" }
    "unix-timestamp" = @{ desc = "Date → Unix"; usage = "unix-timestamp" }
    "from-timestamp" = @{ desc = "Unix → Date"; usage = "from-timestamp [ts]" }
}

# =========================
# 🔍 COMMAND NOT FOUND HANDLER
# =========================

function Invoke-CommandSuggestion {
    param([string]$CommandName)
    
    if (-not $CommandName -or -not $global:AvailableCommands) { return }
    
    # Fuzzy matching
    $suggestions = @()
    
    $global:AvailableCommands.Keys | ForEach-Object {
        $score = 0
        
        # Match exact substring
        if ($_ -like "*$CommandName*") { $score += 10 }
        
        # Match start
        if ($_ -match "^$([regex]::Escape($CommandName))") { $score += 20 }
        
        # Match desc
        if ($global:AvailableCommands[$_].desc -like "*$CommandName*") { $score += 5 }
        
        if ($score -gt 0) {
            $suggestions += @{ cmd = $_; score = $score }
        }
    }
    
    $suggestions = $suggestions | Sort-Object -Property score -Descending | Select-Object -First 5
    
    if ($suggestions) {
        Write-Host ""
        Write-Host "❌ Commande non trouvée: " -NoNewline -ForegroundColor Red
        Write-Host "'$CommandName'" -ForegroundColor Yellow
        Write-Host ""
        Write-Host "💡 Suggestions:" -ForegroundColor Cyan
        Write-Host ""
        
        $suggestions | ForEach-Object {
            $cmd = $_.cmd
            $info = $global:AvailableCommands[$cmd]
            
            Write-Host "   " -NoNewline
            Write-Host "▶ $cmd" -ForegroundColor Green
            Write-Host "      └─ $($info.desc)" -ForegroundColor Gray
            Write-Host "      └─ Usage: $($info.usage)" -ForegroundColor DarkGray
        }
        
        Write-Host ""
    }
}

$ExecutionContext.InvokeCommand.CommandNotFoundAction = {
    param($CommandName, $CommandLookupEventArgs)
    Invoke-CommandSuggestion $CommandName
    $CommandLookupEventArgs.StopSearch = $true
}

# =========================
# 📚 HELP SYSTEM
# =========================

function help-commands {
    Write-Host ""
    Write-Host "════════════════════════════════════════════════════════════" -ForegroundColor Cyan
    Write-Host "              🚀 COMMANDES DISPONIBLES" -ForegroundColor Cyan
    Write-Host "════════════════════════════════════════════════════════════" -ForegroundColor Cyan
    Write-Host ""
    
    $categories = @{
        "🎯 LARAVEL CORE" = @("art", "serve", "tinker", "test", "about", "inspire", "docs", "optimize", "down", "up")
        "🎯 LARAVEL MIGRATIONS" = @("migrate", "migrate-rollback", "migrate-refresh", "migrate-reset", "migrate-status", "fresh", "seed")
        "🎯 LARAVEL DATABASE" = @("db-show", "db-table", "db-wipe")
        "🎯 LARAVEL CACHE & ROUTES" = @("clear-all", "clear-cache", "clear-config", "clear-route", "clear-view", "cache-optimize", "route-list", "route-cache")
        "🎯 LARAVEL MAKE (MODELS)" = @("make-model", "make-resource", "make-factory", "make-observer")
        "🎯 LARAVEL MAKE (HTTP)" = @("make-controller", "make-request", "make-middleware", "make-policy")
        "🎯 LARAVEL MAKE (DATABASE)" = @("make-migration", "make-seeder")
        "🎯 LARAVEL MAKE (EVENTS)" = @("make-event", "make-listener")
        "🎯 LARAVEL MAKE (JOBS & MAIL)" = @("make-job", "make-mail", "make-notification")
        "🎯 LARAVEL MAKE (VIEWS)" = @("make-component", "make-view")
        "🎯 LARAVEL MAKE (OTHER)" = @("make-test", "make-provider", "make-command", "make-exception", "make-rule", "make-cast", "make-channel")
        "🎯 LARAVEL LOGS & ENV" = @("logs", "logs-follow", "pail", "key-generate", "env-show", "env-encrypt", "env-decrypt")
        "🎯 LARAVEL STORAGE & VENDOR" = @("storage-link", "storage-unlink", "vendor-publish", "package-discover")
        "🎼 COMPOSER" = @("ci", "cu", "cr", "crm", "comp-show", "comp-scripts", "vendor-clear", "comp-outdated", "comp-validate", "comp-cleanup")
        "📦 NPM & NODE" = @("ni", "nid", "dev", "build", "npm-scripts", "npm-list", "npm-audit", "npm-info", "node-version", "reset-node")
        "⚛️ REACT NATIVE" = @("rn-start", "rn-android", "rn-ios", "rn-clean-all", "rn-status", "rn-reset", "rn-doctor", "rn-add-package")
        "🌐 EXPO" = @("expo-start", "expo-web", "expo-ios", "expo-android", "expo-doctor", "expo-build", "expo-submit", "expo-publish")
        "🔧 GIT" = @("gs", "gst", "ga", "gc", "gp", "gl", "gbr", "gd", "glog", "gstash", "lg")
        "🧭 NAVIGATION" = @("zi", "ls", "ll", "lt", "find-dir", "du-max", "size", "find-recent", "lah", "lta")
        "🌐 NETWORK" = @("ports", "ports-common", "headers", "http", "http-post", "dns", "dns-reverse", "myip", "local-ip", "cert-info")
        "🐧 LINUX SHELL" = @("apt", "pkg", "which", "grep", "ps", "psgrep", "pkill", "df", "free", "uname", "top", "ifconfig", "ip", "env", "export", "source", "head", "tail", "wc", "whoami", "pwd", "clear", "sleep", "mkdirp", "ln")
        "🛠 UTILS" = @("codehere", "ff", "fo", "dev-status", "cleanup", "sys-info", "edit-profile", "reload-profile", "show-path")
    }
    
    $categories.GetEnumerator() | ForEach-Object {
        Write-Host $_.Key -ForegroundColor Yellow
        Write-Host ("─" * 60) -ForegroundColor DarkGray
        
        $_.Value | ForEach-Object {
            $info = $global:AvailableCommands[$_]
            if ($info) {
                $name = "{0,-20}" -f $_
                Write-Host "  $name $($info.desc)" -ForegroundColor White
                Write-Host "  $(" ".PadLeft(20)) └─ $($info.usage)" -ForegroundColor Gray
            }
        }
        Write-Host ""
    }
}

# Alias court
function help-cmd {
    help-commands
}

# =========================
# 🎯 QUICK SHORTCUTS
# =========================

function all-commands {
    Write-Host "📋 Toutes les commandes:" -ForegroundColor Cyan
    Write-Host ""
    
    $global:AvailableCommands.GetEnumerator() | Sort-Object -Property Name | ForEach-Object {
        $cmd = $_.Key
        $info = $_.Value
        
        $name = "{0,-25}" -f $cmd
        Write-Host "  $name" -NoNewline -ForegroundColor Green
        Write-Host " $($info.desc)" -ForegroundColor Gray
        Write-Host "  $(" ".PadLeft(25)) └─ $($info.usage)" -ForegroundColor DarkGray
    }
    
    Write-Host ""
    Write-Host "Total: $($global:AvailableCommands.Count) commandes disponibles" -ForegroundColor Cyan
}

# =========================
# 🚀 WELCOME
# =========================

Write-Host ""
#
# Bannière d'accueil (ASCII Art + couleurs)
#
$bannerLines = @(
    '____             __       __  ___  __',
    ' / __ \____  _____/ /_     / / / / |/ /',
    ' / /_/ / __ \/ ___/ __ \   / / / /|   / ',
    ' / ____/ /_/ (__  ) / / /  / /_/ //   |  ',
    '/_/    \____/____/_/ /_/   \____//_/|_|  '
)

$bannerColors = @("Cyan", "Green", "Yellow", "Magenta")
for ($i = 0; $i -lt $bannerLines.Count; $i++) {
    $color = $bannerColors[$i % $bannerColors.Count]
    Write-Host $bannerLines[$i] -ForegroundColor $color
}
Write-Host ""
Write-Host "📚 Commandes:" -ForegroundColor Green
Write-Host "   • help-commands     Voir TOUTES les commandes" -ForegroundColor Gray
Write-Host "   • help-cmd          Alias court" -ForegroundColor Gray
Write-Host "   • all-commands      Liste simple" -ForegroundColor Gray
Write-Host ""
