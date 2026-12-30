# wp-starter

Un point de départ WordPress prêt à l'emploi pour [LocalWP](https://localwp.com), par **RepOtz**.

> **Mac** : testé. **Windows et Linux** : instructions fournies, mais **pas encore testées**. Si une étape bloque, [signalez-le](https://github.com/hdouanla/wp-starter/issues) en précisant votre système et le message affiché.

Vous installez le starter **une seule fois** sur votre ordinateur. Vous en faites ensuite un modèle, que LocalWP appelle un **blueprint**. Chaque nouveau site client part de ce modèle, avec les extensions et les réglages déjà en place.

| Je veux… | Aller à |
|---|---|
| Installer le starter pour la première fois | [1. Installer le starter](#1-installer-le-starter-une-seule-fois) |
| Créer un site pour un client | [2. Créer un site client](#2-créer-un-site-client) |
| Mettre un site client en ligne | [3. Avant la mise en ligne](#3-avant-la-mise-en-ligne) |
| Passer à une nouvelle version du starter | [Mises à jour](#mises-à-jour) |
| Régler un problème | [Dépannage](#dépannage) |

## 1. Installer le starter (une seule fois)

### Avant de commencer

- [ ] [LocalWP](https://localwp.com) installé.
- [ ] Git, selon votre système (voir le tableau ci-dessous).
- [ ] Le zip d'**Elementor Pro** (payant), téléchargé depuis [votre compte Elementor](https://my.elementor.com/subscriptions/), et sa licence.
- [ ] Le zip de **Novamira** (gratuit), téléchargé depuis [novamira.ai](https://novamira.ai/) uniquement.

| Système | Préparer Git |
|---|---|
| **Mac** | Taper `git --version` dans le Terminal : macOS propose de l'installer s'il manque. |
| **Windows** | Installer [Git for Windows](https://git-scm.com/downloads/win) dans le dossier proposé par défaut, puis redémarrer LocalWP. Dans les préférences de LocalWP, choisir **Git Bash** comme terminal. Les scripts ne fonctionnent ni dans l'invite de commandes ni dans PowerShell. |
| **Linux** | Installer `git`, `unzip` et `curl`. Sur Ubuntu ou Debian : `sudo apt install git unzip curl` |

Ne décompressez pas les zips et ne les renommez pas. Sur Mac, Safari peut les décompresser tout seul : dans ce cas, décochez Safari → Réglages → Général → « Ouvrir automatiquement les fichiers “fiables” », puis téléchargez-les de nouveau.

### Étape 1 : créer le site dans LocalWP

1. Dans LocalWP, créer un nouveau site (*Create a new site*).
2. Le nommer exactement **`wp-starter`**.
3. Choisir l'environnement **Custom** : PHP **8.2.x**, **nginx**, **MySQL 8**.
4. Choisir un identifiant et un mot de passe temporaires : ce compte sera supprimé à l'étape 5. Ne pas cocher *multisite*.

### Étape 2 : télécharger le starter

Dans LocalWP, sur le site `wp-starter`, cliquer sur ***Open site shell***. Un terminal s'ouvre (Git Bash sous Windows) : **toutes les commandes de cette page se tapent dans cette fenêtre**, pas dans un terminal ordinaire.

```bash
cd ~/Local\ Sites/wp-starter
git clone https://github.com/hdouanla/wp-starter.git starter
cd starter
cp .env.example .env
```

Ouvrir ensuite le fichier `.env` :

| Système | Commande |
|---|---|
| **Mac** | `open -e .env` |
| **Windows** | `notepad .env` |
| **Linux** | `nano .env` (enregistrer : Ctrl+O puis Entrée ; quitter : Ctrl+X) |

Remplacer `admin@repotz.com` par **votre courriel** à la ligne `ADMIN_EMAIL=`, enregistrer et fermer.

### Étape 3 : ajouter les deux zips

Ouvrir le dossier `premium` :

| Système | Commande |
|---|---|
| **Mac** | `open premium` |
| **Windows** | `explorer premium` |
| **Linux** | `xdg-open premium` |

Y glisser les zips d'Elementor Pro et de Novamira. En garder une copie ailleurs, car ils ne sont pas sauvegardés avec le starter.

### Étape 4 : lancer l'installation

```bash
scripts/install.sh
```

À la fin de la section « Compte administrateur », le script affiche l'identifiant `repotzadmin` et son mot de passe. **Notez ce mot de passe tout de suite : il n'est affiché qu'une fois.**

S'il manque un zip, l'installation continue sans cette extension. Ajoutez le zip dans `premium`, puis relancez avec `scripts/install.sh --skip-admin` pour garder le même mot de passe.

### Étape 5 : terminer dans WordPress

1. Ouvrir `/wp-admin/` et se connecter avec **`repotzadmin`**.
2. Dans **Utilisateurs**, supprimer le compte temporaire de l'étape 1. Sinon, il serait copié avec son mot de passe sur chaque site client.
3. Dans LocalWP, sur le site `wp-starter`, choisir `repotzadmin` dans ***One-click admin***.
4. Dans **Elementor → Licence**, activer la licence Elementor Pro. Novamira n'en demande pas en version gratuite.

### Étape 6 : vérifier

```bash
scripts/verify.sh
```

La dernière ligne doit commencer par **`✓ Aucune erreur`**.

- Une ligne `✗` est une erreur : la régler avant de continuer (voir [Dépannage](#dépannage)).
- Une ligne `!` est un avertissement : elle ne bloque rien. « installé X, lock Y » veut dire que votre version diffère de celle prévue, souvent parce qu'un zip ou WordPress est plus récent. Rien à corriger.

### Étape 7 : enregistrer le modèle

Dans LocalWP, menu du site `wp-starter` (⋯ ou clic droit) → ***Save as Blueprint*** → nom : `wp-starter 2026.12.2`.

**Le starter est prêt.** Gardez le site `wp-starter` et son dossier : ils servent à créer les sites clients.

## 2. Créer un site client

### Étape 1 : créer le site

Dans LocalWP : *Create a new site* → *Create from a Blueprint* → choisir `wp-starter` → donner un nom au site.

### Étape 2 : le personnaliser

Cliquer sur *Open site shell* du **nouveau** site (pas celui de `wp-starter`), puis lancer cette commande avec le nom et le courriel du client :

```bash
bash ~/Local\ Sites/wp-starter/starter/scripts/new-site.sh --name "Nom du client" --email contact@client.com
```

Le script affiche un **nouveau mot de passe** pour `repotzadmin`, propre à ce site. Le noter tout de suite. Sans `--email`, le courriel de votre fichier `.env` est utilisé.

### Étape 3 : réactiver Elementor Pro

Dans wp-admin, le message ***License mismatch*** est normal : la licence copiée est liée à l'adresse du starter. Cliquer sur le bouton de ce message, ou passer par **Elementor → Licence**.

Ne pas le faire sur un simple site de test : la licence peut limiter le nombre de sites.

### Étape 4 : construire le site

- **Langues** : lancer l'assistant de Polylang si le site est bilingue.
- **SEO** : faire la première configuration de Yoast. Son alerte sur les robots bloqués est normale jusqu'à la mise en ligne.
- **Données structurées** : compléter `config/snippets/hfcm-jsonld-organisation.html`, puis coller le résultat dans HFCM.
- **Maquettes** : les intégrer avec Novamira.

## 3. Avant la mise en ligne

Une fois les tests terminés :

1. **Autoriser les moteurs de recherche** : Réglages → Lecture, décocher la case qui demande aux moteurs de recherche de ne pas indexer le site.
2. **Cacher la page de connexion** avec WPS Hide Login, déjà installée mais inactive pour ne pas gêner les tests :
   - Extensions → activer **WPS Hide Login**.
   - Réglages → Général, tout en bas : remplacer `login` par une adresse propre au client, difficile à deviner, puis enregistrer.
   - Noter cette adresse et la transmettre au client.
   - L'essayer en navigation privée **avant** de se déconnecter. L'ancienne adresse mène alors à une page 404 : c'est voulu.
3. **Vérifier la licence Elementor Pro** après le passage à l'adresse finale : la réactiver si *License mismatch* réapparaît.

## Mises à jour

**Ne mettez pas à jour le site `wp-starter` vous-même**, ni dans wp-admin, ni avec `scripts/update.sh` ou `/update`. RepOtz vérifie les nouvelles versions, puis les publie ici. Si wp-admin annonce des mises à jour sur ce site, c'est normal.

Pour passer à une nouvelle version du starter :

1. Mettre de côté vos zips et votre fichier `.env`.
2. Supprimer le site `wp-starter` dans LocalWP, puis refaire la [partie 1](#1-installer-le-starter-une-seule-fois) avec des zips à jour. Relancer `install.sh` sur l'ancien site ne suffit pas : il ne change pas les extensions déjà installées.
3. Tester un site créé avec le nouveau blueprint, puis supprimer l'ancien blueprint.

**Vos sites clients ne changent pas.** Ils se mettent à jour séparément, comme n'importe quel site WordPress.

## Dépannage

| Message ou problème | Solution |
|---|---|
| `Commande requise introuvable : wp` | Vous êtes dans un terminal ordinaire. Utiliser *Open site shell* dans LocalWP. |
| Windows : `'scripts' n'est pas reconnu…`, ou `cp` et `~` ne fonctionnent pas | Ce n'est pas Git Bash. Le choisir comme terminal dans les préférences de LocalWP, puis rouvrir *Open site shell*. |
| Windows : LocalWP ne propose pas Git Bash | Réinstaller Git for Windows dans son dossier par défaut (`C:\Program Files\Git`), puis redémarrer LocalWP. |
| Windows : `$'\r': command not found` | Les fins de ligne ont été converties. Mettre de côté `.env` et les zips, supprimer le dossier `starter`, puis refaire l'étape 2. |
| `no such file or directory: scripts/…` | Revenir dans le bon dossier : `cd ~/Local\ Sites/wp-starter/starter` |
| `WordPress introuvable` | Le dossier `starter` doit être à côté de `app`, pas dedans. S'il est dans `app` : `cd ~/Local\ Sites/wp-starter && mv app/starter starter && cd starter` |
| `HTTP injoignable` | Le site est arrêté : le démarrer dans LocalWP (*Start site*). |
| `/wp-admin/` mène à une page 404 | WPS Hide Login est active. Passer par l'adresse choisie (`/login/` par défaut). Adresse oubliée : `wp option get whl_page`, ou `wp plugin deactivate wps-hide-login` pour revenir à la connexion habituelle. |
| Le bouton *WP Admin* ne connecte pas | Choisir `repotzadmin` dans *One-click admin*, dans LocalWP. |
| Mot de passe `repotzadmin` perdu | Dans le shell du site : `wp user update repotzadmin --prompt=user_pass` |
| `mises à jour automatiques du cœur actives` | Sur `wp-starter` seulement, jamais sur un site client : `wp config set WP_AUTO_UPDATE_CORE false --raw` |
| `PHP affiche des messages parasites`, `Failed loading … opcache.so`, `Xdebug requires Zend Engine API`, `Module "imagick" is already loaded` | Un autre PHP (Herd, Homebrew) passe avant celui de LocalWP : voir ci-dessous. |

### Un autre PHP prend la place de celui de LocalWP

Fermer la fenêtre, puis rouvrir *Open site shell* : c'est nécessaire aussi après un changement de version de PHP dans LocalWP. Les scripts choisissent normalement le bon PHP eux-mêmes.

Pour une commande `wp` tapée à la main **sur Mac**, lister les versions installées, puis mettre celle du site en premier :

```bash
ls ~/Library/Application\ Support/Local/lightning-services | grep php
export PATH="$HOME/Library/Application Support/Local/lightning-services/<dossier php>/bin/darwin-arm64/bin:$PATH"
php -v
```

Remplacer `<dossier php>` par le nom affiché, par exemple `php-8.2.29+0`. Sur un Mac Intel, le dossier `darwin-arm64` porte un autre nom. Inutile de désinstaller Herd.

## Référence

### Contenu du starter

| Composant | Détail |
|-----------|--------|
| WordPress | français du Canada (`fr_CA`), fuseau de Toronto |
| Thème | Hello Elementor, avec Twenty Twenty-Five en secours |
| Extensions actives | Elementor, Elementor Pro, Yoast SEO, Header Footer Code Manager (HFCM), Polylang, Connect Polylang for Elementor, Classic Editor, Disable Comments, Site Offline, WPvivid Backup, Novamira |
| Extension inactive | WPS Hide Login, à activer avant la mise en ligne |
| Réglages | permaliens `/%postname%/`, commentaires fermés, site non indexé, contenu d'exemple supprimé, Elementor sans couleurs ni polices par défaut, upload SVG autorisé |
| Compte | `repotzadmin`, avec un mot de passe généré ; barre d'outils masquée sur le site |
| Contenu | aucun : pages, menus et langues se font sur chaque site |

Les versions exactes sont dans `config/plugins.json` et `config/stack.json`, les réglages dans `config/settings.json`.

### Scripts

| Script | Rôle |
|--------|------|
| `scripts/install.sh [--dry-run] [--skip-admin]` | Installe le starter. `--dry-run` : montre ce qui serait fait. `--skip-admin` : ne touche pas au compte `repotzadmin`. |
| `scripts/verify.sh [--quick]` | Contrôle le site sans rien modifier. `--quick` : saute le contrôle des fichiers de WordPress. |
| `scripts/new-site.sh --name … [--email …] [--locale …] [--path …]` | Personnalise un site client. Refuse de s'exécuter sur `wp-starter`. |
| `scripts/new-site.sh --claude-only [--path …]` | Ajoute seulement les outils Claude Code à un site existant, sans toucher à WordPress. |

`new-site.sh` change aussi le nom du site, vide les caches, déconnecte les anciennes sessions, rétablit les mises à jour automatiques de WordPress et retire `.env` et `.git` de la copie du starter héritée du blueprint.

Si votre WordPress est ailleurs que dans `~/Local Sites/wp-starter/app/public`, indiquer son chemin avec `WP_PATH` dans `.env`.

### Avec Claude Code (facultatif)

Les scripts fonctionnent seuls. Si vous utilisez [Claude Code](https://claude.com/claude-code), lancez `claude` depuis le dossier `starter` :

- `/install` : installe le starter, après vous avoir montré ce qui sera fait ;
- `/verify` : contrôle le site et propose les corrections ;
- `/new-site` : personnalise un site client.

Chaque site client reçoit aussi un fichier `CLAUDE.md` et des skills WordPress, pour travailler dessus avec Claude Code.

## Contribuer

Une correction ou une amélioration à proposer ? Voir « Proposer un changement » dans [`MAINTENANCE.md`](MAINTENANCE.md), qui décrit aussi la maintenance du starter.
