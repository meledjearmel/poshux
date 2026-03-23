# Aide et suggestions - Guide utilisateur detaille

- **Source**: `scripts/09-helper-suggestions.ps1`
- **Objectif**: centraliser l'inventaire des commandes et assister l'utilisateur quand une commande est inconnue.

## Fonctionnalites creees et utilite

- catalogue global des commandes (`$global:AvailableCommands`).
- suggestions automatiques quand une commande n'existe pas.
- aide utilisateur centralisee: `help-commands`, `help-cmd`, `all-commands`.
- verification propre des dependances/modules avec messages d'installation.

## Ce que fait ce module

- construit une registry globale (`$global:AvailableCommands`) avec description + usage
- affiche un accueil avec les commandes de decouverte
- intercepte les commandes introuvables pour proposer des alternatives
- expose des fonctions d'aide navigable

## Fonctions internes

- `Check-Command`: verifie la disponibilite d'une commande externe et affiche la commande d'installation
- `Import-ModuleSafe`: importe un module si disponible, sinon affiche un fallback propre
- `Invoke-CommandSuggestion`: fuzzy matching sur les commandes connues en cas d'erreur

## Handler "Command not found"

Le module configure:

- `$ExecutionContext.InvokeCommand.CommandNotFoundAction`

Comportement:

- affiche la commande non trouvee
- calcule un score sur les commandes connues (prefixe, inclusion, description)
- propose jusqu'a 5 commandes avec usage detaille

## Commandes utilisateur

- `help-commands`: affiche les commandes par categories (Laravel, Git, npm, navigation, etc.)
- `help-cmd`: alias court de `help-commands`
- `all-commands`: liste complete triee, avec description + usage

## Exemples rapides

- voir toute l'aide: `help-commands`
- voir la liste brute: `all-commands`
- taper une commande invalide pour voir les suggestions (ex: `migrat`)

## Bonnes pratiques

- commencer par `help-commands` sur une nouvelle machine
- utiliser `all-commands` pour rechercher un alias exact
- verifier l'usage propose avant execution des commandes destructives

**Attendu**: gain de temps, meilleure decouvrabilite des commandes, reduction des erreurs de frappe.
