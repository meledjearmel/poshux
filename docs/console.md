# Configuration console - Guide utilisateur detaille

- **Source**: `config/console.json`
- **Objectif**: stocker les preferences persistantes du profil (notamment le theme actif).

## Fonctionnalites creees et utilite

- persistence du theme actif entre sessions.
- point de configuration central lu au demarrage du profil.
- compatibilite avec les commandes de theme (`theme`, `Switch-Theme`).

## Champ principal

### `CurrentTheme`

- contient le chemin du theme `oh-my-posh` actif
- est lu au chargement du profil (`scripts/00-init.ps1`)
- est mis a jour automatiquement par `Switch-Theme`

### `EnabledScripts`

- liste des **noms de code** des modules a charger (voir `config/script-codes.json`)
- si absent, le chargeur revient au mode "tout charger"
- se manipule via les commandes de `scripts/18-config.ps1`
- compatibilite: une valeur se terminant par `.ps1` est encore acceptee si le fichier existe

## Exemple de structure

```json
{
  "CurrentTheme": "C:\\Users\\...\\poshux\\themes\\1_shell.omp.json",
  "EnabledScripts": [
    "init",
    "git",
    "utils",
    "config"
  ]
}
```

## Bonnes pratiques

- preferer le changement via la commande `theme` plutot qu'une edition manuelle
- verifier que le chemin pointe vers un fichier existant
- eviter de versionner un chemin trop machine-specifique si ce depot est partage

**Attendu**: apres reload du profil (`. $PROFILE`), le prompt applique le theme enregistre.
