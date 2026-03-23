# Fuzzy Search - Guide utilisateur detaille

- **Source**: `scripts/11-fuzzy-search.ps1`
- **Alias**: `fuzzy`
- **Objectif**: fournir une recherche floue de commandes et injecter des suggestions dans l'historique PSReadLine.

## Fonctionnalites creees et utilite

- recherche de commandes par pertinence (`Search-Commands`).
- assistance utilisateur en cas de faute (`fuzzy`).
- injection de suggestions dans l'historique pour navigation `↑/↓`.
- raccourci `Ctrl+Space` pour obtenir des suggestions contextuelles.

## Fonctions disponibles

- `Search-Commands -query <texte>`: recherche dans `$global:AvailableCommands`
- `Invoke-FuzzyCommandSuggestion <commande>`: affiche les meilleures alternatives
- `Add-FuzzySuggestionsToHistory <query>`: ajoute les meilleurs matchs dans l'historique

## Raccourci clavier

- `Ctrl+Space`: ajoute des suggestions contextuelles basees sur le premier mot tape

## Comment ca marche

- scoring par exact match, prefixe, inclusion et description
- tri des resultats par pertinence
- ajout des suggestions a l'historique pour navigation `↑ / ↓`
- protection contre les suggestions repetitives via cache de derniere requete

## Exemples rapides

- rechercher des commandes Git: `Search-Commands -query git`
- rechercher Laravel: `Search-Commands -query laravel`
- obtenir des suggestions manuelles: `fuzzy migrat`

## Notes techniques

- le handler principal `CommandNotFoundAction` est gere par `09-helper-suggestions.ps1`
- ce module complete ce comportement sans le remplacer
- en environnement non interactif, les integrations clavier peuvent etre silencieusement ignorees

**Attendu**: meilleure tolerance aux fautes de frappe et decouverte plus rapide des commandes existantes.
