# Dashboard & Monitoring - Guide utilisateur detaille

- **Source**: `scripts/16-dashboard-monitoring.ps1`
- **Alias**: `dashboard`, `perf`
- **Objectif**: visualiser rapidement l'etat du profil et detecter les lenteurs.

## Fonctionnalites creees et utilite

- dashboard global de session (`dashboard`).
- mesures de performance du chargement profil (`perf` / `Measure-Profile`).
- visibilite sur stack active, etat Git, outils installes et theme courant.
- aide au diagnostic de regressions de performance.

## Fonctions disponibles

- `Get-ProfileLoadMetrics`: calcule le temps de chargement et retourne des flags (`isWarning`, `isCritical`)
- `Show-Dashboard`: affiche un tableau de bord global (performance, stack, Git, outils, theme)
- `Measure-Profile`: donne un diagnostic de performance avec recommandations

## Ce que montre le dashboard

- performance du profil (temps de chargement)
- stack active et modules logiques charges
- etat Git du dossier courant (branche, nombre de fichiers modifies)
- presence/version de PHP, Node, Python, Git
- theme `oh-my-posh` actif
- rappel des commandes rapides (`fz`, `theme`, `stack`, `builder`, etc.)

## Seuils de performance

- `> 500 ms`: warning
- `> 1000 ms`: critique

## Exemples rapides

- afficher le dashboard complet: `dashboard`
- evaluer la performance uniquement: `perf`
- recuperer les metriques en brut: `Get-ProfileLoadMetrics`

## Bonnes pratiques

- lancer `perf` apres ajout de nouveaux modules
- comparer les temps avant/apres modification de profil
- en cas de lenteur: verifier auto-detection stack, outils externes et hooks

**Attendu**: feedback rapide sur la sante du profil et aide au diagnostic des regressions de performance.
