# =========================
# 🔍 FUZZY SEARCH & CMD BUILDER
# =========================

# Variable globale pour éviter les suggestions répétées
$global:LastFuzzyQuery = ""
$global:FuzzySuggestionsAdded = @()

# Vérifier la disponibilité de PSReadLine
$PSReadLineAvailable = Get-Module -Name PSReadLine -ListAvailable

function Search-Commands {
    param([string]$query = "", [switch]$ReturnResults)
    
    if (-not $global:AvailableCommands) {
        Write-Host "❌ Aucune commande disponible" -ForegroundColor Red
        return
    }
    
    if ([string]::IsNullOrWhiteSpace($query)) {
        Write-Host "Usage: fz [search query]" -ForegroundColor Yellow
        Write-Host "Example: fz laravel, fz git, fz npm" -ForegroundColor Gray
        return
    }
    
    $results = @()
    
    foreach ($cmd in $global:AvailableCommands.Keys) {
        $info = $global:AvailableCommands[$cmd]
        $score = 0
        
        # Exact match
        if ($cmd -eq $query) { $score += 100 }
        
        # Starts with
        if ($cmd -like "$query*") { $score += 50 }
        
        # Contains
        if ($cmd -like "*$query*") { $score += 25 }
        
        # Desc match
        if ($info.desc -like "*$query*") { $score += 10 }
        
        if ($score -gt 0) {
            $results += @{
                cmd   = $cmd
                desc  = $info.desc
                usage = $info.usage
                score = $score
            }
        }
    }
    
    if ($results.Count -eq 0) {
        Write-Host "❌ Aucune commande trouvée pour: '$query'" -ForegroundColor Red
        return
    }
    
    $sorted = $results | Sort-Object -Property score -Descending
    
    # Si on demande juste les résultats, retourner les 3 premiers
    if ($ReturnResults) {
        return $sorted | Select-Object -First 3
    }
    
    Write-Host ""
    Write-Host "🔍 Résultats pour '$query':" -ForegroundColor Cyan
    Write-Host ""
    
    for ($i = 0; $i -lt [Math]::Min($sorted.Count, 10); $i++) {
        $result = $sorted[$i]
        Write-Host "  ▶ $($result.cmd)" -ForegroundColor Green -NoNewline
        Write-Host " | $($result.desc)" -ForegroundColor Gray
        Write-Host "    Usage: $($result.usage)" -ForegroundColor DarkGray
    }
    
    Write-Host ""
}

# NOTE:
# Le handler CommandNotFoundAction est centralisé dans 09-helper-suggestions.ps1.
# Ici, on évite de le redéfinir pour ne pas écraser le comportement global.

function Invoke-FuzzyCommandSuggestion {
    param([string]$command)
    
    if (-not $command) {
        Write-Host "Usage: fuzzy [command name]" -ForegroundColor Yellow
        Write-Host "Example: fuzzy laravel" -ForegroundColor Gray
        return
    }
    
    Write-Host ""
    Write-Host "❌ Commande non trouvée: '$command'" -ForegroundColor Red
    Write-Host ""
    
    # Obtenir les 3 premiers résultats fuzzy
    $suggestions = Search-Commands -query $command -ReturnResults
    
    if ($suggestions -and $suggestions.Count -gt 0) {
        Write-Host "💡 Suggestions (ajoutées à l'historique):" -ForegroundColor Yellow
        Write-Host ""
        
        for ($i = 0; $i -lt $suggestions.Count; $i++) {
            $suggestion = $suggestions[$i]
            Write-Host "  $i. $($suggestion.cmd)" -ForegroundColor Green -NoNewline
            Write-Host " | $($suggestion.desc)" -ForegroundColor Gray
            
            # Ajouter à l'historique selon la disponibilité
            if ($PSReadLineAvailable) {
                try {
                    [Microsoft.PowerShell.PSConsoleReadLine]::AddToHistory($suggestion.cmd)
                } catch {
                    # Fallback: rien à faire
                }
            }
        }
        
        Write-Host ""
        Write-Host "🔄 Utilisez ↑↓ pour naviguer dans les suggestions" -ForegroundColor Cyan
        Write-Host ""
    } else {
        Write-Host "🔍 Aucune suggestion trouvée" -ForegroundColor Gray
        Write-Host ""
    }
}

# Fonction pour les suggestions en temps réel
function Add-FuzzySuggestionsToHistory {
    param([string]$query)
    
    # Éviter les suggestions répétées pour la même requête
    if ($query -eq $global:LastFuzzyQuery) {
        return
    }
    
    $global:LastFuzzyQuery = $query
    
    # Nettoyer les anciennes suggestions
    if ($global:FuzzySuggestionsAdded.Count -gt 0) {
        # Note: On ne peut pas supprimer de l'historique PSConsoleReadLine facilement
        # On se contente de marquer qu'elles sont "anciennes"
        $global:FuzzySuggestionsAdded = @()
    }
    
    # Obtenir les 3-5 premiers résultats
    $suggestions = Search-Commands -query $query -ReturnResults
    
    if ($suggestions -and $suggestions.Count -gt 0) {
        $maxSuggestions = [Math]::Min(5, $suggestions.Count)
        
        for ($i = 0; $i -lt $maxSuggestions; $i++) {
            $suggestion = $suggestions[$i]
            
            if ($PSReadLineAvailable) {
                try {
                    [Microsoft.PowerShell.PSConsoleReadLine]::AddToHistory($suggestion.cmd)
                    $global:FuzzySuggestionsAdded += $suggestion.cmd
                } catch {
                    # Fallback: rien à faire
                }
            }
        }
    }
}

# Alias pour la fonction
Set-Alias -Name fuzzy -Value Invoke-FuzzyCommandSuggestion -Force

# Configuration PSConsoleReadLine pour suggestions en temps réel
if ($PSReadLineAvailable) {
    try {
        # Handler pour déclencher manuellement les suggestions (Ctrl+Espace)
        $script:ManualFuzzyHandler = {
            param($key, $arg)
            
            # Obtenir le texte actuel de la ligne
            $line = $null
            $cursor = $null
            [Microsoft.PowerShell.PSConsoleReadLine]::GetBufferState([ref]$line, [ref]$cursor)
            
            # Si la ligne contient du texte
            if ($line -and $line.Trim().Length -gt 0) {
                $firstWord = ($line -split '\s+')[0]
                
                # Ajouter les suggestions pour ce mot
                Add-FuzzySuggestionsToHistory -query $firstWord
                
                # Afficher un message discret
                [Microsoft.PowerShell.PSConsoleReadLine]::SetCursorPosition($line.Length)
                Write-Host " 💡 Suggestions ajoutées à l'historique (↑↓)" -ForegroundColor Cyan -NoNewline
                Start-Sleep -Milliseconds 800
                [Microsoft.PowerShell.PSConsoleReadLine]::RevertLine()
                [Microsoft.PowerShell.PSConsoleReadLine]::Insert($line)
            }
        }
        
        # Enregistrer le handler sur Ctrl+Espace
        Set-PSReadLineKeyHandler -Key Ctrl+Space -ScriptBlock $script:ManualFuzzyHandler
        
        # Handler automatique pour les erreurs de commandes
        $script:AutoFuzzyHandler = {
            param($CommandName, $CommandLookupEventArgs)
            
            # Obtenir les suggestions et les ajouter automatiquement
            Add-FuzzySuggestionsToHistory -query $CommandName
            
            # Continuer avec l'erreur normale (ne pas l'arrêter)
        }
        
        # Note: L'événement CommandNotFound n'est pas directement accessible via PSConsoleReadLine
        # On utilise plutôt une approche différente
        
    } catch {
        # Environnements non interactifs/VT limités: on reste silencieux.
    }
} else {
    # PSReadLine indisponible: module chargé sans suggestions temps réel.
}

Write-Host "✓ Fuzzy search module loaded" -ForegroundColor Green
