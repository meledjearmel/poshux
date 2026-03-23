# PoshUX

PoshUX est un profil PowerShell modulaire pour Windows qui transforme le terminal en environnement de travail quotidien pour le dev:

- navigation rapide (`eza`, `fzf`, `zoxide`)
- workflow Git simplifie (raccourcis + helpers)
- commandes Laravel/Composer/Node centralisees
- prompt themable avec `oh-my-posh`
- commandes Linux-like adaptees a PowerShell (`apt`, `grep`, `ps`, `ip`, etc.)

L'objectif est simple: reduire les frictions dans le terminal et standardiser un setup productif sur plusieurs machines.

## A quoi sert ce projet

Ce projet sert a:

- demarrer une session PowerShell pre-configuree en quelques secondes
- disposer de commandes courtes et memorisables pour les taches frequentes
- harmoniser la facon de travailler entre projets (Git, Laravel, Node, utilitaires systeme)
- personnaliser facilement l'apparence du terminal via themes

Il ne s'agit pas d'une application metier, mais d'une couche d'ergonomie et d'automatisation pour votre shell.

## Comment ca fonctionne

Le flux global est le suivant:

1. `install.ps1` verifie/installe les dependances, prepare `$PROFILE` et copie les scripts dans votre dossier PowerShell utilisateur.
2. Au demarrage du terminal, `$PROFILE` charge `poshux.ps1`.
3. `poshux.ps1` charge les modules selon `config/console.json` (`EnabledScripts` = **noms de code** définis dans `config/script-codes.json`) dans l'ordre.
4. Les modules enregistrent fonctions/aliases et initialisent le prompt, les raccourcis clavier, les commandes metier.

## Prerequis

- Windows avec PowerShell 7+
- `winget` disponible (recommande, utilise pour installer les binaires)

Dependances principales gerees par l'installateur:

- `git`
- `oh-my-posh`
- `fzf`
- `bat`
- `zoxide`
- `eza`
- `lazygit`

Dependances optionnelles:

- `node`
- `php`
- `composer`

## Installation

Depuis la racine du projet:

```powershell
pwsh -ExecutionPolicy Bypass -File .\install.ps1
```

Avec installation des outils optionnels:

```powershell
pwsh -ExecutionPolicy Bypass -File .\install.ps1 -InstallOptionalTools
```

Puis redemarrez PowerShell.

## Structure du depot

- `install.ps1`: installation et bootstrap du profil utilisateur
- `poshux.ps1`: chargeur principal des modules
- `scripts/`: modules fonctionnels (init, navigation, git, laravel, etc.)
- `themes/`: themes `oh-my-posh` (`*.omp.json`)
- `config/console.json`: etat local (theme, liste des modules actifs par **code**)
- `config/script-codes.json`: table **code → fichier** (`git` → `02-git.ps1`, etc.)
- `docs/`: documentation detaillee par module

## Modules principaux

- `scripts/00-init.ps1`: configuration console, `oh-my-posh`, `PSReadLine`
- `scripts/01-navigation.ps1`: listing/fichiers/recherche/navigation (`ls`, `ll`, `find-*`, `cat`)
- `scripts/02-git.ps1`: wrappers Git (`gs`, `ga`, `gc`, `gpl`, `glog`, etc.)
- `scripts/03-laravel.ps1`: wrappers `php artisan` et operations Laravel courantes
- `scripts/12-theme-switcher.ps1`: changement et telechargement de themes
- `scripts/15-multi-machine-sync.ps1`: synchronisation de profil via Git
- `scripts/17-linux-shell.ps1`: commandes Linux-like et wrapper `apt/pkg` vers `winget`
- `scripts/18-config.ps1`: commandes de configuration du chargement des scripts

## Commandes utiles au quotidien

- recharger le profil: `. $PROFILE`
- changer le theme: `theme`
- afficher les themes: `Show-Themes`
- statut Git: `gs`
- lancer lazygit: `lg`
- lancer serveur Laravel: `serve` (dans un projet Laravel)
- rechercher un paquet: `apt search <mot-cle>`
- suivre un log: `tail .\fichier.log -f`
- lister les modules (code → fichier): `config-scripts-list`

## Attention / limitations

- Certaines commandes standards sont surchargees pour offrir une experience Linux-like (`grep`, `ps`, `head`, `tail`, etc.).
- `gpl` effectue un `push --force-with-lease` (confirmation demandee): a utiliser avec prudence.
- `config/console.json` peut contenir des chemins absolus lies a la machine locale.
- Le projet ne contient pas encore de suite de tests automatisee.

## Documentation detaillee

Chaque module est documente dans `docs/`.

- [Initialisation (`00-init`)](docs/00-init.md)
- [Navigation (`01-navigation`)](docs/01-navigation.md)
- [Git (`02-git`)](docs/02-git.md)
- [Laravel (`03-laravel`)](docs/03-laravel.md)
- [Composer (`04-composer`)](docs/04-composer.md)
- [Node/NPM (`05-npm-node`)](docs/05-npm-node.md)
- [React Native (`06-react-native`)](docs/06-react-native.md)
- [Réseau (`07-network`)](docs/07-network.md)
- [Utils (`08-utils`)](docs/08-utils.md)
- [Suggestions (`09-helper-suggestions`)](docs/09-helper-suggestions.md)
- [Core system (`10-core-system`)](docs/10-core-system.md)
- [Fuzzy search (`11-fuzzy-search`)](docs/11-fuzzy-search.md)
- [Theme switcher (`12-theme-switcher`)](docs/12-theme-switcher.md)
- [Context stacks (`13-context-stacks`)](docs/13-context-stacks.md)
- [CLI builder (`14-cli-builder`)](docs/14-cli-builder.md)
- [Multi-machine sync (`15-multi-machine-sync`)](docs/15-multi-machine-sync.md)
- [Dashboard monitoring (`16-dashboard-monitoring`)](docs/16-dashboard-monitoring.md)
- [Linux shell layer (`17-linux-shell`)](docs/17-linux-shell.md)
- [Config loader (`18-config`)](docs/18-config.md)
- [Noms de code modules](docs/script-codes.md)
- [Configuration console](docs/console.md)
- [Installation](docs/install.md)

## Etat et amelioration continue

- Les chemins de reference sont normalises sur `scripts/` et `config/`.
- L'audit de coherence du projet est disponible dans `docs/AUDIT_PROJET.md`.
- Priorites recommandees: tests `Pester`, lint `PSScriptAnalyzer`, puis CI minimale.
