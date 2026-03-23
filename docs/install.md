# Installation - Guide utilisateur detaille

- **Source**: `install.ps1`
- **Objectif**: installer automatiquement le profil PoshUX sur PowerShell 7+.

## Fonctionnalites creees et utilite

- installation automatisee des dependances CLI principales.
- installation des modules PowerShell requis.
- bootstrap automatique de `$PROFILE` pour charger `poshux.ps1`.
- copie des scripts pour rendre les commandes disponibles immediatement.

## Ce que fait le script

1. verifie la version de PowerShell (7+ requise)
2. verifie/installe les outils CLI via `winget` (Git, Oh My Posh, fzf, eza, etc.)
3. verifie/installe les modules PowerShell (`PSReadLine`, `posh-git`, `Terminal-Icons`, `PSFzf`)
4. cree/met a jour `$PROFILE`
5. ajoute un bloc d'initialisation qui charge `poshux.ps1`
6. copie les scripts vers `...\Documents\PowerShell\poshux\scripts`

## Commandes d'installation

installation standard:

```powershell
pwsh -ExecutionPolicy Bypass -File .\install.ps1
```

installation avec outils optionnels (`node`, `php`, `composer`):

```powershell
pwsh -ExecutionPolicy Bypass -File .\install.ps1 -InstallOptionalTools
```

## Parametres utiles

- `-InstallOptionalTools`: active l'installation des dependances optionnelles
- `-Force`: present dans le script mais peu exploite actuellement

## Verification apres installation

- redemarrer PowerShell
- executer `help-commands`
- executer `dashboard`
- verifier que `theme` et `gs` repondent

## Depannage rapide

- si `winget` absent: installer App Installer (Microsoft Store)
- si un binaire n'est pas detecte apres install: redemarrer la session terminal
- si le profil ne charge pas: verifier le bloc `poshux.ps1` dans `$PROFILE`

**Attendu**: terminal pret a l'emploi avec commandes PoshUX chargees automatiquement.
