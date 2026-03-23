# CLI Builder - Guide utilisateur detaille

- **Source**: `scripts/14-cli-builder.ps1`
- **Alias**: `builder`, `cli-build`
- **Objectif**: generer rapidement des commandes CLI standards via un assistant interactif, puis les executer ou les copier.

## Fonctionnalites creees et utilite

- generation assistee de commandes prêtes a l'emploi.
- templates metier: Laravel, Composer, npm, Git, Docker.
- reduction des erreurs de syntaxe sur commandes longues.
- execution immediate ou copie clipboard selon le besoin.

## A quoi sert ce module

Le module sert a eviter de retaper des commandes longues ou oubliees.
Il pose des questions (type d'action, nom de package, branche, etc.), construit la commande finale, puis propose:

- execution immediate
- copie dans le presse-papiers

C'est pratique pour les operations repetitives en Laravel, Composer, npm, Git et Docker.

## Fonctionnement general

Commande principale:

- `New-CLICommand [template]`

Si `template` est omis, un menu est affiche:

1. Laravel artisan
2. Composer
3. npm/yarn
4. Git
5. Docker

Ensuite, le builder:

1. construit une commande texte
2. l'affiche dans le terminal
3. demande `Executer? (y/n)`
4. si non executee, propose `Copier dans le clipboard? (y/n)`

## Templates disponibles

### 1) Laravel (`Build-LaravelCommand`)

Genere des commandes `php artisan` pour:

- `make:*` (controller, model, migration, seeder, resource, factory, request, rule)
- migrations/seeding (`migrate`, `migrate:rollback`, `migrate:refresh`, `db:seed`)
- cache (`cache:clear`, `config:clear`, `route:clear`, `optimize`)
- queue (`queue:listen`, `queue:work`, `queue:failed`)
- `tinker`

Exemples de sortie:

- `php artisan make:controller UserController`
- `php artisan migrate:refresh`
- `php artisan queue:work`

### 2) Composer (`Build-ComposerCommand`)

Genere des commandes:

- install/update (`composer install`, `composer update`, `composer update vendor/package`)
- recherche/infos (`composer search`, `composer show`)
- dependances (`composer require`, `composer remove`)
- autoload (`composer dump-autoload`)

Exemples de sortie:

- `composer require laravel/pint`
- `composer show laravel/framework`

### 3) npm (`Build-NPMCommand`)

Genere des commandes:

- installation/update (`npm install`, `npm update`, `npm ci`)
- scripts (`npm run <script>`)
- dependances (`npm install`, `npm install --save-dev`, `npm install -g`)
- suppression (`npm uninstall <pkg>`)
- securite (`npm audit`, `npm audit fix`)

Exemples de sortie:

- `npm run build`
- `npm install --save-dev eslint`
- `npm audit fix`

### 4) Git (`Build-GitCommand`)

Genere des commandes:

- clone (`git clone <url>`)
- add + commit (`git add <files> && git commit -m '<message>'`)
- push/pull (`git push`, `git pull`)
- branches (`git checkout -b`, `git checkout`, `git branch -d`)

Exemples de sortie:

- `git clone https://github.com/org/repo.git`
- `git add . && git commit -m 'feat: add profile script'`

### 5) Docker (`Build-DockerCommand`)

Genere des commandes:

- image build (`docker build -t <tag> .`)
- run (`docker run <image>`)
- container management (`docker ps -a`, `docker stop`, `docker rm`)
- compose (`docker-compose up|down|logs -f`)

Exemples de sortie:

- `docker build -t app:1.0 .`
- `docker-compose up`

## Exemples rapides d'utilisation

- ouvrir le builder avec menu:
  - `builder`
- ouvrir directement un template:
  - `New-CLICommand laravel`
  - `New-CLICommand git`
  - `New-CLICommand docker`

## Bonnes pratiques

- verifier la commande affichee avant execution
- privilegier la copie clipboard pour relire/adapter une commande sensible
- dans Git, valider la branche et le message avant de lancer
- dans Docker/Laravel, verifier que tu es dans le bon repertoire projet

## Limitations connues

- module interactif (s'appuie sur `Read-Host`), donc moins adapte a des scripts non interactifs
- pas de validation profonde des entrees utilisateur (nom package, URL repo, etc.)
- ne remplace pas les wrappers experts des autres modules (`02-git`, `03-laravel`), il les complete

## Fonctions exposees

- `New-CLICommand`
- `Build-LaravelCommand`
- `Build-ComposerCommand`
- `Build-NPMCommand`
- `Build-GitCommand`
- `Build-DockerCommand`

**Attendu**: accelerer la creation de commandes robustes, standardiser la saisie, et reduire les erreurs de syntaxe dans les operations frequentes.
