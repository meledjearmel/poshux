# Navigation - Guide utilisateur

- **Source**: `scripts/01-navigation.ps1`
- **Objectif**: mieux naviguer dans les dossiers et fichiers depuis PowerShell.

## Fonctionnalites creees et utilite

- `ls`, `ll`, `lt`, `la`, `lah`: explorer rapidement les fichiers avec une sortie lisible.
- `zi`, `zoxide-frecent`: se deplacer vite entre dossiers frequents.
- `cat` (via `Invoke-Cat`): lire un fichier avec coloration si `bat` est installe.
- `find-dir`, `find-file`: retrouver un dossier/fichier par motif.
- `du-max`, `size`: identifier les dossiers volumineux.
- `ff`, `fo`, `ffd`: recherche fuzzy de fichiers/dossiers pour gagner du temps.

## Listing des fichiers

Ces commandes utilisent `eza` si disponible.

### `ls`
- **Role**: listing moderne avec icones.
- **Utilisation**: `ls`
- **Attendu**: dossiers en premier, affichage plus lisible.

### `ll`
- **Role**: listing detaille.
- **Utilisation**: `ll`
- **Execute**: `eza -l --icons --git`
- **Attendu**: permissions, tailles, infos Git.

### `lt`
- **Role**: vue arborescente (profondeur 2).
- **Utilisation**: `lt`
- **Attendu**: structure du dossier courant.

### `lta`
- **Role**: arborescence complete.
- **Utilisation**: `lta`
- **Attendu**: arbre complet (peut etre long sur gros projets).

### `la` / `lah`
- **Role**: inclure les fichiers caches.
- **Utilisation**: `la` ou `lah`
- **Attendu**: fichiers caches visibles (`lah` en human readable).

## Navigation intelligente

### `zi`
- **Role**: choisir un dossier frequente et s'y deplacer.
- **Utilisation**: `zi`
- **Attendu**: selection via `fzf` si present, puis `cd` automatique.

### `zoxide-frecent`
- **Role**: afficher les repertoires les plus frequents.
- **Utilisation**: `zoxide-frecent`
- **Attendu**: liste priorisee des dossiers utilises.

## Previsualisation de fichier

### `cat`
- **Role**: alias global vers `Invoke-Cat`.
- **Utilisation**: `cat <fichier>`
- **Attendu**:
  - avec `bat`: rendu colore sans pagination
  - sinon fallback `Get-Content`

## Recherche

### `find-dir`
- **Role**: rechercher des dossiers par motif.
- **Utilisation**: `find-dir cache`
- **Attendu**: chemins relatifs des dossiers correspondants.

### `find-file`
- **Role**: rechercher des fichiers par motif.
- **Utilisation**: `find-file settings`
- **Attendu**: chemins relatifs des fichiers correspondants.

## Taille et statistiques

### `du-max`
- **Role**: lister les dossiers les plus volumineux.
- **Utilisation**: `du-max` ou `du-max 20`
- **Attendu**: top des dossiers avec taille en MB.

### `size`
- **Role**: calculer la taille totale d'un chemin.
- **Utilisation**: `size .\\node_modules`
- **Attendu**: taille aggregatee en MB.

## Recherche fuzzy (si `fzf` installe)

### `ff`
- **Role**: choisir un fichier dans une liste fuzzy.
- **Utilisation**: `ff`
- **Attendu**: retourne le chemin choisi.

### `fo`
- **Role**: choisir un fichier puis l'ouvrir dans VS Code.
- **Utilisation**: `fo`
- **Attendu**: selection fuzzy puis ouverture avec `code`.

### `ffd`
- **Role**: choisir un dossier via fuzzy finder.
- **Utilisation**: `ffd`
- **Attendu**: retourne le dossier selectionne.
