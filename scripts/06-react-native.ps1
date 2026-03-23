# =========================
# ⚛️ REACT NATIVE & EXPO
# =========================

# Vérification Node.js
if (-not (Get-Command node -ErrorAction SilentlyContinue)) {
    Write-Host ""
    Write-Host "⚠️  Node.js n'est pas installé" -ForegroundColor Yellow
    Write-Host "   Pour installer Node.js:" -ForegroundColor Gray
    Write-Host ""
    Write-Host "   winget install OpenJS.NodeJS" -ForegroundColor Cyan  
    Write-Host ""
}

# =========================
# 🚀 REACT NATIVE BASICS
# =========================

function rn-start { 
    Write-Host "🚀 Démarrage Metro bundler..." -ForegroundColor Cyan
    npx react-native start 
}

function rn-android { 
    Write-Host "🔨 Build & lancement sur Android..." -ForegroundColor Cyan
    npx react-native run-android $args
}

function rn-ios { 
    Write-Host "🔨 Build & lancement sur iOS..." -ForegroundColor Cyan
    npx react-native run-ios $args
}

function rn-reset {
    Write-Host "🔄 Reset Metro bundler cache..." -ForegroundColor Yellow
    npx react-native start --reset-cache
}

# =========================
# 🧹 REACT NATIVE CLEANUP
# =========================

function rn-clean-all {
    Write-Host "🗑️ Nettoyage complet React Native..." -ForegroundColor Yellow
    
    Write-Host "   Suppression de node_modules..." -ForegroundColor Gray
    if (Test-Path "node_modules") {
        Remove-Item node_modules -Recurse -Force -ErrorAction SilentlyContinue
    }
    
    Write-Host "   Suppression de package-lock.json..." -ForegroundColor Gray
    if (Test-Path "package-lock.json") {
        Remove-Item package-lock.json -Force -ErrorAction SilentlyContinue
    }
    
    Write-Host "   Suppression des caches..." -ForegroundColor Gray
    npm cache clean --force 2>&1 | Out-Null
    
    Write-Host "   Suppression du cache Metro..." -ForegroundColor Gray
    if (Test-Path "node_modules/.cache") {
        Remove-Item node_modules/.cache -Recurse -Force -ErrorAction SilentlyContinue
    }
    
    Write-Host ""
    Write-Host "📥 Réinstallation..." -ForegroundColor Cyan
    npm install
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✅ Nettoyage terminé" -ForegroundColor Green
    }
}

function rn-clean-build {
    Write-Host "🧹 Nettoyage des builds..." -ForegroundColor Yellow
    
    if (Test-Path "android") {
        Write-Host "   Suppression du build Android..." -ForegroundColor Gray
        Get-ChildItem android -Recurse -Include "build" -Directory | Remove-Item -Recurse -Force 2>$null
    }
    
    if (Test-Path "ios/Pods") {
        Write-Host "   Suppression des Pods iOS..." -ForegroundColor Gray
        Remove-Item ios/Pods -Recurse -Force -ErrorAction SilentlyContinue
        if (Test-Path "ios/Podfile.lock") {
            Remove-Item ios/Podfile.lock -Force -ErrorAction SilentlyContinue
        }
    }
    
    Write-Host "✅ Builds nettoyés" -ForegroundColor Green
}

# =========================
# 📦 EXPO CLI
# =========================

function expo-start {
    Write-Host "🚀 Démarrage Expo..." -ForegroundColor Cyan
    npx expo start $args
}

function expo-web {
    Write-Host "🌐 Démarrage Expo web..." -ForegroundColor Cyan
    npx expo start --web
}

function expo-ios {
    Write-Host "📱 Lancement sur iOS simulator..." -ForegroundColor Cyan
    npx expo run:ios
}

function expo-android {
    Write-Host "📱 Lancement sur Android emulator..." -ForegroundColor Cyan
    npx expo run:android
}

function expo-build {
    Write-Host "🔨 Build Expo (EAS)..." -ForegroundColor Cyan
    eas build $args
}

function expo-submit {
    Write-Host "📤 Submit Expo build..." -ForegroundColor Cyan
    eas submit $args
}

# =========================
# 🔧 EXPO CONFIGURATION
# =========================

function expo-publish {
    Write-Host "📤 Publish Expo..." -ForegroundColor Cyan
    eas update
}

function expo-check-updates {
    Write-Host "🔄 Vérification des mises à jour SDK..." -ForegroundColor Cyan
    npx expo@latest --version
}

function expo-doc {
    Write-Host "📚 Ouvrir la documentation Expo..." -ForegroundColor Cyan
    Start-Process "https://docs.expo.dev/"
}

# =========================
# 🐛 DEBUGGING & LOGS
# =========================

function rn-logs-android {
    Write-Host "📋 Logs Android..." -ForegroundColor Cyan
    adb logcat | findstr /r "ReactNative" 
}

function rn-logs-ios {
    Write-Host "📋 Logs iOS..." -ForegroundColor Cyan
    Write-Host "   Vérifier Xcode console" -ForegroundColor Gray
}

function rn-doctor {
    Write-Host "🔍 Diagnostic React Native..." -ForegroundColor Cyan
    npx react-native doctor
}

function expo-doctor {
    Write-Host "🔍 Diagnostic Expo..." -ForegroundColor Cyan
    npx expo doctor
}

# =========================
# 📦 DEPENDENCY MANAGEMENT
# =========================

function rn-add-package {
    param([string]$package)
    
    if (-not $package) {
        Write-Host "Usage: rn-add-package [package-name]" -ForegroundColor Yellow
        return
    }
    
    Write-Host "📦 Installation de $package..." -ForegroundColor Cyan
    npm install $package
    
    Write-Host ""
    Write-Host "⚠️ Vérifiez la documentation pour les linking requis" -ForegroundColor Yellow
}

function rn-link {
    param([string]$package)
    
    if (-not $package) {
        Write-Host "Usage: rn-link [package-name]" -ForegroundColor Yellow
        return
    }
    
    Write-Host "🔗 Linking de $package..." -ForegroundColor Cyan
    npx react-native link $package
}

# =========================
# 📱 SIMULATOR / EMULATOR
# =========================

function emu-list {
    Write-Host "📱 Emulateurs disponibles:" -ForegroundColor Cyan
    if (Get-Command emulator -ErrorAction SilentlyContinue) {
        emulator -list-avds
    } else {
        Write-Host "⚠️ Android SDK tools non trouvés dans PATH" -ForegroundColor Yellow
    }
}

function emu-start {
    param([string]$name)
    
    if (-not $name) {
        Write-Host "Usage: emu-start [emulator-name]" -ForegroundColor Yellow
        emu-list
        return
    }
    
    Write-Host "📱 Lancement de l'émulateur '$name'..." -ForegroundColor Cyan
    if (Get-Command emulator -ErrorAction SilentlyContinue) {
        emulator -avd $name -no-snapshot-load
    } else {
        Write-Host "❌ emulator command non trouvé" -ForegroundColor Red
    }
}

function ios-sim-list {
    Write-Host "📱 Simulateurs iOS disponibles:" -ForegroundColor Cyan
    xcrun simctl list devices
}

# =========================
# 🎯 PROJECT STATUS
# =========================

function rn-status {
    Write-Host ""
    Write-Host "════════════════════════════════════════════════════════" -ForegroundColor Cyan
    Write-Host "           📊 REACT NATIVE PROJECT STATUS" -ForegroundColor Cyan
    Write-Host "════════════════════════════════════════════════════════" -ForegroundColor Cyan
    Write-Host ""
    
    if (Test-Path "app.json") {
        $config = Get-Content app.json | ConvertFrom-Json
        Write-Host "📱 App:" -ForegroundColor Yellow
        Write-Host "   ├─ Name: $($config.name)" -ForegroundColor White
        Write-Host "   ├─ Slug: $($config.slug)" -ForegroundColor White
        Write-Host "   └─ Version: $($config.version)" -ForegroundColor White
        Write-Host ""
    }
    
    if (Test-Path "package.json") {
        $pkg = Get-Content package.json | ConvertFrom-Json
        Write-Host "📦 Dependencies:" -ForegroundColor Yellow
        $depCount = ($pkg.dependencies | Get-Member -MemberType NoteProperty | Measure-Object).Count
        $devDepCount = ($pkg.devDependencies | Get-Member -MemberType NoteProperty | Measure-Object).Count
        Write-Host "   ├─ Production: $depCount" -ForegroundColor White
        Write-Host "   └─ Dev: $devDepCount" -ForegroundColor White
        Write-Host ""
    }
    
    if (Test-Path "node_modules") {
        Write-Host "✓ node_modules exists" -ForegroundColor Green
    } else {
        Write-Host "✗ node_modules missing" -ForegroundColor Red
    }
    
    if (Test-Path "android") {
        Write-Host "✓ Android project exists" -ForegroundColor Green
    }
    
    if (Test-Path "ios") {
        Write-Host "✓ iOS project exists" -ForegroundColor Green
    }
    
    Write-Host ""
}

# =========================
# 📚 LEARNING RESOURCES
# =========================

function rn-doc {
    Write-Host "📚 Ouvrir la documentation React Native..." -ForegroundColor Cyan
    Start-Process "https://reactnative.dev/"
}
