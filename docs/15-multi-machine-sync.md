# Sync multi-machines - Guide utilisateur detaille

- **Source**: `scripts/15-multi-machine-sync.ps1`
- **Alias**: `sync-init`, `sync-pull`, `sync-push`, `sync-status`
- **Objectif**: synchroniser la configuration de profil entre plusieurs machines via un depot Git.

## Fonctionnalites creees et utilite

- initialisation d'une sync de profil (`sync-init`).
- recuperation des changements distants (`sync-pull`).
- publication des changements locaux (`sync-push`).
- suivi rapide de l'etat de synchro (`sync-status`).

## Fonctionnement

Le module utilise un dossier local `.sync` dans le repertoire du profil PowerShell:

- clone du depot de reference
- pull des changements distants
- commit/push des changements locaux
- suivi d'etat en memoire dans `$global:SyncConfig`

## Fonctions disponibles

- `Init-ProfileSync <gitUrl>`: initialise la sync (clone + detection branche)
- `Sync-ProfileChanges`: pull de la branche configuree
- `Push-ProfileChanges [message]`: add/commit/push des changements
- `Get-SyncStatus`: affiche repo, branche, et date de derniere sync

## Exemples rapides

- initialiser: `sync-init https://github.com/user/powershell-profile.git`
- recuperer les changements: `sync-pull`
- pousser les changements: `sync-push "Update profile aliases"`
- verifier l'etat: `sync-status`

## Bonnes pratiques

- utiliser un depot dedie au profil (pas un depot applicatif)
- faire des commits frequents et explicites
- verifier les conflits apres `sync-pull`
- eviter de pousser des secrets (tokens, credentials)

## Limites actuelles

- l'etat de sync est en memoire de session (non persistant entre redemarrages)
- le module ne fait pas de gestion avancee des conflits Git
- branche par defaut initiale `master`, puis detection de la branche remote

**Attendu**: un profil coherent entre machines avec un workflow Git simple.
