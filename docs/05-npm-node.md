# NPM / Node - Guide utilisateur

- **Source**: `scripts/05-npm-node.ps1`
- **Objectif**: accelerer les taches Node.js et npm en projet.

## Fonctionnalites creees et utilite

- cycle dev rapide: `ni`, `dev`, `build`, `preview`.
- gestion des dependances: `npm-add`, `npm-add-dev`, `npm-remove`, `nid`.
- audit/qualite: `npm-audit`, `npm-audit-fix`, `npm-outdated`.
- nettoyage/reparation: `reset-node`, `node-cache-clear`, `npm-check-deps`.
- introspection ecosysteme: `npm-info`, `npm-search`, `node-version`, `npm-who-am-i`.

## Cycle de dev

- `ni` : installer les dependances (`npm install`).
- `nid` : installer les dependances de dev.
- `dev` : lancer le serveur de dev (`npm run dev`).
- `build` : construire le build de production (`npm run build`).
- `preview` : previsualiser le build.

## Nettoyage / reset

- `reset-node` : reset propre (node_modules, lock/cache selon script).
- `node-cache-clear` : vider le cache npm.

## Scripts et audit

- `npm-scripts` : liste des scripts disponibles.
- `npm-list` : liste des packages installes.
- `npm-outdated` : packages a mettre a jour.
- `npm-audit` : audit securite.
- `npm-audit-fix` : correction auto des vuln communes.

## Gestion packages

- `npm-add <pkg>` : ajouter dependance.
- `npm-add-dev <pkg>` : ajouter dependance dev.
- `npm-remove <pkg>` : supprimer dependance.
- `npm-check-deps` : verifier l'etat global des dependances.

## Infos npm/node

- `npm-info <pkg>` : details package.
- `npm-search <terme>` : recherche npm.
- `node-version` : version Node active.
- `npm-who-am-i` : compte npm courant.
- `npm-config-get <cle>` : lire une cle de config npm.

## Exemple rapide

- Setup projet: `ni`
- Lancer dev: `dev`
- Ajouter package dev: `npm-add-dev eslint`
- Audit securite: `npm-audit`
