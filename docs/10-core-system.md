# Core System - Guide utilisateur detaille

- **Source**: `scripts/10-core-system.ps1`
- **Objectif**: fournir les primitives de base (mesure performance, chemins techniques, initialisation des dossiers).

## Fonctionnalites creees et utilite

- suivi performance du profil (`Measure-ProfileLoad`).
- resolution des chemins themes/stacks (`Get-ThemePath`, `Get-StackConfigPath`).
- initialisation des repertoires techniques necessaires.
- variables globales partagees (`CurrentStack`, `LoadedModules`).

## Role du module

Ce module prepare les variables globales utilisees partout:

- heure de debut de chargement du profil
- stack active (`$global:CurrentStack`)
- liste de modules logiques charges (`$global:LoadedModules`)

Il garantit aussi que les dossiers requis existent.

## Fonctions principales

- `Measure-ProfileLoad`: mesure le temps de chargement du profil et alerte si lent
- `Test-Timestamp`: retourne un timestamp `HH:mm:ss.fff` pour debug
- `Get-ThemePath`: detecte/retourne le dossier de themes (`poshux\themes` puis fallback)
- `Get-StackConfigPath`: retourne le dossier de config des stacks (`Stacks`)

## Seuils de performance

- > 500 ms: avertissement de lenteur
- > 1000 ms: alerte plus critique

Ces seuils servent surtout a orienter un futur profilage.

## Exemple rapide

- mesurer le temps de chargement actuel: `Measure-ProfileLoad`
- afficher un timestamp pour logs: `Test-Timestamp`
- verifier le chemin themes: `Get-ThemePath`

**Note**: module principalement technique; il supporte les autres modules plutot qu'un usage direct quotidien.
