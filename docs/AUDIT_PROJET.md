# Audit de coherence du projet PoshUX

Ce document synthétise l'analyse globale du dépôt pour améliorer la cohérence, réduire les erreurs et clarifier le contexte technique.

## Contexte du projet

- Projet: profil PowerShell orienté productivité développeur.
- Point d'entrée installation: `install.ps1`.
- Point d'entrée runtime: `poshux.ps1`.
- Modules chargés: `scripts/*.ps1` (18 fichiers).
- Documentation module par module: `docs/*.md`.

## Ce qui a été vérifié

- Présence et cohérence des points d'entrée (`install.ps1`, `poshux.ps1`).
- Alignement entre scripts existants et docs référencées dans `README.md`.
- Cohérence des commandes Linux-like dans `scripts/17-linux-shell.ps1` et sa doc.
- Vérification des références de chemins dans la documentation.

## Corrections appliquées

- `scripts/17-linux-shell.ps1`: correction de `ip addr` pour appeler `ifconfig` (au lieu d'une fonction inexistante).
- `README.md`:
  - suppression de la référence cassée `docs/package-lock.md`,
  - remplacement de la référence `oh-my-posh-init.ps1` par `poshux.ps1`,
  - ajout d'une section d'état de cohérence.
- `docs/17-linux-shell.md`: mise à jour des notes techniques pour refléter le comportement réel.
- `docs/oh-my-posh-init.md`: correction de la source vers `poshux.ps1`.

## Risques et incohérences restantes

- Normalisation des chemins docs effectuée (`scripts/...`, `config/...`).
- `config/console.json` peut contenir des chemins absolus machine-spécifiques (portabilité limitée).
- Le projet ne contient pas de tests automatisés (`Pester`) ni pipeline CI visible.
- Certaines surcharges de commandes shell standards (`grep`, `ps`, `head`, etc.) peuvent surprendre selon le contexte.

## Recommandations prioritaires

1. Rendre la configuration plus portable (éviter les chemins absolus versionnés).
2. Ajouter des tests Pester minimaux:
   - chargement de tous les modules,
   - disponibilité des commandes critiques,
   - non-régression sur wrappers (`apt`, `pkg`, `ip`).
3. Ajouter un lint PowerShell (`PSScriptAnalyzer`) et une CI simple.

## Plan d'amélioration rapide

- Lot 1 (quick wins): correction des liens docs cassés + normalisation des chemins docs.
- Lot 2 (fiabilité): tests Pester de smoke-test + validation post-install.
- Lot 3 (qualité continue): lint/CI + conventions de contribution.
