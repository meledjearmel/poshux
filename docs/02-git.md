# Git - Guide utilisateur

- **Source**: `scripts/02-git.ps1`
- **Objectif**: accelerer le workflow Git quotidien avec des raccourcis lisibles.

## Fonctionnalites creees et utilite

- etat rapide du depot: `gs`, `gst`, `gll`.
- staging/commit accelere: `ga`, `gadd`, `gc`, `gcam`, `g-commit-type`.
- synchronisation distante: `gp`, `gl`, `glr`, `gpl` (force-with-lease).
- gestion branches: `gb`, `gba`, `gbr`, `gbn`, `gbd`, `gbsw`.
- inspection historique/diff: `gd`, `gds`, `glog`, `gloga`, `g-recent`.
- workflow avance et TUI: `gstash*`, `greset`, `grevert`, `lg`.

## Etat du repo

### `gs`
- **Role**: afficher l'etat complet du depot.
- **Utilisation**: `gs`
- **Execute**: `git status`
- **Attendu**: branche courante, fichiers modifies/non suivis, avance/retard remote.

### `gst`
- **Role**: afficher un statut compact.
- **Utilisation**: `gst`
- **Execute**: `git status --short`
- **Attendu**: format court (`M`, `A`, `??`) ideal pour une vue rapide.

### `gll`
- **Role**: statut machine-readable.
- **Utilisation**: `gll`
- **Execute**: `git status --porcelain`
- **Attendu**: sortie stable pour scripts/outils.

## Ajouter des changements

### `ga`
- **Role**: stage tous les changements.
- **Utilisation**: `ga`
- **Execute**: `git add .`
- **Attendu**: tous les fichiers modifies passent en staged.

### `gaa`
- **Role**: stage interactif d'un fichier.
- **Utilisation**: `gaa`
- **Execute**: affiche `git status --short`, puis demande le nom du fichier et fait `git add <file>`
- **Attendu**: seul le fichier choisi est ajoute.

### `gadd`
- **Role**: stage un fichier cible.
- **Utilisation**: `gadd path/to/file`
- **Execute**: `git add <file>`
- **Attendu**: fichier cible en staged.

## Commit

### `gc`
- **Role**: faire un commit avec message.
- **Utilisation**: `gc "message"`
- **Execute**: `git commit -m "message"`
- **Attendu**: nouveau commit si index non vide.

### `gca`
- **Role**: modifier le dernier commit (amend).
- **Utilisation**: `gca "nouveau message"`
- **Execute**: `git commit --amend -m "..."`
- **Attendu**: remplace le dernier commit local (attention si deja push).

### `gcam`
- **Role**: add all + commit en une seule commande.
- **Utilisation**: `gcam "message"`
- **Execute**: `git add .` puis `git commit -m "..."`
- **Attendu**: commit rapide de tous les changements.

### `g-commit-type`
- **Role**: commit conventionnel (`feat`, `fix`, `docs`, etc.).
- **Utilisation**:
  - `g-commit-type feat "ajout auth"`
  - `g-commit-type` (mode interactif)
- **Execute**: `git commit -m "type: message"`
- **Attendu**: message de commit normalise.

## Push / Pull

### `gp`
- **Role**: push la branche courante.
- **Utilisation**: `gp`
- **Execute**: `git push`
- **Attendu**: envoi des commits vers remote.

### `gpl`
- **Role**: push force securise (`--force-with-lease`), avec confirmation.
- **Utilisation**: `gpl` ou `gpl -force`
- **Execute**: `git push --force-with-lease`
- **Attendu**: reecriture remote controlee, annulation possible via prompt.

### `gl`
- **Role**: pull classique.
- **Utilisation**: `gl`
- **Execute**: `git pull`
- **Attendu**: recupere et fusionne depuis upstream.

### `glr`
- **Role**: pull avec rebase.
- **Utilisation**: `glr`
- **Execute**: `git pull --rebase`
- **Attendu**: historique plus lineaire (pas de merge commit automatique).

## Branches

### `gb`
- **Role**: lister les branches locales.
- **Utilisation**: `gb`
- **Execute**: `git branch -v`

### `gba`
- **Role**: lister toutes les branches (locales + distantes).
- **Utilisation**: `gba`
- **Execute**: `git branch -av`

### `gbr`
- **Role**: changer de branche (avec `fzf` si dispo).
- **Utilisation**: `gbr`
- **Execute**: selection puis `git checkout <branch>`
- **Attendu**: checkout de la branche choisie.

### `gbn`
- **Role**: creer et basculer sur une nouvelle branche.
- **Utilisation**: `gbn feature/login`
- **Execute**: `git checkout -b feature/login`

### `gbd`
- **Role**: supprimer une branche locale.
- **Utilisation**: `gbd feature/old`
- **Execute**: `git branch -d feature/old`

### `g-branch-switch` / `gbsw`
- **Role**: switch de branche avec preview (`fzf`).
- **Utilisation**: `gbsw`
- **Attendu**: navigation rapide entre branches.

### `g-branch-name` / `gbname`
- **Role**: afficher le nom de la branche courante.
- **Utilisation**: `gbname`
- **Execute**: `git rev-parse --abbrev-ref HEAD`

## Diff et historique

### `gd`
- **Role**: diff du working tree contre HEAD.
- **Utilisation**: `gd`
- **Execute**: `git diff HEAD`

### `gds`
- **Role**: diff des changements stages.
- **Utilisation**: `gds`
- **Execute**: `git diff --cached`

### `gdt`
- **Role**: diff d'un fichier.
- **Utilisation**: `gdt path/to/file`
- **Execute**: `git diff <file>`

### `glog`, `glogv`, `gloga`
- **Role**:
  - `glog`: 10 commits oneline.
  - `glogv`: 10 commits avec format detaille.
  - `gloga`: graphe multi-branches.
- **Attendu**: lecture rapide de l'historique.

### `g-recent`
- **Role**: afficher les N derniers commits.
- **Utilisation**: `g-recent 15`
- **Execute**: `git log --oneline -n <count>`

### `g-tag-list`
- **Role**: lister les tags.
- **Utilisation**: `g-tag-list`
- **Execute**: `git tag -l`

## Annulation / nettoyage

### `greset`
- **Role**: retirer un fichier de la zone staged.
- **Utilisation**: `greset path/to/file`
- **Execute**: `git reset <file>`

### `grevert`
- **Role**: creer un commit de revert.
- **Utilisation**: `grevert <sha>`
- **Execute**: `git revert <sha>`

## Stash

### `gstash`, `gstashp`, `gstashl`
- **Role**:
  - `gstash`: mettre de cote les modifs courantes.
  - `gstashp`: reappliquer et supprimer le dernier stash.
  - `gstashl`: lister les stashs.
- **Utilisation**: `gstash`, `gstashl`, `gstashp`

## Interface graphique terminal

### `lg`
- **Role**: lancer LazyGit.
- **Utilisation**: `lg`
- **Attendu**: interface TUI Git complete si `lazygit` est installe.
