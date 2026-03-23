# Config Loader - Guide utilisateur detaille

- **Source**: `scripts/18-config.ps1`
- **Alias**: `cfg-scripts`, `cfg-show`
- **Objectif**: choisir quels modules sont charges au demarrage via des **noms de code** simples, enregistres dans `config/console.json`.

## Correspondance code ↔ fichier

Les codes sont definis dans `config/script-codes.json` (ex. `git` → `02-git.ps1`). Tu n’as plus besoin de taper les noms de fichiers avec extension.

## Fonctionnalites creees et utilite

- activer/desactiver un module par **code** (`network`, `laravel`, etc.).
- liste lisible `code → fichier` avec `config-scripts-list`.
- edition de `EnabledScripts` uniquement en codes courts.
- compatibilite ascendante: une entree `*.ps1` dans `EnabledScripts` est encore acceptee si le fichier existe.

## Commandes disponibles

- `config-scripts-list`: affiche chaque module `code → fichier` et ce qui est actif.
- `config-scripts-enable <code|fichier>`: active un module (ex. `git` ou `02-git.ps1`).
- `config-scripts-disable <code|fichier>`: desactive un module.
- `config-scripts-set <code1> <code2> ...`: definit la liste exacte des codes actifs.
- `config-scripts-reset`: supprime `EnabledScripts` pour recharger **tous** les scripts.
- `config-scripts-show`: affiche le JSON `console.json`.

## Regles importantes

- les codes **`init`** et **`config`** sont proteges (toujours charges).
- apres chaque changement: `. $PROFILE`.
- pour ajouter un nouveau script numerote, ajoute une ligne dans `config/script-codes.json`.

## Exemples rapides

- voir l’etat: `config-scripts-list`
- desactiver le module réseau: `config-scripts-disable network`
- preset minimal Git + utilitaires: `config-scripts-set init git utils config`
- tout recharger: `config-scripts-reset`

Voir aussi: [script-codes.json](script-codes.md).
