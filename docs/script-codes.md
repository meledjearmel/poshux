# Noms de code des modules (`script-codes.json`)

- **Fichier**: `config/script-codes.json`
- **Role**: associer un **nom de code** court au fichier `scripts/*.ps1` correspondant.

`config/console.json` → cle `EnabledScripts` contient une liste de **codes** (pas de chemins ni d’extensions).

## Table de correspondance (defaut)

| Code | Fichier |
|------|---------|
| `init` | `00-init.ps1` |
| `navigation` | `01-navigation.ps1` |
| `git` | `02-git.ps1` |
| `laravel` | `03-laravel.ps1` |
| `composer` | `04-composer.ps1` |
| `npm` | `05-npm-node.ps1` |
| `react-native` | `06-react-native.ps1` |
| `network` | `07-network.ps1` |
| `utils` | `08-utils.ps1` |
| `helper` | `09-helper-suggestions.ps1` |
| `core` | `10-core-system.ps1` |
| `fuzzy` | `11-fuzzy-search.ps1` |
| `theme` | `12-theme-switcher.ps1` |
| `stacks` | `13-context-stacks.ps1` |
| `builder` | `14-cli-builder.ps1` |
| `sync` | `15-multi-machine-sync.ps1` |
| `dashboard` | `16-dashboard-monitoring.ps1` |
| `linux` | `17-linux-shell.ps1` |
| `config` | `18-config.ps1` |

## Modifier les codes

1. Edite `config/script-codes.json` (cote utilisateur: `...\Documents\PowerShell\poshux\config\`).
2. Utilise `config-scripts-list` pour verifier.
3. Recharge: `. $PROFILE`.

Si le fichier JSON est absent ou invalide, une table de secours identique est utilisee en memoire.

**Rétrocompatibilité** : le code `pentest` est encore accepté (même module que `network`).
