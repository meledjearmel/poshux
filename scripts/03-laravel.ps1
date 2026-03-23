# =========================
# 🎯 LARAVEL ARTISAN
# =========================

# Vérification PHP
if (-not (Get-Command php -ErrorAction SilentlyContinue)) {
    Write-Host ""
    Write-Host "⚠️  PHP n'est pas installé" -ForegroundColor Yellow
    Write-Host "   Pour installer PHP:" -ForegroundColor Gray
    Write-Host ""
    Write-Host "   winget install PHP.PHP" -ForegroundColor Cyan
    Write-Host ""
}

# Vérification Composer
if (-not (Get-Command composer -ErrorAction SilentlyContinue)) {
    Write-Host ""
    Write-Host "⚠️  Composer n'est pas installé" -ForegroundColor Yellow
    Write-Host "   Pour installer Composer:" -ForegroundColor Gray
    Write-Host ""
    Write-Host "   winget install Composer.Composer" -ForegroundColor Cyan  
    Write-Host ""
}

function Test-LaravelProject {
    if (-not (Test-Path "artisan")) {
        Write-Host "❌ Commande disponible uniquement à la racine d'un projet Laravel (fichier artisan introuvable)." -ForegroundColor Red
        return $false
    }
    return $true
}

function art { 
    param([string]$command)
    if (-not (Test-LaravelProject)) { return }
    
    if (-not $command) {
        Write-Host "📋 Commandes Artisan disponibles:" -ForegroundColor Cyan
        php artisan list
        return
    }
    
    php artisan $args 
}

function serve { 
    if (-not (Test-LaravelProject)) { return }
    Write-Host "🚀 Démarrage du serveur Laravel..." -ForegroundColor Cyan
    php artisan serve $args
}

function tinker { 
    if (-not (Test-LaravelProject)) { return }
    Write-Host "🧠 Démarrage Tinker (REPL)..." -ForegroundColor Cyan
    php artisan tinker 
}

function test {
    if (-not (Test-LaravelProject)) { return }
    Write-Host "🧪 Exécution des tests..." -ForegroundColor Cyan
    php artisan test $args
}

# =========================
# 📊 DATABASE & MIGRATIONS
# =========================

function migrate { 
    if (-not (Test-LaravelProject)) { return }
    Write-Host "📊 Application des migrations..." -ForegroundColor Cyan
    php artisan migrate $args
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✅ Migrations appliquées" -ForegroundColor Green
    } else {
        Write-Host "❌ Erreur lors des migrations" -ForegroundColor Red
    }
}

function fresh { 
    param([switch]$force)
    if (-not (Test-LaravelProject)) { return }

    Write-Host "🔄 Reset de la base de données + seeding..." -ForegroundColor Yellow
    if (-not $force) {
        $confirm = Read-Host "Confirmer migrate:fresh --seed ? (oui/non)"
        if ($confirm -notin @("oui", "o", "yes", "y")) {
            Write-Host "❌ Annulé" -ForegroundColor Red
            return
        }
    }
    php artisan migrate:fresh --seed
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✅ Base de données reset" -ForegroundColor Green
    } else {
        Write-Host "❌ Erreur lors du reset" -ForegroundColor Red
    }
}

function migrate-rollback {
    if (-not (Test-LaravelProject)) { return }
    Write-Host "↩️  Rollback dernière migration..." -ForegroundColor Yellow
    php artisan migrate:rollback $args
}

function migrate-refresh {
    if (-not (Test-LaravelProject)) { return }
    Write-Host "🔄 Refresh + seed..." -ForegroundColor Yellow
    php artisan migrate:refresh --seed $args
}

function migrate-reset {
    if (-not (Test-LaravelProject)) { return }
    Write-Host "🔄 Reset toutes les migrations..." -ForegroundColor Yellow
    php artisan migrate:reset $args
}

function migrate-status {
    if (-not (Test-LaravelProject)) { return }
    Write-Host "📊 Status des migrations..." -ForegroundColor Cyan
    php artisan migrate:status
}

function seed {
    if (-not (Test-LaravelProject)) { return }
    Write-Host "🌱 Seeding de la base de données..." -ForegroundColor Cyan
    php artisan db:seed $args
}

function db-show {
    if (-not (Test-LaravelProject)) { return }
    Write-Host "📊 Info de la base de données..." -ForegroundColor Cyan
    php artisan db:show $args
}

function db-table {
    param([string]$table)
    if (-not (Test-LaravelProject)) { return }
    
    if (-not $table) {
        Write-Host "Usage: db-table [table_name]" -ForegroundColor Yellow
        return
    }
    
    php artisan db:table $table
}

function db-wipe {
    param([switch]$force)
    if (-not (Test-LaravelProject)) { return }

    Write-Host "⚠️  Suppression de toutes les tables..." -ForegroundColor Red
    if (-not $force) {
        $confirm = Read-Host "Confirmer db:wipe --force ? (oui/non)"
        if ($confirm -notin @("oui", "o", "yes", "y")) {
            Write-Host "❌ Annulé" -ForegroundColor Red
            return
        }
    }
    php artisan db:wipe --force
}

# =========================
# 🧹 CACHE & OPTIMIZATION
# =========================

function clear-all { 
    if (-not (Test-LaravelProject)) { return }
    Write-Host "🧹 Effacement TOUS les caches..." -ForegroundColor Yellow
    php artisan optimize:clear
    Write-Host "✅ Caches effacés" -ForegroundColor Green
}

function clear-cache { 
    Write-Host "🧹 Effacement du cache application..." -ForegroundColor Yellow
    php artisan cache:clear
}

function clear-config { 
    Write-Host "🧹 Effacement du cache config..." -ForegroundColor Yellow
    php artisan config:clear
}

function clear-route { 
    Write-Host "🧹 Effacement du cache route..." -ForegroundColor Yellow
    php artisan route:clear
}

function clear-view {
    Write-Host "🧹 Effacement du cache view..." -ForegroundColor Yellow
    php artisan view:clear
}

function cache-optimize {
    Write-Host "⚡ Optimisation du cache..." -ForegroundColor Cyan
    php artisan config:cache
    php artisan route:cache
    php artisan view:cache
    Write-Host "✅ Caches optimisés" -ForegroundColor Green
}

function optimize {
    Write-Host "⚡ Optimisation du framework..." -ForegroundColor Cyan
    php artisan optimize
}

function config-cache {
    Write-Host "💾 Mise en cache config..." -ForegroundColor Cyan
    php artisan config:cache
}

function config-show {
    param([string]$key)
    
    if (-not $key) {
        Write-Host "Usage: config-show [app|database|etc]" -ForegroundColor Yellow
        return
    }
    
    php artisan config:show $key
}

function route-cache {
    Write-Host "💾 Mise en cache routes..." -ForegroundColor Cyan
    php artisan route:cache
}

function route-list {
    if (-not (Test-LaravelProject)) { return }
    Write-Host "📋 Liste des routes..." -ForegroundColor Cyan
    php artisan route:list $args
}

function view-cache {
    Write-Host "💾 Mise en cache views..." -ForegroundColor Cyan
    php artisan view:cache
}

# =========================
# 📝 LOGS & DEBUGGING
# =========================

function logs { 
    if (-not (Test-LaravelProject)) { return }
    if (-not (Test-Path ".\storage\logs\laravel.log")) {
        Write-Host "❌ Fichier log non trouvé" -ForegroundColor Red
        return
    }
    
    Write-Host "📋 Derniers logs Laravel:" -ForegroundColor Cyan
    Write-Host ""
    
    Get-Content .\storage\logs\laravel.log -Tail 50 | ForEach-Object { 
        if ($_ -match "\[ERROR\]|Exception|Failed") { 
            Write-Host $_ -ForegroundColor Red 
        }
        elseif ($_ -match "\[WARNING\]|Deprecated") { 
            Write-Host $_ -ForegroundColor Yellow 
        }
        else { 
            Write-Host $_ 
        }
    }
}

function logs-follow {
    if (-not (Test-LaravelProject)) { return }
    if (-not (Test-Path ".\storage\logs\laravel.log")) {
        Write-Host "❌ Fichier log non trouvé" -ForegroundColor Red
        return
    }
    
    Write-Host "📋 Suivi des logs Laravel (Ctrl+C pour arrêter):" -ForegroundColor Cyan
    Get-Content .\storage\logs\laravel.log -Tail 50 -Wait | ForEach-Object { 
        if ($_ -match "\[ERROR\]|Exception|Failed") { 
            Write-Host $_ -ForegroundColor Red 
        }
        elseif ($_ -match "\[WARNING\]|Deprecated") { 
            Write-Host $_ -ForegroundColor Yellow 
        }
        else { 
            Write-Host $_ 
        }
    }
}

function pail {
    Write-Host "📋 Suivi temps réel des logs..." -ForegroundColor Cyan
    php artisan pail $args
}

# =========================
# 🔧 GENERATORS & SCAFFOLDING
# =========================

# Models
function make-model {
    param([string]$name)
    if (-not $name) { Write-Host "Usage: make-model ModelName" -ForegroundColor Yellow; return }
    php artisan make:model $name $args
}

function make-resource {
    param([string]$name)
    if (-not $name) { Write-Host "Usage: make-resource ResourceName" -ForegroundColor Yellow; return }
    php artisan make:resource $name $args
}

function make-factory {
    param([string]$name)
    if (-not $name) { Write-Host "Usage: make-factory FactoryName" -ForegroundColor Yellow; return }
    php artisan make:factory $name $args
}

function make-observer {
    param([string]$name)
    if (-not $name) { Write-Host "Usage: make-observer ObserverName" -ForegroundColor Yellow; return }
    php artisan make:observer $name $args
}

# Controllers
function make-controller {
    param([string]$name)
    if (-not $name) { Write-Host "Usage: make-controller ControllerName" -ForegroundColor Yellow; return }
    php artisan make:controller $name $args
}

function make-request {
    param([string]$name)
    if (-not $name) { Write-Host "Usage: make-request RequestName" -ForegroundColor Yellow; return }
    php artisan make:request $name $args
}

# Database
function make-migration {
    param([string]$name)
    if (-not $name) { Write-Host "Usage: make-migration migration_name" -ForegroundColor Yellow; return }
    php artisan make:migration $name $args
}

function make-seeder {
    param([string]$name)
    if (-not $name) { Write-Host "Usage: make-seeder SeederName" -ForegroundColor Yellow; return }
    php artisan make:seeder $name $args
}

# Middleware & Policies
function make-middleware {
    param([string]$name)
    if (-not $name) { Write-Host "Usage: make-middleware MiddlewareName" -ForegroundColor Yellow; return }
    php artisan make:middleware $name $args
}

function make-policy {
    param([string]$name)
    if (-not $name) { Write-Host "Usage: make-policy PolicyName" -ForegroundColor Yellow; return }
    php artisan make:policy $name $args
}

# Events & Listeners
function make-event {
    param([string]$name)
    if (-not $name) { Write-Host "Usage: make-event EventName" -ForegroundColor Yellow; return }
    php artisan make:event $name $args
}

function make-listener {
    param([string]$name)
    if (-not $name) { Write-Host "Usage: make-listener ListenerName" -ForegroundColor Yellow; return }
    php artisan make:listener $name $args
}

# Jobs & Queues
function make-job {
    param([string]$name)
    if (-not $name) { Write-Host "Usage: make-job JobName" -ForegroundColor Yellow; return }
    php artisan make:job $name $args
}

function make-mail {
    param([string]$name)
    if (-not $name) { Write-Host "Usage: make-mail MailName" -ForegroundColor Yellow; return }
    php artisan make:mail $name $args
}

# Testing
function make-test {
    param([string]$name)
    if (-not $name) { Write-Host "Usage: make-test TestName" -ForegroundColor Yellow; return }
    php artisan make:test $name $args
}

# Validation & Rules
function make-rule {
    param([string]$name)
    if (-not $name) { Write-Host "Usage: make-rule RuleName" -ForegroundColor Yellow; return }
    php artisan make:rule $name $args
}

# Views & Components
function make-component {
    param([string]$name)
    if (-not $name) { Write-Host "Usage: make-component ComponentName" -ForegroundColor Yellow; return }
    php artisan make:component $name $args
}

function make-view {
    param([string]$name)
    if (-not $name) { Write-Host "Usage: make-view view_name" -ForegroundColor Yellow; return }
    php artisan make:view $name
}

# Other Generators
function make-provider {
    param([string]$name)
    if (-not $name) { Write-Host "Usage: make-provider ProviderName" -ForegroundColor Yellow; return }
    php artisan make:provider $name $args
}

function make-command {
    param([string]$name)
    if (-not $name) { Write-Host "Usage: make-command CommandName" -ForegroundColor Yellow; return }
    php artisan make:command $name $args
}

function make-notification {
    param([string]$name)
    if (-not $name) { Write-Host "Usage: make-notification NotificationName" -ForegroundColor Yellow; return }
    php artisan make:notification $name $args
}

function make-exception {
    param([string]$name)
    if (-not $name) { Write-Host "Usage: make-exception ExceptionName" -ForegroundColor Yellow; return }
    php artisan make:exception $name $args
}

function make-cast {
    param([string]$name)
    if (-not $name) { Write-Host "Usage: make-cast CastName" -ForegroundColor Yellow; return }
    php artisan make:cast $name $args
}

function make-channel {
    param([string]$name)
    if (-not $name) { Write-Host "Usage: make-channel ChannelName" -ForegroundColor Yellow; return }
    php artisan make:channel $name $args
}

# =========================
# ⏸️ MAINTENANCE MODE
# =========================

function down {
    Write-Host "⬇️  Application en maintenance..." -ForegroundColor Yellow
    php artisan down $args
}

function up {
    Write-Host "⬆️  Application hors maintenance..." -ForegroundColor Green
    php artisan up
}

# =========================
# 🔐 KEY & ENV
# =========================

function key-generate {
    Write-Host "🔑 Génération clé application..." -ForegroundColor Cyan
    php artisan key:generate
}

function env-show {
    Write-Host "📋 Environnement courant:" -ForegroundColor Cyan
    php artisan env
}

function env-encrypt {
    param([string]$file)
    if (-not $file) { $file = ".env" }
    Write-Host "🔒 Chiffrement $file..." -ForegroundColor Cyan
    php artisan env:encrypt --env=$file
}

function env-decrypt {
    param([string]$file)
    if (-not $file) { $file = ".env.encrypted" }
    Write-Host "🔓 Déchiffrement $file..." -ForegroundColor Cyan
    php artisan env:decrypt --env=$file
}

# =========================
# 📚 DOCUMENTATION & INFO
# =========================

function inspire {
    php artisan inspire
}

function docs {
    Write-Host "📚 Ouverture documentation Laravel..." -ForegroundColor Cyan
    Start-Process "https://laravel.com/docs"
}

function about {
    Write-Host "ℹ️  Info application:" -ForegroundColor Cyan
    php artisan about $args
}

# =========================
# 🎯 STORAGE & LINKS
# =========================

function storage-link {
    Write-Host "🔗 Création symlink storage..." -ForegroundColor Cyan
    php artisan storage:link
}

function storage-unlink {
    Write-Host "❌ Suppression symlink storage..." -ForegroundColor Yellow
    php artisan storage:unlink
}

# =========================
# 🚀 VENDOR & PUBLISHING
# =========================

function vendor-publish {
    Write-Host "📦 Publication des assets vendor..." -ForegroundColor Cyan
    php artisan vendor:publish $args
}

function package-discover {
    Write-Host "🔍 Découverte packages..." -ForegroundColor Cyan
    php artisan package:discover
}
