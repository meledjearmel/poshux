# Theme Switcher - Guide utilisateur detaille

- **Source**: `scripts/12-theme-switcher.ps1`
- **Alias**: `theme` (pour `Switch-Theme`), `download-theme` (pour `Save-Theme`)
- **Objectif**: lister, appliquer et persister les themes `oh-my-posh`.

## Fonctionnalites creees et utilite

- inventaire des themes disponibles (`Show-Themes`).
- changement de theme a la volée (`theme` / `Switch-Theme`).
- sauvegarde persistante du theme courant dans la config.
- telechargement de themes externes (`download-theme`).

## Fonctions disponibles

- `Get-AvailableThemes`: detecte les fichiers `*.omp.json` dans le dossier themes
- `Show-Themes`: affiche la liste avec indicateur du theme courant
- `Switch-Theme [themeName]`: applique le theme choisi et met a jour la config
- `Save-Theme <url> [themeName]`: telecharge un theme distant puis le sauvegarde localement

## Comportement de persistance

Quand un theme est applique:

- `$global:CurrentTheme` est mis a jour
- `$env:OH_MY_POSH_CONFIG` est mis a jour
- `Set-ConsoleConfigValue -Key "CurrentTheme"` sauvegarde le choix dans `config/console.json`

## Exemples rapides

- lister les themes: `Show-Themes`
- changer de theme avec menu: `theme`
- changer de theme directement: `theme 1_shell`
- telecharger un theme: `download-theme https://raw.githubusercontent.com/.../theme.omp.json`

## Bonnes pratiques

- recharger le profil apres changement (`. $PROFILE`) pour reappliquer proprement tout le contexte
- garder des noms de fichiers de themes explicites
- verifier le JSON d'un theme externe avant usage (le module fait une validation de base)

## Limites

- l'application visuelle immediate depend de l'etat de session/terminal
- un theme invalide ou manquant peut provoquer un fallback vers le theme par defaut

**Attendu**: personnalisation rapide et reproductible du prompt sur toutes tes sessions.
