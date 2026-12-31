# wp-starter help

To install the starter or create a client site, see the [`README.md`](README.md).

- [Troubleshooting](#troubleshooting)
- [Reference](#reference): contents of the starter, scripts, Claude Code

## Troubleshooting

The script messages are in French: they are quoted here exactly as they appear.

| Message or problem | Solution |
|---|---|
| LocalWP refuses to import the zip | Check that it is `wp-starter-….zip` and not "Source code", and that it has not been unzipped. |
| The Elementor *License* (*Licence*) menu is missing | Elementor Pro is not installed: the package only includes the free version. Repeat [step 2 of the installation](README.md#step-2-add-elementor-pro). |
| `Commande requise introuvable : wp` (required command not found) | You are in an ordinary terminal. Use *Open site shell* in LocalWP. |
| Windows: `'scripts' is not recognized…`, or `cp` and `~` do not work | This is not Git Bash. Choose it as the terminal in the LocalWP preferences, then reopen *Open site shell*. |
| Windows: LocalWP does not offer Git Bash | Reinstall Git for Windows in its default folder (`C:\Program Files\Git`), then restart LocalWP. |
| `no such file or directory: scripts/…` | Go back to the right folder: `cd ~/Local\ Sites/wp-starter/starter` |
| `HTTP injoignable` (site unreachable) | The site is stopped: start it in LocalWP (*Start site*). |
| `/wp-admin/` leads to a 404 page | WPS Hide Login is active. Use the address you chose (`/login/` by default). Forgotten address: `wp option get whl_page`, or `wp plugin deactivate wps-hide-login` to go back to the usual login page. |
| The *WP Admin* button does not log you in | Choose `repotzadmin` under *One-click admin*, in LocalWP. |
| Lost `repotzadmin` password | In the site shell: `wp user update repotzadmin --prompt=user_pass` |
| `PHP affiche des messages parasites` (unexpected PHP output), `Failed loading … opcache.so`, `Xdebug requires Zend Engine API`, `Module "imagick" is already loaded` | Another PHP (Herd, Homebrew) comes before the LocalWP one: see below. |

### Another PHP takes the place of the LocalWP one

Close the window, then reopen *Open site shell*: this is also needed after changing the PHP version in LocalWP. The scripts normally pick the right PHP by themselves.

For a `wp` command typed by hand **on a Mac**, list the installed versions, then put the site's version first:

```bash
ls ~/Library/Application\ Support/Local/lightning-services | grep php
export PATH="$HOME/Library/Application Support/Local/lightning-services/<php folder>/bin/darwin-arm64/bin:$PATH"
php -v
```

Replace `<php folder>` with the name shown, for example `php-8.2.29+0`. On an Intel Mac, the `darwin-arm64` folder has another name. There is no need to uninstall Herd.

## Reference

### Contents of the starter

| Component | Details |
|-----------|--------|
| WordPress | Canadian French (`fr_CA`), Toronto time zone |
| Theme | Hello Elementor, with Twenty Twenty-Five as a fallback |
| Active plugins | Elementor, Elementor Pro (to be added, not in the package), Yoast SEO, Header Footer Code Manager (HFCM), Polylang, Connect Polylang for Elementor, Classic Editor, Disable Comments, Site Offline, WPvivid Backup, Novamira |
| Inactive plugin | WPS Hide Login, to be activated before going live |
| Settings | `/%postname%/` permalinks, comments closed, site not indexed, sample content removed, Elementor without default colors or fonts, SVG upload allowed |
| Account | `repotzadmin`, with a generated password; toolbar hidden on the site |
| Content | none: pages, menus and languages are set up on each site |

The exact versions are in `config/plugins.json` and `config/stack.json`, the settings in `config/settings.json`.

### Scripts

| Script | Role |
|--------|------|
| `scripts/verify.sh [--quick]` | Checks the site without changing anything. `--quick`: skips the check of the WordPress files. |
| `scripts/new-site.sh --name … [--email …] [--locale …] [--path …]` | Personalizes a client site. Refuses to run on `wp-starter`. |
| `scripts/new-site.sh --claude-only [--path …]` | Only adds the Claude Code tools to an existing site, without touching WordPress. |

`new-site.sh` also changes the site name, renews the security keys, reports other administrators, clears the caches, logs out old sessions, restores automatic WordPress updates, and removes `.env` and `.git` from the copy of the starter inherited from the blueprint.

If your WordPress is not in `~/Local Sites/wp-starter/app/public`, set its path with `WP_PATH` in `.env`.

### With Claude Code (optional)

The scripts work on their own. If you use [Claude Code](https://claude.com/claude-code), run `claude` from the `starter` folder:

- `/verify`: checks the site and suggests fixes;
- `/new-site`: personalizes a client site.

Each client site also receives a `CLAUDE.md` file and WordPress skills, so you can work on it with Claude Code.
