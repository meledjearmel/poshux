# Linux Shell Layer - Guide utilisateur

- **Source**: `scripts/17-linux-shell.ps1`
- **Objectif**: retrouver des commandes Linux directement dans PowerShell.
- **Important**: tu utilises les commandes **sans** prefixe `lx-` (ex: `ps`, `grep`, `df`).

## Fonctionnalites creees et utilite

- couche Linux-like pour utilisateurs habitués a bash/zsh.
- gestion paquets style apt avec backend `winget` (`apt`, `pkg`).
- equivalences systeme/reseau courantes (`ps`, `df`, `ifconfig`, `ip`, `grep`, `head`, `tail`).
- reduction du changement de contexte entre Linux et PowerShell.

## Gestion paquets

- `apt install|remove|search|show|list|update|upgrade` : wrapper vers `winget`.
- `pkg ...` : alias equivalent de `apt`.

## Process/systeme

- `ps`, `psgrep <nom>`, `pkill <nom> [-Force]`
- `df`, `free`, `uname [-a|-r|-m]`, `top [-Top 15]`

## Reseau

- `ifconfig`
- `ip addr` / `ip route`

## Environnement shell

- `env`
- `export KEY=VALUE`
- `source <script.ps1>`

## Fichiers

- `head <fichier> [lignes]`
- `tail <fichier> [-Lines 10] [-f]`
- `wc <fichier>`
- `mkdirp <path>`
- `ln [-s] <source> <target> [-f]`

## Utilitaires

- `which <commande>`
- `grep <pattern> [path]`
- `whoami`, `pwd`, `clear`, `sleep [secondes]`
- `Show-LinuxShellHelp` : affiche l'aide detaillee du module.

## Aliases/packages

- `apt` et `pkg` redirigent vers `winget`
- `apt upgrade` sans argument lance `winget upgrade --all`
- `apt update` redirige `winget source update`

## Note technique

- Les commandes Linux-like sont exposees directement (`which`, `grep`, `ps`, etc.).
- Le bootstrap `poshux.ps1` retire les alias en conflit pour laisser les fonctions custom prioritaires.
- `ip addr` appelle `ifconfig` (mapping PowerShell vers une experience Linux-like).

## Bonnes pratiques

- utiliser `Show-LinuxShellHelp` pour verifier la syntaxe supportee
- tester les commandes destructives (`pkill`, `ln -f`) avec prudence
- garder en tete que la semantique reste PowerShell (pas 100% GNU/Linux)

## Limites

- certaines commandes sont des approximations Windows de commandes Linux
- comportement dependant des outils installes (`winget`, droits admin, etc.)

**Attendu**: confort Linux-like sans quitter PowerShell.

## Exemple rapide

- Installer package: `apt install Git.Git`
- Chercher package: `pkg search docker`
- Processus CPU: `top -Top 10`
- Suivre logs: `tail .\\app.log -f`
