# Maintenance de wp-starter

La maintenance du starter est assurée par l'éditeur (RepOtz) et son équipe, c'est-à-dire les personnes qui ont le droit d'écriture sur le dépôt. Ce document est public : tout le monde peut le lire et proposer des changements par PR (voir « Proposer un changement »). Pour simplement installer le starter ou créer un site client, voir le `README.md`.

Le rôle de l'équipe : garder le site `wp-starter` à jour, faire suivre le lock (`config/*.json`) et le `CHANGELOG.md`, examiner les PR, puis figer une version que les utilisateurs récupèrent.

## Proposer un changement

1. Forker le dépôt et créer une branche.
2. Faire le changement sur votre propre site `wp-starter`, avec les procédures ci-dessous : `scripts/update.sh` ou `/update` pour une mise à jour, jamais une édition à la main des versions dans `config/*.json`.
3. Lancer `scripts/verify.sh` : il doit afficher `Aucune erreur`.
4. Ouvrir une PR, avec un commit par intention en Conventional Commits en français (`chore(update): …`, `fix(settings): …`, `docs: …`) et une ligne dans le `CHANGELOG.md`.

Ne jamais inclure de zip premium, de `.env`, de mot de passe ni de contenu propre à un client. La fusion, le tag de version et le blueprint restent à la charge de l'équipe.

```
WordPress.org ──▶ /update ou scripts/update.sh ──▶ site wp-starter ──▶ Save as Blueprint
                                  │
                                  ▼
                     config/*.json + CHANGELOG (Git)
```

## Installer le starter à partir du dépôt

Pour maintenir le starter ou proposer un changement, il faut un site relié à Git, avec les scripts. Pour seulement créer des sites clients, le package décrit dans le `README.md` suffit.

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

- Une ligne `✗` est une erreur : la régler avant de continuer (voir « Dépannage » ci-dessous et dans le `README.md`).
- Une ligne `!` est un avertissement. **« autres administrateurs » est à régler avant le blueprint** : ce compte et son mot de passe seraient copiés sur chaque site client. Les autres ne bloquent rien. « installé X, lock Y » veut dire que votre version diffère de celle prévue, souvent parce qu'un zip ou WordPress est plus récent. Rien à corriger.

### Étape 7 : enregistrer le modèle

Dans LocalWP, menu du site `wp-starter` (⋯ ou clic droit) → ***Save as Blueprint*** → nom : `wp-starter <version>`.

## Mettre à jour (mensuel ou avant un nouveau projet)

**Toujours mettre à jour par `scripts/update.sh` ou `/update`, jamais par le bouton de wp-admin.** Le script sauvegarde la base, vérifie le site et écrit les nouvelles versions dans le lock, ce qui permet au dépôt, au blueprint et au site de rester alignés.

Sur le starter, les mises à jour automatiques du cœur sont coupées (`WP_AUTO_UPDATE_CORE` dans `wp-config.php`) pour que sa version ne change pas sans passer par le lock. Il faut donc faire ce cycle régulièrement. `new-site.sh` retire cette constante : les sites clients gardent leurs mises à jour automatiques.

Avec Claude Code, depuis `starter/` (via *Open site shell* du site `wp-starter`, puis `cd ~/Local\ Sites/wp-starter/starter && claude`) :

```
/status     → ce qui est disponible sur WordPress.org, sans rien toucher
/update     → sauvegarde SQL, mises à jour, verify.sh, lock + CHANGELOG, proposition de commit
/release    → vérification finale, tag Git, checklist « Save as Blueprint »
```

Sans Claude Code, les mêmes étapes (le `git push` ne concerne que l'équipe ; sinon, ouvrir une PR) :

```bash
scripts/check-updates.sh          # tableau lock / installé / disponible
scripts/update.sh                 # ou --plugin elementor, --core, --theme
git add -A && git commit -m "chore(update): …" && git push
```

Puis, dans LocalWP : *Save as Blueprint* sur `wp-starter`, et suppression de l'ancien blueprint (menu principal → *Blueprints*). Les sites déjà créés ne changent pas : le blueprint ne sert qu'aux prochains.

Sur un autre poste ou une autre copie du dépôt : `git pull` pour récupérer le lock à jour.

### Traductions

`update.sh` installe les traductions manquantes et met à jour celles du cœur, des extensions et du thème actif à chaque exécution, même si aucune version n'a changé. La langue vient de `config/settings.json` ; les autres langues présentes sur le site ne sont pas touchées. `install.sh` fait la même chose à l'installation, `check-updates.sh` et `verify.sh` signalent ce qui reste à faire.

- « Sans traduction fr_CA : … » est une information : personne n'a publié de traduction dans cette langue pour ces extensions, elles restent en anglais.
- « échec » ou « non vérifiée » est un vrai problème, souvent le réseau ou la licence Elementor Pro (sa traduction vient d'Elementor, pas de WordPress.org). Le reste de la mise à jour continue : relancer `scripts/update.sh`.

Les traductions ne figurent pas dans le lock : si elles seules ont changé, il n'y a rien à commiter, mais le blueprint est à refaire.

WordPress réclame des traductions pour chaque langue installée, même inutilisée (par exemple `fr_FR`, livrée avec certains WordPress). `install.sh` retire donc les langues qui ne servent ni au site, ni à un compte, ni à Polylang, et `verify.sh` signale celles qui restent. `new-site.sh` n'y touche pas : un site client peut en avoir besoin.

### Écart « installé X, lock Y » sans mise à jour disponible

C'est le signe qu'une mise à jour a été faite hors de `update.sh`, par exemple dans wp-admin. `/update` n'a alors rien à appliquer et s'arrête. Pour réaligner le lock :

```bash
scripts/snapshot.sh               # écrit les versions installées dans config/*.json
scripts/verify.sh                 # contrôle complet
```

Ajouter ensuite la ligne au `CHANGELOG.md` (`snapshot.sh` ne l'écrit pas), commiter, puis *Save as Blueprint*.

## Extensions hors WordPress.org (Elementor Pro, Novamira)

Deux extensions ne viennent pas du dépôt WordPress.org et sont déclarées `source: zip` dans `config/plugins.json`. Le dossier `premium/` les accueille toutes les deux, même si une seule est payante.

| | Elementor Pro | Novamira |
|---|---|---|
| Nature | Payant, licence par site | Gratuit (volet Pro optionnel) |
| Où télécharger | [my.elementor.com](https://my.elementor.com/subscriptions/) | [novamira.ai](https://novamira.ai/) uniquement |
| Dans `premium/` | Le zip téléchargé, nom libre | Le zip téléchargé, nom libre |
| `update_check` | `license` | `manual` |
| Mise à jour automatique | Oui, si la licence est activée sur le starter : `update.sh` passe par l'updater Elementor comme pour une extension WordPress.org | Seulement si l'extension embarque son propre updater et le signale à WordPress ; sinon non |
| Mise à jour par zip | Déposer le nouveau zip → `update.sh --plugin elementor-pro` | Déposer le nouveau zip → `update.sh --plugin novamira` |
| Ce qu'affiche `check-updates.sh` sans licence / sans updater | « vérifier chez le fournisseur » + URL | « vérifier chez le fournisseur » + URL |

Logique de `update.sh` pour ces deux-là : s'il trouve dans `premium/` un zip dont la version (lue dans le zip) est plus élevée que la version installée, il l'installe par-dessus (`wp plugin install --force`) ; sinon il tente `wp plugin update <slug>`, qui ne fait quelque chose que si un updater a signalé une nouvelle version. Dans tous les cas, l'absence de mise à jour pour ces extensions ne bloque pas les autres.

Cycle manuel type pour Novamira : `/status` l'affiche « vérifier chez le fournisseur » → aller sur novamira.ai, télécharger la dernière version → déposer le zip dans `premium/` (supprimer l'ancien zip) → `scripts/update.sh --plugin novamira` ou `/update novamira` → le lock et le CHANGELOG sont mis à jour → commit → *Save as Blueprint*.

## Ajouter ou retirer une extension

`/add-plugin <slug>` (ou `<chemin.zip>`), ou à la main : `wp plugin install … --activate`, entrée dans `config/plugins.json`, ligne dans `CHANGELOG.md`, `scripts/verify.sh`, commit, blueprint.

## Modifier un réglage

Éditer `config/settings.json`, appliquer avec `wp eval-file scripts/php/apply-settings.php config/settings.json`, ligne dans `CHANGELOG.md`, commit, blueprint.

## Mettre à niveau les skills WordPress de Claude Code

```bash
scripts/setup-skills.sh          # remplace .claude/skills/ par la version trunk de WordPress/agent-skills
scripts/setup-skills.sh --local  # sans téléchargement : recopie seulement dans app/public/.claude/skills
```

Les skills sont versionnés dans ce dépôt, et `install.sh` comme `setup-skills.sh` les recopient dans `app/public/.claude/skills/` du starter : le blueprint les embarque là où Claude Code les charge, et un site créé depuis le blueprint les a dès sa création. `verify.sh` signale une copie absente ou différente du dépôt. `check-updates.sh` signale quand `trunk` a avancé ; la mise à niveau se fait à `/release`, après relecture du diff.

## Versions et blueprints

- Tag Git `vAAAA.MM` (ex. `v2026.11`), `.2`, `.3` si plusieurs versions dans le mois. Créé par `/release`.
- Blueprint LocalWP nommé pareil : `wp-starter 2026.11`. Un seul blueprint conservé à la fois ; les fichiers vivent dans `~/Library/Application Support/Local/blueprints/` et peuvent être sauvegardés ailleurs si besoin.
- `CHANGELOG.md` relie les deux : chaque version liste les changements de versions d'extensions, les ajouts/retraits et les réglages.

## Package à importer

`scripts/package.sh` fabrique `reports/wp-starter-<version>.zip`, le site prêt à importer dans LocalWP que le `README.md` propose. Il le construit à neuf, à partir du dernier commit et du lock, avec une base temporaire : rien ne vient de la base du site `wp-starter`.

- **Sans Elementor Pro** : il est payant, chacun ajoute son zip. Novamira est inclus, sa licence AGPL-3.0 le permet.
- **Sans clés de sécurité** : WordPress génère les siennes au premier usage.
- **Mot de passe inconnu** de `repotzadmin` : on entre par *WP Admin* (*One-click admin*) dans LocalWP.
- Le script refuse de créer le zip si une version diffère du lock, ou s'il y trouve un `.env`, un dépôt Git, le courriel, une licence ou un chemin de l'ordinateur.

**Toujours importer le zip dans LocalWP avant de le publier.** Ne jamais publier un blueprint à la place : il contient Elementor Pro, sa licence et vos comptes.

## Scripts de maintenance

| Script | Rôle |
|--------|------|
| `scripts/check-updates.sh [--json]` | Interroge WordPress.org et les updaters tiers ; compare au lock ; signale les traductions à mettre à jour. N'installe rien. |
| `scripts/update.sh [--plugin s] [--core] [--theme]` | Sauvegarde SQL → mises à jour → traductions → `verify.sh` → lock → CHANGELOG. |
| `scripts/snapshot.sh` | Réaligne le lock sur ce qui est installé (après une action manuelle dans wp-admin). |
| `scripts/install.sh [--dry-run] [--skip-admin]` | Installe le starter sur un site vierge. `--dry-run` : montre ce qui serait fait. `--skip-admin` : ne touche pas au compte `repotzadmin`. |
| `scripts/package.sh [--version X]` | Fabrique le package à importer (voir « Package à importer »). |
| `scripts/setup-skills.sh [--ref trunk] [--local]` | Met à niveau `.claude/skills/` et le recopie dans `app/public/.claude/skills/`. `--local` : recopie seulement. |
| `scripts/php/*.php` | Logique exécutée dans WordPress via `wp eval-file` (réglages, vérification des mises à jour, traductions, snapshot). |

`verify.sh` et `new-site.sh` sont décrits dans le `README.md`.

## Dépannage

- **Mise à jour ratée** → `update.sh` a exporté la base dans `reports/db-before-update-*.sql` : `wp db import <fichier>`, puis remettre à la main les versions du lock, que `update.sh` n'a pas modifié si la vérification a échoué. `scripts/install.sh` ne le fait pas : il n'installe que ce qui manque et ignore ce qui est déjà en place, même dans une autre version.
  - Extension WordPress.org : `wp plugin install <slug> --version=<version du lock> --force`
  - Elementor Pro, Novamira : `wp plugin install <zip de l'ancienne version> --force`
  - Thème : `wp theme install hello-elementor --version=<version du lock> --force`
  - Cœur : `wp core update --version=<version du lock> --force`

  Terminer par `scripts/verify.sh`, qui signale tout écart restant avec le lock.
- **Elementor Pro « vérifier chez le fournisseur »** dans `check-updates.sh` → licence non activée sur le starter : l'activer dans wp-admin (Elementor → Licence), ou gérer par zip.
- **Novamira « vérifier chez le fournisseur »** → normal si son updater ne signale rien : l'extension n'est pas sur WordPress.org. Télécharger la nouvelle version sur novamira.ai et passer par `premium/`.

| Message | Solution |
|---|---|
| Windows : `$'\r': command not found` | Les fins de ligne ont été converties. Mettre de côté `.env` et les zips, supprimer le dossier `starter`, puis refaire l'étape 2. |
| `WordPress introuvable` | Le dossier `starter` doit être à côté de `app`, pas dedans. S'il est dans `app` : `cd ~/Local\ Sites/wp-starter && mv app/starter starter && cd starter` |
| `mises à jour automatiques du cœur actives` | Sur `wp-starter` seulement, jamais sur un site client : `wp config set WP_AUTO_UPDATE_CORE false --raw` |

Pour les problèmes de shell, de PHP ou de chemin, voir « Dépannage » dans le `README.md`.
