# Bootstrap profil - Guide utilisateur detaille

- **Source**: `poshux.ps1`
- **Objectif**: orchestrer le chargement du profil et resoudre les priorites de commandes.

## Fonctionnalites creees et utilite

- chargement des modules pilote par `config/console.json` (`EnabledScripts` = codes, voir `config/script-codes.json`).
- execution robuste avec gestion d'erreur par module.
- priorisation des fonctions custom sur les alias conflictuels.
- point d'entree unique garantissant une session coherente.

## Role du fichier

`poshux.ps1` est le chargeur principal execute par `$PROFILE`.

Il:

- localise le dossier `poshux\scripts` (OneDrive ou Documents local)
- lit `config/console.json` et `config/script-codes.json`
- convertit les codes en fichiers `.ps1` puis charge en ordre alphabetique
- intercepte les erreurs de chargement par module
- gere les conflits alias/fonctions pour privilegier les fonctions custom

## Chargement des modules

Le chargement trie par nom permet un ordre stable:

- `00-init` pose la base
- modules metier ensuite (navigation, git, laravel, etc.)
- modules transverses ensuite (fuzzy, stacks, dashboard, linux layer)
- `18-config` reste disponible pour ajuster le chargement

## Gestion des conflits d'alias

Le script supprime les alias qui partagent le nom d'une fonction custom pour garantir que l'appel execute bien la fonction du profil.

## Exemple de verification

- verifier chargement global: `help-commands`
- verifier module Linux layer: `Show-LinuxShellHelp`
- verifier bootstrap visuel: `dashboard`

## Conseils

- apres modification d'un module, recharger avec `. $PROFILE`
- en cas d'erreur au demarrage, verifier le message `Erreur dans <module>.ps1`

**Attendu**: une session terminal coherente des l'ouverture, avec toutes les commandes du profil disponibles.
