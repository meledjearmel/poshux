# Initialisation - Guide utilisateur detaille

- **Source**: `scripts/00-init.ps1`
- **Objectif**: initialiser le socle technique du profil (config JSON, prompt, PSReadLine, raccourcis clavier).

## Fonctionnalites creees et utilite

- persistance config: lecture/ecriture de `config/console.json`.
- initialisation UI terminal: application du theme `oh-my-posh`.
- confort de saisie: prediction PSReadLine, historique et keybindings.
- helpers techniques reutilises par les autres modules.

## Role du module

Ce module est charge tres tot et sert de fondation:

- lit/ecrit la configuration persistante dans `config/console.json`
- initialise `oh-my-posh` avec le theme courant
- configure `PSReadLine` (predictions, historique, keybindings)
- prepare des raccourcis d'edition utiles dans la console

## Fonctions principales

- `Get-ConsoleConfigPath`: retourne le chemin du fichier `config/console.json`
- `Get-ConsoleConfig`: lit la config et renvoie un objet Hashtable
- `Set-ConsoleConfigValue <Key> <Value>`: ecrit une valeur dans la config
- `Get-ConsoleConfigValue <Key> [DefaultValue]`: lit une valeur avec fallback
- `Test-PredictionSupport`: verifie si l'environnement supporte les predictions PSReadLine

## Comportements importants

- si `config/console.json` n'existe pas, il est cree automatiquement
- le theme `CurrentTheme` est lu depuis la config puis applique via `oh-my-posh`
- fallback intelligent sur chemin OneDrive/Document local pour les themes
- activation des predictions PSReadLine seulement si le terminal est compatible

## Raccourcis clavier configures

- `RightArrow`: accepte le prochain mot suggere quand le curseur est en fin de ligne
- `F7`: ouvre l'historique en vue selectionnable
- `Alt+'`: bascule le quoting (`"..."` / `'...'` / sans quotes)
- `Ctrl+j,Ctrl+s`: sauvegarde un bookmark de dossier
- `Ctrl+j,Ctrl+j`: saute vers un bookmark
- `Alt+%`: tente d'expanser/normaliser la commande en cours

## Exemple rapide

- lire theme courant: `Get-ConsoleConfigValue -Key "CurrentTheme"`
- changer theme courant: `Set-ConsoleConfigValue -Key "CurrentTheme" -Value "C:\...\theme.omp.json"`

**Attendu**: module technique indispensable; rarement utilise directement, mais central pour le comportement global du profil.
