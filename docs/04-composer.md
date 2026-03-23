# Composer - Guide utilisateur

- **Source**: `scripts/04-composer.ps1`
- **Objectif**: lancer rapidement les operations Composer courantes.

## Fonctionnalites creees et utilite

- installation/mise a jour dependencies: `ci`, `cu`.
- gestion packages: `cr`, `crm`.
- verification projet: `comp-validate`, `comp-check-platform`, `comp-outdated`.
- maintenance: `comp-cleanup`, `vendor-clear`.
- diagnostic/recherche: `comp-search`, `comp-why`, `comp-scripts`, `comp-show`.

## Installer / mettre a jour

- `ci` : installe les dependances (`composer install`).
- `cu` : met a jour les dependances (`composer update`).
- `cr <vendor/package>` : installe un package (`composer require <vendor/package>`).
- `crm <package>` : supprime un package (`composer remove`).

## Verification projet

- `comp-show` : liste les packages installes.
- `comp-outdated` : affiche les packages obsoletes.
- `comp-validate` : verifie `composer.json`.
- `comp-check-platform` : verifie compatibilite PHP/extensions.

## Nettoyage / maintenance

- `comp-cleanup` : nettoie cache/temp Composer.
- `vendor-clear` : reset `vendor` (et lock selon script), puis reinstall.

## Recherche / diagnostic

- `comp-search <terme>` : cherche un package.
- `comp-why <package>` : explique pourquoi un package est present.
- `comp-scripts` : liste scripts Composer disponibles.
- `comp-laravel` : aide ciblee pour usage Composer avec Laravel.

## Notes

- `Test-ComposerProject` est une fonction interne de verification (presence `composer.json`).
- **Resultat attendu**: sortie immediate dans le terminal avec messages succes/erreur explicites.

## Exemple rapide

- Installer deps lockees: `ci`
- Ajouter un package: `cr laravel/sanctum`
- Verifier le projet: `comp-validate`
