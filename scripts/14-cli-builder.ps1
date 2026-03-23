# =========================
# 🏗️  CLI COMMAND BUILDER
# =========================

function New-CLICommand {
    param([string]$template = "")
    
    Write-Host ""
    Write-Host "🏗️  CLI COMMAND BUILDER" -ForegroundColor Cyan
    Write-Host ""
    
    if ([string]::IsNullOrWhiteSpace($template)) {
        Write-Host "Templates disponibles:" -ForegroundColor Green
        Write-Host "  1. Laravel artisan"
        Write-Host "  2. Composer"
        Write-Host "  3. npm/yarn"
        Write-Host "  4. Git"
        Write-Host "  5. Docker"
        Write-Host ""
        
        $choice = Read-Host "Choisir un template"
        
        switch ($choice) {
            "1" { $template = "laravel" }
            "2" { $template = "composer" }
            "3" { $template = "npm" }
            "4" { $template = "git" }
            "5" { $template = "docker" }
            default { Write-Host "❌ Choix invalide"; return }
        }
    }
    
    $cmd = ""
    
    switch ($template) {
        "laravel" { $cmd = Build-LaravelCommand }
        "composer" { $cmd = Build-ComposerCommand }
        "npm" { $cmd = Build-NPMCommand }
        "git" { $cmd = Build-GitCommand }
        "docker" { $cmd = Build-DockerCommand }
    }
    
    if (-not [string]::IsNullOrWhiteSpace($cmd)) {
        Write-Host ""
        Write-Host "📋 Commande générée:" -ForegroundColor Cyan
        Write-Host ""
        Write-Host "   $cmd" -ForegroundColor Green
        Write-Host ""
        
        $execute = Read-Host "Exécuter? (y/n)"
        if ($execute -eq "y") {
            Write-Host ""
            Invoke-Expression $cmd
        } else {
            $copyToClip = Read-Host "Copier dans le clipboard? (y/n)"
            if ($copyToClip -eq "y") {
                $cmd | Set-Clipboard
                Write-Host "✅ Copié au clipboard" -ForegroundColor Green
            }
        }
    }
}

function Build-LaravelCommand {
    Write-Host ""
    Write-Host "🔨 Générateur Laravel Artisan" -ForegroundColor Cyan
    Write-Host ""
    
    Write-Host "Actions:" -ForegroundColor Green
    Write-Host "  1. Make (controller, model, migration, etc)"
    Write-Host "  2. Migrate/seed"
    Write-Host "  3. Cache"
    Write-Host "  4. Queue"
    Write-Host "  5. Tinker"
    Write-Host ""
    
    $action = Read-Host "Sélectionner une action"
    
    $cmd = "php artisan"
    
    switch ($action) {
        "1" {
            Write-Host ""
            Write-Host "  1. Controller  2. Model  3. Migration  4. Seeder"
            Write-Host "  5. Resource   6. Factory  7. Request    8. Rule"
            $type = Read-Host "Type"
            
            $types = @("", "make:controller", "make:model", "make:migration", "make:seeder", 
                      "make:resource", "make:factory", "make:request", "make:rule")
            
            if ([int]$type -ge 1 -and [int]$type -le 8) {
                $name = Read-Host "Nom"
                $cmd += " $($types[[int]$type]) $name"
            }
        }
        "2" {
            Write-Host "  1. Migrate  2. Rollback  3. Refresh  4. Seed"
            $action2 = Read-Host "Action"
            switch ($action2) {
                "1" { $cmd += " migrate" }
                "2" { $cmd += " migrate:rollback" }
                "3" { $cmd += " migrate:refresh" }
                "4" { $cmd += " db:seed" }
            }
        }
        "3" {
            Write-Host "  1. Clear all  2. Clear config  3. Clear routes  4. Optimize"
            $action2 = Read-Host "Action"
            switch ($action2) {
                "1" { $cmd += " cache:clear" }
                "2" { $cmd += " config:clear" }
                "3" { $cmd += " route:clear" }
                "4" { $cmd += " optimize" }
            }
        }
        "4" {
            Write-Host "  1. Listen  2. Work  3. Failed"
            $action2 = Read-Host "Action"
            switch ($action2) {
                "1" { $cmd += " queue:listen" }
                "2" { $cmd += " queue:work" }
                "3" { $cmd += " queue:failed" }
            }
        }
        "5" { $cmd += " tinker" }
    }
    
    return $cmd
}

function Build-ComposerCommand {
    Write-Host ""
    Write-Host "🎵 Générateur Composer" -ForegroundColor Cyan
    Write-Host ""
    
    Write-Host "Actions:" -ForegroundColor Green
    Write-Host "  1. Install/Update"
    Write-Host "  2. Search package"
    Write-Host "  3. Show package"
    Write-Host "  4. Require/Remove"
    Write-Host "  5. Dump autoload"
    Write-Host ""
    
    $action = Read-Host "Sélectionner une action"
    
    $cmd = "composer"
    
    switch ($action) {
        "1" {
            Write-Host "  1. Install  2. Update  3. Update specific"
            $action2 = Read-Host "Action"
            switch ($action2) {
                "1" { $cmd += " install" }
                "2" { $cmd += " update" }
                "3" {
                    $pkg = Read-Host "Package name"
                    $cmd += " update $pkg"
                }
            }
        }
        "2" {
            $pkg = Read-Host "Package name"
            $cmd += " search $pkg"
        }
        "3" {
            $pkg = Read-Host "Package name"
            $cmd += " show $pkg"
        }
        "4" {
            Write-Host "  1. Require  2. Remove"
            $action2 = Read-Host "Action"
            if ($action2 -eq "1") {
                $pkg = Read-Host "Package name"
                $cmd += " require $pkg"
            } else {
                $pkg = Read-Host "Package name"
                $cmd += " remove $pkg"
            }
        }
        "5" { $cmd += " dump-autoload" }
    }
    
    return $cmd
}

function Build-NPMCommand {
    Write-Host ""
    Write-Host "📦 Générateur npm" -ForegroundColor Cyan
    Write-Host ""
    
    Write-Host "Actions:" -ForegroundColor Green
    Write-Host "  1. Install/Update"
    Write-Host "  2. Run script"
    Write-Host "  3. Install package"
    Write-Host "  4. Remove package"
    Write-Host "  5. Audit"
    Write-Host ""
    
    $action = Read-Host "Sélectionner une action"
    
    $cmd = "npm"
    
    switch ($action) {
        "1" {
            Write-Host "  1. Install  2. Update  3. Ci"
            $action2 = Read-Host "Action"
            switch ($action2) {
                "1" { $cmd += " install" }
                "2" { $cmd += " update" }
                "3" { $cmd += " ci" }
            }
        }
        "2" {
            $script = Read-Host "Script name (dev, build, test, start)"
            $cmd += " run $script"
        }
        "3" {
            $pkg = Read-Host "Package name"
            Write-Host "  1. Production  2. Dev  3. Global"
            $type = Read-Host "Type"
            switch ($type) {
                "1" { $cmd += " install $pkg" }
                "2" { $cmd += " install --save-dev $pkg" }
                "3" { $cmd += " install -g $pkg" }
            }
        }
        "4" {
            $pkg = Read-Host "Package name"
            $cmd += " uninstall $pkg"
        }
        "5" {
            Write-Host "  1. Audit  2. Audit fix"
            $action2 = Read-Host "Action"
            switch ($action2) {
                "1" { $cmd += " audit" }
                "2" { $cmd += " audit fix" }
            }
        }
    }
    
    return $cmd
}

function Build-GitCommand {
    Write-Host ""
    Write-Host "🔧 Générateur Git" -ForegroundColor Cyan
    Write-Host ""
    
    Write-Host "Actions:" -ForegroundColor Green
    Write-Host "  1. Clone"
    Write-Host "  2. Add/Commit"
    Write-Host "  3. Push/Pull"
    Write-Host "  4. Branch"
    Write-Host ""
    
    $action = Read-Host "Sélectionner une action"
    
    $cmd = "git"
    
    switch ($action) {
        "1" {
            $url = Read-Host "Repository URL"
            $cmd += " clone $url"
        }
        "2" {
            $files = Read-Host "Files (. pour tout)"
            $msg = Read-Host "Message"
            $cmd = "git add $files && git commit -m '$msg'"
        }
        "3" {
            Write-Host "  1. Push  2. Pull"
            $action2 = Read-Host "Action"
            switch ($action2) {
                "1" { $cmd += " push" }
                "2" { $cmd += " pull" }
            }
        }
        "4" {
            Write-Host "  1. New branch  2. Switch  3. Delete"
            $action2 = Read-Host "Action"
            switch ($action2) {
                "1" {
                    $branch = Read-Host "Branch name"
                    $cmd += " checkout -b $branch"
                }
                "2" {
                    $branch = Read-Host "Branch name"
                    $cmd += " checkout $branch"
                }
                "3" {
                    $branch = Read-Host "Branch name"
                    $cmd += " branch -d $branch"
                }
            }
        }
    }
    
    return $cmd
}

function Build-DockerCommand {
    Write-Host ""
    Write-Host "🐳 Générateur Docker" -ForegroundColor Cyan
    Write-Host ""
    
    Write-Host "Actions:" -ForegroundColor Green
    Write-Host "  1. Build"
    Write-Host "  2. Run"
    Write-Host "  3. Container"
    Write-Host "  4. Compose"
    Write-Host ""
    
    $action = Read-Host "Sélectionner une action"
    
    $cmd = "docker"
    
    switch ($action) {
        "1" {
            $tag = Read-Host "Tag (name:version)"
            $cmd += " build -t $tag ."
        }
        "2" {
            $image = Read-Host "Image name"
            $cmd += " run $image"
        }
        "3" {
            Write-Host "  1. List  2. Stop  3. Remove"
            $action2 = Read-Host "Action"
            switch ($action2) {
                "1" { $cmd += " ps -a" }
                "2" {
                    $container = Read-Host "Container ID/Name"
                    $cmd += " stop $container"
                }
                "3" {
                    $container = Read-Host "Container ID/Name"
                    $cmd += " rm $container"
                }
            }
        }
        "4" {
            Write-Host "  1. Up  2. Down  3. Logs"
            $action2 = Read-Host "Action"
            switch ($action2) {
                "1" { $cmd += "-compose up" }
                "2" { $cmd += "-compose down" }
                "3" { $cmd += "-compose logs -f" }
            }
        }
    }
    
    return $cmd
}

Set-Alias -Name builder -Value New-CLICommand -Force
Set-Alias -Name cli-build -Value New-CLICommand -Force

Write-Host "✓ CLI Builder module loaded" -ForegroundColor Green
