# Maintaining wp-starter

The starter is maintained by its publisher (RepOtz) and its team, meaning the people with write access to the repository. This document is public: anyone can read it and suggest changes through a PR (see "Suggesting a change"). To simply install the starter or create a client site, see the `README.md`.

The team's role: keep the `wp-starter` site up to date, keep the lock (`config/*.json`) and the `CHANGELOG.md` in step, review PRs, then freeze a version for users to download.

The scripts, their messages and the `CHANGELOG.md` are in French. Messages are quoted here exactly as they appear.

## Suggesting a change

1. Fork the repository and create a branch.
2. Make the change on your own `wp-starter` site, using the procedures below: `scripts/update.sh` or `/update` for an update, never a manual edit of the versions in `config/*.json`.
3. Run `scripts/verify.sh`: it must show `Aucune erreur` (no errors).
4. Open a PR, with one commit per intention, as Conventional Commits in French (`chore(update): …`, `fix(settings): …`, `docs: …`), and a line in the `CHANGELOG.md`.

Never include a premium zip, a `.env`, a password or content specific to a client. Merging, the version tag, the package and the blueprint remain the team's responsibility.

```
WordPress.org ──▶ /update or scripts/update.sh ──▶ wp-starter site ──▶ Save as Blueprint
                                  │
                                  ▼
                     config/*.json + CHANGELOG (Git)
```

## Installing the starter from the repository

To maintain the starter or suggest a change, you need a site linked to Git, with the scripts. To only create client sites, the package described in the `README.md` is enough.

### Before you start

- [ ] [LocalWP](https://localwp.com) installed.
- [ ] Git, depending on your system (see the table below).
- [ ] The **Elementor Pro** zip (paid), downloaded from [your Elementor account](https://my.elementor.com/subscriptions/), and its license.
- [ ] The **Novamira** zip (free), downloaded from [novamira.ai](https://novamira.ai/) only.

| System | Preparing Git |
|---|---|
| **Mac** | Type `git --version` in the Terminal: macOS offers to install it if it is missing. |
| **Windows** | Install [Git for Windows](https://git-scm.com/downloads/win) in the suggested default folder, then restart LocalWP. In the LocalWP preferences, choose **Git Bash** as the terminal. The scripts work neither in Command Prompt nor in PowerShell. |
| **Linux** | Install `git`, `unzip` and `curl`. On Ubuntu or Debian: `sudo apt install git unzip curl` |

Do not unzip or rename the zips. On a Mac, Safari may unzip them by itself: if so, uncheck Safari → Settings → General → "Open 'safe' files after downloading", then download them again.

### Step 1: create the site in LocalWP

1. In LocalWP, create a new site (*Create a new site*).
2. Name it exactly **`wp-starter`**.
3. Choose the **Custom** environment: PHP **8.2.x**, **nginx**, **MySQL 8**.
4. Choose a temporary username and password: this account is deleted in step 5. Do not check *multisite*.

### Step 2: download the starter

In LocalWP, on the `wp-starter` site, click ***Open site shell***. A terminal opens (Git Bash on Windows): **type all the commands on this page in that window**, not in an ordinary terminal.

```bash
cd ~/Local\ Sites/wp-starter
git clone https://github.com/hdouanla/wp-starter.git starter
cd starter
cp .env.example .env
```

Then open the `.env` file:

| System | Command |
|---|---|
| **Mac** | `open -e .env` |
| **Windows** | `notepad .env` |
| **Linux** | `nano .env` (save: Ctrl+O then Enter; quit: Ctrl+X) |

Replace `admin@repotz.com` with **your email** on the `ADMIN_EMAIL=` line, save and close.

### Step 3: add the two zips

Open the `premium` folder:

| System | Command |
|---|---|
| **Mac** | `open premium` |
| **Windows** | `explorer premium` |
| **Linux** | `xdg-open premium` |

Drag the Elementor Pro and Novamira zips into it. Keep a copy elsewhere, because they are not saved with the starter.

### Step 4: run the installation

```bash
scripts/install.sh
```

At the end of the "Compte administrateur" (administrator account) section, the script shows the `repotzadmin` username and its password. **Write this password down right away: it is shown only once.**

If a zip is missing, the installation continues without that plugin. Add the zip to `premium`, then run `scripts/install.sh --skip-admin` to keep the same password.

### Step 5: finish in WordPress

1. Open `/wp-admin/` and log in as **`repotzadmin`**.
2. Under **Users** (*Utilisateurs*), delete the temporary account from step 1. Otherwise, it would be copied with its password to every client site.
3. In LocalWP, on the `wp-starter` site, choose `repotzadmin` under ***One-click admin***.
4. Under **Elementor → License** (*Licence*), activate the Elementor Pro license. The free version of Novamira does not need one.

### Step 6: check

```bash
scripts/verify.sh
```

The last line must start with **`✓ Aucune erreur`** (no errors).

- A `✗` line is an error: fix it before going on (see "Troubleshooting" below and in [`HELP.md`](HELP.md)).
- A `!` line is a warning. **`autres administrateurs` (other administrators) must be fixed before the blueprint**: that account and its password would be copied to every client site. The others do not block anything. `installé X, lock Y` (installed X, lock Y) means that your version differs from the expected one, often because a zip or WordPress is more recent. Nothing to fix.

### Step 7: save the template

In LocalWP, open the menu of the `wp-starter` site (⋯ or right-click) → ***Save as Blueprint*** → name: `wp-starter <version>`.

## Updating (monthly, or before a new project)

**Always update with `scripts/update.sh` or `/update`, never with the wp-admin button.** The script backs up the database, checks the site and writes the new versions to the lock, which keeps the repository, the blueprint and the site aligned.

On the starter, automatic core updates are turned off (`WP_AUTO_UPDATE_CORE` in `wp-config.php`) so that its version does not change without going through the lock. This cycle must therefore be done regularly. `new-site.sh` removes this constant: client sites keep their automatic updates.

With Claude Code, from `starter/` (through *Open site shell* on the `wp-starter` site, then `cd ~/Local\ Sites/wp-starter/starter && claude`):

```
/status     → what is available on WordPress.org, without touching anything
/update     → SQL backup, updates, verify.sh, lock + CHANGELOG, suggested commit
/release    → final check, Git tag, package to publish, "Save as Blueprint" checklist
```

Without Claude Code, the same steps (`git push` is for the team only; otherwise, open a PR):

```bash
scripts/check-updates.sh          # lock / installed / available table
scripts/update.sh                 # or --plugin elementor, --core, --theme
git add -A && git commit -m "chore(update): …" && git push
```

Then, in LocalWP: *Save as Blueprint* on `wp-starter`, and delete the old blueprint (main menu → *Blueprints*). Existing sites do not change: the blueprint is only used for the next ones.

On another computer or another copy of the repository: `git pull` to get the current lock.

### Translations

`update.sh` installs missing translations and updates those of the core, the plugins and the active theme on every run, even if no version has changed. The language comes from `config/settings.json`; other languages on the site are left alone. `install.sh` does the same during installation, and `check-updates.sh` and `verify.sh` report what is left to do.

- `Sans traduction fr_CA : …` (no fr_CA translation) is information: nobody has published a translation in that language for these plugins, so they stay in English.
- `échec` (failed) or `non vérifiée` (not checked) is a real problem, often the network or the Elementor Pro license (its translation comes from Elementor, not from WordPress.org). The rest of the update continues: run `scripts/update.sh` again.

Translations are not in the lock: if only they have changed, there is nothing to commit, but the blueprint must be made again.

WordPress asks for translations for every installed language, even unused ones (for example `fr_FR`, which comes with some WordPress installations). `install.sh` therefore removes the languages used neither by the site, nor by an account, nor by Polylang, and `verify.sh` reports any that remain. `new-site.sh` leaves them alone: a client site may need them.

### "installé X, lock Y" with no update available

This means that an update was made outside `update.sh`, for example in wp-admin. `/update` then has nothing to apply and stops. To realign the lock:

```bash
scripts/snapshot.sh               # writes the installed versions to config/*.json
scripts/verify.sh                 # full check
```

Then add the line to the `CHANGELOG.md` (`snapshot.sh` does not write it), commit, and *Save as Blueprint*.

## Plugins outside WordPress.org (Elementor Pro, Novamira)

Two plugins do not come from the WordPress.org directory and are declared `source: zip` in `config/plugins.json`. The `premium/` folder holds both, even though only one is paid.

| | Elementor Pro | Novamira |
|---|---|---|
| Type | Paid, license per site | Free (optional Pro part) |
| Where to download | [my.elementor.com](https://my.elementor.com/subscriptions/) | [novamira.ai](https://novamira.ai/) only |
| In `premium/` | The downloaded zip, any name | The downloaded zip, any name |
| `update_check` | `license` | `manual` |
| Automatic update | Yes, if the license is active on the starter: `update.sh` uses the Elementor updater as it would for a WordPress.org plugin | Only if the plugin has its own updater and reports to WordPress; otherwise no |
| Update by zip | Add the new zip → `update.sh --plugin elementor-pro` | Add the new zip → `update.sh --plugin novamira` |
| What `check-updates.sh` shows without a license / updater | `vérifier chez le fournisseur` (check with the vendor) + URL | `vérifier chez le fournisseur` + URL |

How `update.sh` handles these two: if it finds in `premium/` a zip whose version (read inside the zip) is higher than the installed one, it installs it over the old one (`wp plugin install --force`); otherwise it tries `wp plugin update <slug>`, which only does something if an updater has reported a new version. In all cases, a missing update for these plugins does not block the others.

Typical manual cycle for Novamira: `/status` shows `vérifier chez le fournisseur` → go to novamira.ai and download the latest version → put the zip in `premium/` (delete the old zip) → `scripts/update.sh --plugin novamira` or `/update novamira` → the lock and the CHANGELOG are updated → commit → *Save as Blueprint*.

## Adding or removing a plugin

`/add-plugin <slug>` (or `<path.zip>`), or by hand: `wp plugin install … --activate`, an entry in `config/plugins.json`, a line in `CHANGELOG.md`, `scripts/verify.sh`, commit, blueprint.

## Changing a setting

Edit `config/settings.json`, apply it with `wp eval-file scripts/php/apply-settings.php config/settings.json`, add a line to `CHANGELOG.md`, commit, blueprint.

## Upgrading the WordPress skills for Claude Code

```bash
scripts/setup-skills.sh          # replaces .claude/skills/ with the trunk version of WordPress/agent-skills
scripts/setup-skills.sh --local  # no download: only copies them again to app/public/.claude/skills
```

The skills are versioned in this repository, and both `install.sh` and `setup-skills.sh` copy them to the starter's `app/public/.claude/skills/`: the blueprint carries them where Claude Code loads them, and a site created from the blueprint has them from the start. `verify.sh` reports a copy that is missing or differs from the repository. `check-updates.sh` reports when `trunk` has moved forward; the upgrade is done at `/release`, after reviewing the diff.

## Versions and blueprints

- Git tag `vYYYY.MM` (e.g. `v2026.11`), then `.2`, `.3` if there are several versions in the month. Created by `/release`.
- LocalWP blueprint with the same name: `wp-starter 2026.11`. Only one blueprint is kept at a time; on a Mac, the files are in `~/Library/Application Support/Local/blueprints/` and can be backed up elsewhere if needed.
- `CHANGELOG.md` links the two: each version lists the plugin version changes, the additions and removals, and the settings.

## Package to import

`scripts/package.sh` builds `reports/wp-starter-<version>.zip`, the ready-to-import LocalWP site offered in the `README.md`. It builds it from scratch, from the latest commit and the lock, with a temporary database: nothing comes from the database of the `wp-starter` site.

- **Without Elementor Pro**: it is paid, so everyone adds their own zip. Novamira is included, as its AGPL-3.0 license allows.
- **Without security keys**: WordPress generates its own on first use.
- **Unknown password** for `repotzadmin`: you get in through *WP Admin* (*One-click admin*) in LocalWP.
- The script refuses to create the zip if a version differs from the lock, or if it finds a `.env`, a Git repository, the email, a license or a path from the computer in it.

**Always import the zip into LocalWP before publishing it.** Never publish a blueprint instead: it contains Elementor Pro, its license and your accounts.

## Maintenance scripts

| Script | Role |
|--------|------|
| `scripts/check-updates.sh [--json]` | Queries WordPress.org and third-party updaters; compares with the lock; reports translations to update. Installs nothing. |
| `scripts/update.sh [--plugin s] [--core] [--theme]` | SQL backup → updates → translations → `verify.sh` → lock → CHANGELOG. |
| `scripts/snapshot.sh` | Realigns the lock with what is installed (after a manual action in wp-admin). |
| `scripts/install.sh [--dry-run] [--skip-admin]` | Installs the starter on a blank site. `--dry-run`: shows what would be done. `--skip-admin`: leaves the `repotzadmin` account alone. |
| `scripts/package.sh [--version X]` | Builds the package to import (see "Package to import"). |
| `scripts/setup-skills.sh [--ref trunk] [--local]` | Upgrades `.claude/skills/` and copies it to `app/public/.claude/skills/`. `--local`: only copies. |
| `scripts/php/*.php` | Logic run inside WordPress through `wp eval-file` (settings, update check, translations, snapshot). |

`verify.sh` and `new-site.sh` are described in [`HELP.md`](HELP.md#reference).

## Troubleshooting

- **Failed update** → `update.sh` exported the database to `reports/db-before-update-*.sql`: run `wp db import <file>`, then restore the lock versions by hand; `update.sh` did not change the lock if the check failed. `scripts/install.sh` does not do this: it only installs what is missing and ignores what is already there, even in another version.
  - WordPress.org plugin: `wp plugin install <slug> --version=<lock version> --force`
  - Elementor Pro, Novamira: `wp plugin install <zip of the old version> --force`
  - Theme: `wp theme install hello-elementor --version=<lock version> --force`
  - Core: `wp core update --version=<lock version> --force`

  Finish with `scripts/verify.sh`, which reports any remaining difference from the lock.
- **Elementor Pro `vérifier chez le fournisseur`** in `check-updates.sh` → the license is not active on the starter: activate it in wp-admin (Elementor → License), or manage it by zip.
- **Novamira `vérifier chez le fournisseur`** → normal if its updater reports nothing: the plugin is not on WordPress.org. Download the new version from novamira.ai and use `premium/`.

| Message | Solution |
|---|---|
| Windows: `$'\r': command not found` | The line endings were converted. Set `.env` and the zips aside, delete the `starter` folder, then repeat step 2. |
| `WordPress introuvable` (WordPress not found) | The `starter` folder must be next to `app`, not inside it. If it is in `app`: `cd ~/Local\ Sites/wp-starter && mv app/starter starter && cd starter` |
| `mises à jour automatiques du cœur actives` (automatic core updates are on) | On `wp-starter` only, never on a client site: `wp config set WP_AUTO_UPDATE_CORE false --raw` |

For shell, PHP or path problems, see [`HELP.md`](HELP.md).
