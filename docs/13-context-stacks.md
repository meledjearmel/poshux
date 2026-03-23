# Context Stacks - Guide utilisateur detaille

- **Source**: `scripts/13-context-stacks.ps1`
- **Alias**: `stack`, `stacks`
- **Objectif**: basculer de contexte de travail selon le type de projet (web, laravel, python, reactnative, network).

## Fonctionnalites creees et utilite

- changement manuel de contexte (`stack <nom>`).
- visualisation rapide des contextes (`stacks`).
- detection auto du type de projet selon fichiers indicateurs.
- adaptation du contexte au changement de dossier (`Enable-AutoStackDetection`).

## Concept

Une stack est un profil logique qui decrit:

- une description (`desc`)
- des modules logiques associes (`modules`)
- des commandes cibles (`commands`)

Cela permet d'avoir un contexte lisible et coherent quand tu changes de projet.

## Fonctions disponibles

- `Get-CurrentStack`: retourne la stack active
- `Set-Stack <nom>`: active une stack manuellement
- `Show-Stacks`: affiche toutes les stacks avec marqueur de la stack active
- `Test-ProjectStack`: detecte une stack d'apres des fichiers indicateurs
- `Update-StackOnLocation`: applique la detection au changement de dossier
- `Enable-AutoStackDetection`: active la detection automatique sur `cd`

## Stack `network`

- remplace l’ancienne stack `pentest` (même usage : outils réseau + Git).
- la commande `stack pentest` est encore acceptée et bascule vers `network`.

## Detection automatique

La detection repose sur des fichiers comme:

- Laravel: `artisan`, `composer.json`, `app/Http/Kernel.php`
- Web: `package.json`, `nuxt.config.*`, `next.config.js`, `vite.config.ts`
- React Native: `app.json`, `react-native.config.js`
- Python: `requirements.txt`, `pyproject.toml`, `setup.py`, `.venv`

Un cache de 5 secondes est utilise pour limiter le cout de detection.

## Exemples rapides

- voir les stacks: `stacks`
- activer Laravel: `stack laravel`
- connaitre la stack active: `Get-CurrentStack`
- activer l'autodetection: `Enable-AutoStackDetection`

## Notes importantes

- l'autodetection est desactivee au demarrage pour privilegier la performance
- le hook `LocationChangedAction` conserve l'action precedente si elle existe

**Attendu**: contexte de travail adapte automatiquement avec moins de changements manuels.
