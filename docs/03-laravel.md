# Laravel - Guide utilisateur

- **Source**: `scripts/03-laravel.ps1`
- **Objectif**: fournir des raccourcis `php artisan` simples et rapides.
- **Pre-requis**: etre a la racine d'un projet Laravel (fichier `artisan` present) pour la plupart des commandes.

## Fonctionnalites creees et utilite

- execution Artisan simplifiee: `art`, `serve`, `tinker`, `test`.
- gestion DB/migrations: `migrate*`, `fresh`, `seed`, `db-*`.
- maintenance et perf: `clear-*`, `cache-optimize`, `optimize`, `route-list`.
- observabilite applicative: `logs`, `logs-follow`, `pail`, `about`.
- generation de code: `make-*` (model, controller, migration, policy, test, etc.).
- operations d'infra Laravel: `down/up`, `storage-link`, `vendor-publish`, `package-discover`.

## Commande de base

### `art`
- **Role**: lancer n'importe quelle commande Artisan.
- **Utilisation**: `art <commande artisan>`
- **Exemples**:
  - `art migrate`
  - `art queue:work`
- **Resultat attendu**: execute `php artisan ...` et affiche la sortie standard d'Artisan.

### `serve`
- **Role**: demarrer le serveur local Laravel.
- **Utilisation**: `serve` ou `serve --host=0.0.0.0 --port=8000`
- **Resultat attendu**: serveur web actif dans le terminal jusqu'a `Ctrl+C`.

### `tinker`
- **Role**: ouvrir la console interactive Laravel (REPL).
- **Utilisation**: `tinker`
- **Resultat attendu**: shell interactif pour tester du code PHP/Laravel.

### `test`
- **Role**: executer les tests Laravel.
- **Utilisation**: `test` ou `test --filter=UserTest`
- **Resultat attendu**: rapport de tests (passes/echoues) dans le terminal.

## Base de donnees et migrations

### `migrate`
- **Role**: appliquer les nouvelles migrations.
- **Utilisation**: `migrate`
- **Resultat attendu**: cree/met a jour le schema; message succes/erreur.

### `fresh`
- **Role**: recreer la base (`migrate:fresh --seed`).
- **Utilisation**: `fresh` (demande confirmation) ou `fresh -force`
- **Resultat attendu**: toutes les tables sont supprimees puis recreees et seedees.

### `migrate-rollback`
- **Role**: annuler la derniere migration.
- **Utilisation**: `migrate-rollback`
- **Resultat attendu**: retour en arriere du dernier batch.

### `migrate-refresh`
- **Role**: rollback + rerun des migrations + seed.
- **Utilisation**: `migrate-refresh`
- **Resultat attendu**: base reconstruite proprement.

### `migrate-reset`
- **Role**: annuler toutes les migrations.
- **Utilisation**: `migrate-reset`
- **Resultat attendu**: schema vide (hors tables non gerees par migrations).

### `migrate-status`
- **Role**: afficher l'etat des migrations.
- **Utilisation**: `migrate-status`
- **Resultat attendu**: liste des migrations `Ran/Pending`.

### `seed`
- **Role**: lancer les seeders.
- **Utilisation**: `seed` ou `seed --class=UserSeeder`
- **Resultat attendu**: insertion de donnees de test/initialisation.

### `db-show`
- **Role**: afficher les infos de la base courante.
- **Utilisation**: `db-show`
- **Resultat attendu**: metadonnees DB (connexion, taille, tables selon version Laravel).

### `db-table`
- **Role**: afficher les infos d'une table.
- **Utilisation**: `db-table users`
- **Resultat attendu**: details de structure/colonnes de la table.

### `db-wipe`
- **Role**: supprimer toutes les tables.
- **Utilisation**: `db-wipe` (demande confirmation) ou `db-wipe -force`
- **Resultat attendu**: base vide, operation destructive.

## Cache et optimisation

### `clear-all`
- **Role**: vider tous les caches Laravel.
- **Utilisation**: `clear-all`
- **Resultat attendu**: `optimize:clear` execute.

### `clear-cache`, `clear-config`, `clear-route`, `clear-view`
- **Role**: vider un cache specifique.
- **Utilisation**:
  - `clear-cache`
  - `clear-config`
  - `clear-route`
  - `clear-view`
- **Resultat attendu**: le cache cible est nettoye.

### `cache-optimize`
- **Role**: regeneraliser les caches performants.
- **Utilisation**: `cache-optimize`
- **Resultat attendu**: `config:cache`, `route:cache`, `view:cache`.

### `optimize`
- **Role**: lancer l'optimisation Laravel.
- **Utilisation**: `optimize`
- **Resultat attendu**: optimisations framework appliquees.

### `config-cache`, `config-show`, `route-cache`, `route-list`, `view-cache`
- **Role**: operations fines sur config/routes/views.
- **Utilisation**:
  - `config-cache`
  - `config-show app`
  - `route-cache`
  - `route-list`
  - `view-cache`
- **Resultat attendu**: action demandee executee et retour detaille dans le terminal.

## Logs et debug

### `logs`
- **Role**: afficher les 50 dernieres lignes de `storage/logs/laravel.log`.
- **Utilisation**: `logs`
- **Resultat attendu**: erreurs en rouge, warnings en jaune, reste normal.

### `logs-follow`
- **Role**: suivre les logs en temps reel.
- **Utilisation**: `logs-follow`
- **Resultat attendu**: flux continu jusqu'a `Ctrl+C`.

### `pail`
- **Role**: utiliser `artisan pail` pour le suivi de logs.
- **Utilisation**: `pail`
- **Resultat attendu**: visualisation temps reel des evenements applicatifs.

## Generateurs (scaffolding)

Ces commandes creent rapidement les classes/fichiers Laravel standards.

- **Modeles**:
  - `make-model User`
  - `make-resource UserResource`
  - `make-factory UserFactory`
  - `make-observer UserObserver`
- **Controleurs / requetes**:
  - `make-controller UserController`
  - `make-request StoreUserRequest`
- **Database**:
  - `make-migration create_users_table`
  - `make-seeder UserSeeder`
- **Middleware / policies**:
  - `make-middleware EnsureUserIsAdmin`
  - `make-policy UserPolicy`
- **Events / listeners / jobs / mails**:
  - `make-event UserRegistered`
  - `make-listener SendWelcomeEmail`
  - `make-job SyncUsersJob`
  - `make-mail WelcomeMail`
- **Tests / validation**:
  - `make-test UserTest`
  - `make-rule StrongPassword`
- **Vue / composants**:
  - `make-component Alert`
  - `make-view dashboard`
- **Autres**:
  - `make-provider AppServiceProvider`
  - `make-command SyncUsers`
  - `make-notification InvoicePaid`
  - `make-exception DomainException`
  - `make-cast MoneyCast`
  - `make-channel SlackChannel`

**Resultat attendu**: fichiers generes dans les dossiers Laravel standards, avec messages de confirmation Artisan.

## Maintenance, env et infos

### `down` / `up`
- **Role**: activer/desactiver le mode maintenance.
- **Utilisation**: `down`, puis `up`
- **Resultat attendu**: l'app devient temporairement indisponible puis revient en ligne.

### `key-generate`
- **Role**: generer la cle applicative.
- **Utilisation**: `key-generate`
- **Resultat attendu**: `APP_KEY` mis a jour (souvent dans `.env`).

### `env-show`, `env-encrypt`, `env-decrypt`
- **Role**: inspecter/chiffrer/dechiffrer les fichiers d'environnement.
- **Utilisation**:
  - `env-show`
  - `env-encrypt .env`
  - `env-decrypt .env.encrypted`
- **Resultat attendu**: affichage ou transformation du fichier env cible.

### `docs`, `about`, `inspire`
- **Role**:
  - `docs`: ouvre la documentation Laravel officielle.
  - `about`: resume de l'etat de l'application.
  - `inspire`: citation inspiree (commande demo Laravel).
- **Resultat attendu**: navigateur ouvert (`docs`) ou affichage terminal (`about`, `inspire`).

### `storage-link`, `storage-unlink`, `vendor-publish`, `package-discover`
- **Role**:
  - lier/delier le storage public,
  - publier assets/config de packages,
  - redetecter les packages.
- **Utilisation**:
  - `storage-link`
  - `storage-unlink`
  - `vendor-publish`
  - `package-discover`
- **Resultat attendu**: operations d'infrastructure Laravel executees avec retour terminal.
