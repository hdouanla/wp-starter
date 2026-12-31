# wp-starter

Un point de départ WordPress prêt à l'emploi pour [LocalWP](https://localwp.com), par **RepOtz**.

> **Mac** : testé. **Windows et Linux** : pas encore testés. Si une étape bloque, [signalez-le](https://github.com/hdouanla/wp-starter/issues) en précisant votre système et le message affiché.

Vous installez le starter **une seule fois** sur votre ordinateur. Vous en faites ensuite un modèle, que LocalWP appelle un **blueprint**. Chaque nouveau site client part de ce modèle, avec les extensions et les réglages déjà en place.

| Je veux… | Aller à |
|---|---|
| Installer le starter pour la première fois | [1. Installer le starter](#1-installer-le-starter-une-seule-fois) |
| Créer un site pour un client | [2. Créer un site client](#2-créer-un-site-client) |
| Mettre un site client en ligne | [3. Avant la mise en ligne](#3-avant-la-mise-en-ligne) |
| Passer à une nouvelle version du starter | [Mises à jour](#mises-à-jour) |
| Régler un problème | [Dépannage](#dépannage) |

## 1. Installer le starter (une seule fois)

Aucune commande à taper : tout se fait dans LocalWP et WordPress.

### Avant de commencer

- [ ] [LocalWP](https://localwp.com) installé.
- [ ] Le package **`wp-starter-….zip`**, dans la section *Assets* de la [dernière version](https://github.com/hdouanla/wp-starter/releases/latest). Ne pas prendre « Source code ».
- [ ] Le zip d'**Elementor Pro** (payant), téléchargé depuis [votre compte Elementor](https://my.elementor.com/subscriptions/), et sa licence.

Ne décompressez pas les zips. Sur Mac, Safari peut le faire tout seul : dans ce cas, décochez Safari → Réglages → Général → « Ouvrir automatiquement les fichiers “fiables” », puis téléchargez-les de nouveau.

### Étape 1 : importer le package

1. Glisser `wp-starter-….zip` dans la fenêtre de LocalWP.
2. Nommer le site exactement **`wp-starter`**, garder les réglages proposés et terminer l'importation.

### Étape 2 : ajouter Elementor Pro

Le package contient déjà **Elementor**, la version gratuite. **Elementor Pro** s'ajoute par-dessus : gardez les deux.

1. Dans LocalWP, démarrer le site, puis cliquer sur ***WP Admin***. Vous êtes connecté avec le compte `repotzadmin`, sans mot de passe.
2. **Extensions → Ajouter → Téléverser une extension** : choisir le zip d'Elementor Pro, l'installer et l'activer.
3. **Elementor → Licence** : activer votre licence.

### Étape 3 : enregistrer le modèle

Dans LocalWP, menu du site `wp-starter` (⋯ ou clic droit) → ***Save as Blueprint*** → nom : `wp-starter`, suivi du numéro de version du package.

**Le starter est prêt.** Gardez le site `wp-starter` et son dossier : ils servent à créer les sites clients.

## 2. Créer un site client

### Étape 1 : créer le site

Dans LocalWP : *Create a new site* → *Create from a Blueprint* → choisir `wp-starter` → donner un nom au site.

### Étape 2 : le personnaliser

**Sous Windows, une seule fois :** installer [Git for Windows](https://git-scm.com/downloads/win) dans le dossier proposé, redémarrer LocalWP, puis choisir **Git Bash** comme terminal dans ses préférences. La commande ne fonctionne ni dans l'invite de commandes ni dans PowerShell.

Dans LocalWP, cliquer sur ***Open site shell*** du **nouveau** site (pas celui de `wp-starter`). Un terminal s'ouvre : y coller cette commande, avec le nom et le courriel du client :

```bash
bash ~/Local\ Sites/wp-starter/starter/scripts/new-site.sh --name "Nom du client" --email contact@client.com
```

Le script renouvelle les clés de sécurité et affiche un **mot de passe** pour `repotzadmin`, propre à ce site. **Notez-le tout de suite : il n'est affiché qu'une fois.**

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

**Ne mettez pas à jour le site `wp-starter` vous-même.** RepOtz vérifie les nouvelles versions, puis publie un nouveau package. Si wp-admin annonce des mises à jour sur ce site, c'est normal.

Pour passer à une nouvelle version du starter :

1. Supprimer le site `wp-starter` dans LocalWP.
2. Refaire la [partie 1](#1-installer-le-starter-une-seule-fois) avec le nouveau package et un zip d'Elementor Pro à jour.
3. Tester un site créé avec le nouveau blueprint, puis supprimer l'ancien blueprint.

**Vos sites clients ne changent pas.** Ils se mettent à jour séparément, comme n'importe quel site WordPress.

## Dépannage

| Message ou problème | Solution |
|---|---|
| LocalWP refuse d'importer le zip | Vérifier que c'est bien `wp-starter-….zip` et non « Source code », et qu'il n'a pas été décompressé. |
| Le menu *Licence* d'Elementor est absent | Elementor Pro n'est pas installé : le package ne contient que la version gratuite. Refaire l'étape 2 de l'installation. |
| `Commande requise introuvable : wp` | Vous êtes dans un terminal ordinaire. Utiliser *Open site shell* dans LocalWP. |
| Windows : `'scripts' n'est pas reconnu…`, ou `cp` et `~` ne fonctionnent pas | Ce n'est pas Git Bash. Le choisir comme terminal dans les préférences de LocalWP, puis rouvrir *Open site shell*. |
| Windows : LocalWP ne propose pas Git Bash | Réinstaller Git for Windows dans son dossier par défaut (`C:\Program Files\Git`), puis redémarrer LocalWP. |
| `no such file or directory: scripts/…` | Revenir dans le bon dossier : `cd ~/Local\ Sites/wp-starter/starter` |
| `HTTP injoignable` | Le site est arrêté : le démarrer dans LocalWP (*Start site*). |
| `/wp-admin/` mène à une page 404 | WPS Hide Login est active. Passer par l'adresse choisie (`/login/` par défaut). Adresse oubliée : `wp option get whl_page`, ou `wp plugin deactivate wps-hide-login` pour revenir à la connexion habituelle. |
| Le bouton *WP Admin* ne connecte pas | Choisir `repotzadmin` dans *One-click admin*, dans LocalWP. |
| Mot de passe `repotzadmin` perdu | Dans le shell du site : `wp user update repotzadmin --prompt=user_pass` |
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
| `scripts/verify.sh [--quick]` | Contrôle le site sans rien modifier. `--quick` : saute le contrôle des fichiers de WordPress. |
| `scripts/new-site.sh --name … [--email …] [--locale …] [--path …]` | Personnalise un site client. Refuse de s'exécuter sur `wp-starter`. |
| `scripts/new-site.sh --claude-only [--path …]` | Ajoute seulement les outils Claude Code à un site existant, sans toucher à WordPress. |

`new-site.sh` change aussi le nom du site, renouvelle les clés de sécurité, signale les autres administrateurs, vide les caches, déconnecte les anciennes sessions, rétablit les mises à jour automatiques de WordPress et retire `.env` et `.git` de la copie du starter héritée du blueprint.

Si votre WordPress est ailleurs que dans `~/Local Sites/wp-starter/app/public`, indiquer son chemin avec `WP_PATH` dans `.env`.

### Avec Claude Code (facultatif)

Les scripts fonctionnent seuls. Si vous utilisez [Claude Code](https://claude.com/claude-code), lancez `claude` depuis le dossier `starter` :

- `/verify` : contrôle le site et propose les corrections ;
- `/new-site` : personnalise un site client.

Chaque site client reçoit aussi un fichier `CLAUDE.md` et des skills WordPress, pour travailler dessus avec Claude Code.

## Contribuer

Une correction ou une amélioration à proposer ? Voir « Proposer un changement » dans [`MAINTENANCE.md`](MAINTENANCE.md), qui décrit aussi la maintenance du starter.
