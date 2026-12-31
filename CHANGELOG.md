# Changelog — wp-starter

Une section par jour (`## AAAA-MM-JJ`), renommée « version — date » à la clôture (`/release`). Les lignes de versions sont écrites par `scripts/update.sh` ; les ajouts, retraits et réglages à la main.

<!-- nouvelles entrées sous cette ligne (ne pas déplacer : update.sh insère ici) -->

## 2026.12.4 — 2026-12-30

- Documentation publique en anglais : `README.md`, `MAINTENANCE.md` et `.env.example`. Les messages des scripts sont aussi en anglais ; le site installé reste en français
- Correctif : 26 fichiers du cœur (module `php-ai-client`) manquaient dans le package 2026.12.3, leurs noms étant coupés par `wp core download`. `package.sh` part de l'archive zip officielle et refuse un cœur qui ne passe pas `wp core verify-checksums`. Pour réparer un site issu de ce package : `wp core update --version=7.2 --force`
- `README.md` raccourci : le dépannage et la référence passent dans `HELP.md` ; le téléchargement renvoie à la section *Releases*

## 2026.12.3 — 2026-12-30

- Nouveau : package `wp-starter-<version>.zip` à importer dans LocalWP, sans Git ni Terminal. Il ne contient pas Elementor Pro, que chacun ajoute avec sa licence. Fabriqué par `scripts/package.sh`, publié avec chaque version par `/release`
- `new-site.sh` renouvelle les clés de sécurité de `wp-config.php` (elles étaient communes à tous les sites d'un même blueprint), signale les autres administrateurs et n'impose plus `admin@repotz.com` quand aucun courriel n'est fourni
- `README.md` : installation par le package ; l'installation à partir du dépôt passe dans `MAINTENANCE.md`. Instructions pour Windows (Git Bash) et Linux, pas encore testées sur ces systèmes
- `.gitattributes` : fins de ligne LF sur tous les systèmes, pour que Git for Windows ne brise pas les scripts

## 2026.12.2 — 2026-12-30

- WPS Hide Login : installée mais inactive par défaut (elle envoyait `/wp-admin/` et le bouton *WP Admin* de LocalWP vers une page 404). À activer et à configurer sur chaque site après les tests, voir `README.md` ; `verify.sh` signale si elle est active sur le starter
- Environnement LocalWP : PHP 8.2.35 → 8.2.36

## 2026.12 — 2026-12-30

- Elementor 4.3.6 → 4.4.6
- Elementor Pro 4.3.3 → 4.4.5
- Yoast SEO 28.8 → 29.1
- Header Footer Code Manager 1.1.46 → 1.1.47
- Polylang 3.9.1 → 3.9.3
- Connect Polylang for Elementor 2.5.5 → 2.6.0
- Disable Comments 2.9.1 → 2.9.3
- WPvivid Backup Plugin 0.9.139 → 0.9.141
- Novamira 1.12.14 → 2.0.6
- WordPress 7.1.4 → 7.2
- Ajout : Site Offline 1.5.7 (activé, mode maintenance éteint par défaut)
- Ajout : WPS Hide Login 1.9.25 (activé ; la connexion passe par `/login/`, `/wp-login.php` répond 404 — adresse à personnaliser sur chaque site client)
- `verify.sh` contrôle l'adresse de connexion réelle (`wp_login_url()`) plutôt que `/wp-login.php`
- Skills copiés dans `app/public/.claude/skills/` du starter, donc embarqués par le blueprint : un site créé depuis le blueprint les a sans attendre `new-site.sh`. Copie faite par `install.sh` et `setup-skills.sh` (nouvelle option `--local` : recopie sans téléchargement), contrôlée par `verify.sh`
- Correctif : les traductions du cœur, des extensions et du thème sont installées et mises à jour à chaque `update.sh`, même sans changement de version, et par `install.sh`, dans la langue de `settings.json`. Les échecs et les extensions sans traduction sont signalés au lieu d'un succès systématique ; `verify.sh` et `check-updates.sh` avertissent quand il en reste à mettre à jour
- `install.sh` retire les langues inutilisées (ex. `fr_FR`), pour lesquelles wp-admin réclamait des traductions ; `verify.sh` les signale
- Correctif : `install.sh` ne s'arrête plus avant la fin quand `ADMIN_EMAIL` est déjà utilisé par le compte créé avec le site LocalWP (`repotzadmin` et les skills manquaient) ; ce compte reçoit une adresse neutre. `verify.sh` signale tout administrateur autre que `repotzadmin`
- Correctif : les nouveaux thèmes par défaut de WordPress qui ne s'appellent pas « twenty… » (Ipsum, livré avec 7.2) sont supprimés par `install.sh` ; `verify.sh` signale tout thème en trop
- Skills : agent-skills 7374e6f → e6d9f2b (vérification des outils MCP exposés par les abilities, règles plus strictes pour l'annotation `destructive`)

## 2026.11.3 — 2026-11-06

- Hello Elementor 3.5.1 → 3.5.2 (mis à jour hors `update.sh`, lock resynchronisé par `snapshot.sh`)
- `new-site.sh` : skills copiés dans `app/public/.claude/skills/` (Claude Code ne remonte pas les `.claude/` parents hors d'un dépôt Git), avant les commandes WordPress pour qu'une erreur WP-CLI ne bloque plus la copie ; option `--claude-only` pour équiper un site existant sans `wp`
- Skills : agent-skills eff3785 → 7374e6f (nouveau `wp-ability-development` ; `wordpress-router` y oriente la conception des abilities)
- `new-site.sh` copie les skills dans `<site>/.claude/skills/` et crée `<site>/CLAUDE.md` (gabarit `config/client/CLAUDE.md`), hors du dossier public

## 2026.11.2 — 2026-11-02

- Skills : agent-skills 55cd0f7 → eff3785 (aucune instruction modifiée, seul le marqueur de version change)
- Elementor 4.3.5 → 4.3.6
- Environnement LocalWP : PHP 8.2.29 → 8.2.35
- Documentation : maintenance déplacée du `README.md` vers `MAINTENANCE.md`, marche à suivre pour proposer une PR
- Zips premium : plus besoin de les renommer, l'extension et sa version sont lues dans le zip (`zip_glob` retiré du lock)
- Réglage : barre d'outils masquée sur le site pour les comptes existants (`install.sh`, `new-site.sh`, contrôle dans `verify.sh`)
- Réglage : Disable Comments activé partout par défaut (`settings.json`, contrôle dans `verify.sh`)
- Skills : version signalée par `check-updates.sh`, mise à niveau relue à `/release`, présence contrôlée par `verify.sh`
- `new-site.sh` retire le `.env` et le `.git` de la copie `starter/` héritée du blueprint

## 2026.11 — 2026-11-02

- Elementor Pro 4.3.2 → 4.3.3
- Yoast SEO 28.7 → 28.8
- Polylang 3.8.11 → 3.9.1
- Disable Comments 2.9.0 → 2.9.1
- WPvivid Backup Plugin 0.9.136 → 0.9.139
- Novamira 1.12.9 → 1.12.14
- WordPress 7.1.3 → 7.1.4
- Réglage : mises à jour automatiques du cœur coupées sur le starter (`WP_AUTO_UPDATE_CORE`), rétablies par `new-site.sh` sur les sites clients
- `verify.sh` et `check-updates.sh` signalent l'écart de version du cœur avec le lock
- Correctif : `verify.sh` ne signale plus à tort `elementor` comme extension hors lock
- Correctif : `update.sh` n'écrit plus deux sections du même jour dans le CHANGELOG
- Scripts : priorité au PHP de LocalWP quand le `~/.zshrc` remet un autre PHP devant (Herd, Homebrew), arrêt si PHP pollue la sortie standard
- Correctif : `install.sh --dry-run` et `check-updates.sh --json` ne plantent plus sur `wp eval-file`
- Correctif : `check-updates.sh` n'affiche plus « Tout est à jour » quand des éléments manquent
- Dépôt déplacé vers `hdouanla/wp-starter`
- Documentation : parcours d'installation précisé (zips, licences, résultat attendu de `verify.sh`), nom du blueprint à jour

## 2026.10 — 2026-10-18

Version initiale du package, alignée sur le site LocalWP `wp-starter` existant.

- WordPress 7.1.3 (fr_CA), PHP 8.2.29, MySQL 8.4.0, nginx 1.26.1
- Thème : Hello Elementor 3.5.1
- Extensions : Elementor 4.3.5 · Elementor Pro 4.3.2 · Yoast SEO 28.7 · Header Footer Code Manager 1.1.46 · Polylang 3.8.11 · Connect Polylang for Elementor 2.5.5 · Classic Editor 1.7.0 · Disable Comments 2.9.0 · WPvivid Backup 0.9.136 · Novamira 1.12.9
- Réglages figés dans `config/settings.json` (fr_CA, America/Toronto, permaliens, commentaires fermés, non indexé, contenu d'exemple supprimé, Elementor sans couleurs/polices par défaut)
- Compte `repotzadmin`, mot de passe généré
- Procédures Claude Code : `/status`, `/update`, `/verify`, `/install`, `/add-plugin`, `/release`, `/new-site`
- Skills `.claude/skills/` : WordPress/agent-skills@55cd0f7
