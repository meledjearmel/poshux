# Utilitaires - Guide utilisateur

- **Source**: `scripts/08-utils.ps1`
- **Objectif**: commandes pratiques pour fichiers, systeme, profil, clipboard.

## Fonctionnalites creees et utilite

- gestion fichiers/chemins: `touch`, `find-recent`, `mkdir-open`, `copy-path`, `open-path`.
- maintenance machine/projet: `dev-status`, `cleanup`, `cleanup-dry-run`, `sys-info`.
- pilotage profil PowerShell: `edit-profile`, `reload-profile`, `profile-check`.
- productivite terminal: `zcode`, `show-path`, `paste`, `copy-text`.
- utilitaires temps: `unix-timestamp`, `from-timestamp`.

## Fichiers et chemins

- `find-recent` : lister les fichiers recents.
- `touch <fichier>` : creer/mettre a jour date fichier.
- `mkdir-open <dossier>` : creer puis ouvrir dossier.
- `copy-path` : copier chemin courant.
- `open-path` : ouvrir chemin courant dans l'explorateur.

## Qualite environnement

- `dev-status` : resume etat outillage dev.
- `cleanup` : nettoyage utile (cache/temp).
- `cleanup-dry-run` : simulation du nettoyage sans supprimer.
- `sys-info` : informations systeme.

## Profil PowerShell

- `edit-profile` : ouvrir le profil dans l'editeur detecte.
- `reload-profile` : recharger le profil dans la session courante.
- `profile-check` : verifier que le profil charge correctement.
- `Get-EditorsList` : detecter les editeurs disponibles.

## Productivite

- `zcode <dossier>` : naviguer vers un dossier (via zoxide) puis ouvrir dans un editeur choisi.
- `show-path` : afficher les chemins du PATH.
- `paste` : coller depuis le presse-papiers.
- `copy-text <texte>` : copier du texte.

## Temps

- `unix-timestamp` : timestamp UNIX courant.
- `from-timestamp <ts>` : convertir timestamp vers date lisible.

## Exemple rapide

- Ouvrir profil: `edit-profile`
- Recharger profil: `reload-profile`
- Simuler nettoyage: `cleanup-dry-run`
- Copier chemin courant: `copy-path`
