#!/usr/bin/env bash
# Personnalise un site client fraîchement créé dans LocalWP à partir du blueprint wp-starter :
# nouveau mot de passe admin, nom du site, courriel, caches purgés.
#
# À lancer depuis « Open site shell » du NOUVEAU site (LocalWP se place dans app/public) :
#   bash ~/Local\ Sites/wp-starter/starter/scripts/new-site.sh --name "Nom du client" [--email x@y.com] [--locale en_CA]
# Ou en précisant le site :
#   scripts/new-site.sh --path ~/Local\ Sites/client-x/app/public --name "Client X"
#
# Réparer seulement les outils Claude Code d'un site existant (sans toucher à WordPress) :
#   scripts/new-site.sh --claude-only [--path …/app/public]
#
# Refuse de s'exécuter sur le site starter lui-même (sauf --force).

NAME=""; EMAIL=""; LOCALE=""; TARGET="$PWD"; FORCE=0; CLAUDE_ONLY=0
while (( $# )); do
  case "$1" in
    --name) NAME="$2"; shift ;;
    --email) EMAIL="$2"; shift ;;
    --locale) LOCALE="$2"; shift ;;
    --path) TARGET="$2"; shift ;;
    --force) FORCE=1 ;;
    --claude-only) CLAUDE_ONLY=1 ;;
    *) echo "Unknown option: $1" >&2; exit 1 ;;
  esac
  shift
done
[[ -z "$NAME" && $CLAUDE_ONLY -eq 0 ]] && { echo "Usage: new-site.sh --name \"Client name\" [--email ...] [--locale ...] [--path ...]" >&2; exit 1; }

export WP_PATH="$TARGET"
(( CLAUDE_ONLY )) && export WPS_FILES_ONLY=1
# shellcheck disable=SC1091
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

STARTER_WP="$(cd "$STARTER_ROOT/../app/public" 2>/dev/null && pwd || true)"
if [[ -n "$STARTER_WP" && "$WP_PATH" == "$STARTER_WP" && $FORCE -eq 0 ]]; then
  die "This WordPress is the starter site ($WP_PATH). Run this from the new site's shell, or use --force."
fi

# --- Outils Claude Code du site -----------------------------------------------
# Avant toute commande WordPress : une erreur wp-cli plus bas (set -e) ne doit pas empêcher la copie.
# Skills dans app/public/.claude/skills : c'est là qu'on lance Claude Code, et il ne remonte pas
# les .claude/ parents hors d'un dépôt Git. CLAUDE.md commun à la racine du site : Claude Code
# lit les CLAUDE.md de tous les dossiers parents ; app/public/CLAUDE.md reste libre pour le mandat.
# Rien n'est écrasé ; un échec n'arrête pas le script.
SITE_DIR="$(dirname "$(dirname "$WP_PATH")")"
install_claude_tools() {
  local src="$STARTER_ROOT/.claude/skills" dst="$WP_PATH/.claude/skills" label="${NAME:-$(basename "$SITE_DIR")}"
  if [[ "$WP_PATH" != */app/public || "$(basename "$SITE_DIR")" == "wp-starter" ]]; then
    warn "Claude Code tools: $WP_PATH is not the app/public of a client site, nothing copied"
    return 0
  fi
  local rc=0
  copy_skills_to "$WP_PATH" || rc=$?
  case "$rc" in
    0) ok "Claude Code skills copied to app/public/.claude/skills (agent-skills@$(cat "$dst/.agent-skills-commit" 2>/dev/null || echo '?'))" ;;
    2) warn "Skills missing from $src: nothing to copy" ;;
    *) warn "Claude Code skills: copy failed to $dst" ;;
  esac
  # Ancien emplacement (racine du site) : non chargé depuis app/public, on le signale.
  [[ -d "$SITE_DIR/.claude/skills" ]] && info "$SITE_DIR/.claude/skills also exists (old location): it can be deleted"

  if [[ -e "$SITE_DIR/CLAUDE.md" ]]; then
    info "Site CLAUDE.md already there: kept"
  elif [[ ! -f "$CONFIG_DIR/client/CLAUDE.md" ]]; then
    warn "Template $CONFIG_DIR/client/CLAUDE.md missing: site CLAUDE.md not created"
  elif { printf '# %s\n\n' "$label"; cat "$CONFIG_DIR/client/CLAUDE.md"; } > "$SITE_DIR/CLAUDE.md"; then
    ok "CLAUDE.md created at the root of the site"
  else
    warn "Site CLAUDE.md: write failed"
  fi
}

if (( CLAUDE_ONLY )); then
  title "wp-starter · Claude Code tools"
  install_claude_tools
  exit 0
fi

title "wp-starter · new site: $NAME"
install_claude_tools
info "WordPress: $WP_PATH ($(wpc option get home))"

# --- Identité ---------------------------------------------------------------
wpc option update blogname "$NAME" >/dev/null
ok "Site name: $NAME"
ADMIN_LOGIN="$(json_get "$CONFIG_DIR/settings.json" '$d["admin"]["user_login"]')"
# Sans --email ni .env (site issu du package) : on garde l'adresse actuelle plutôt que d'en imposer une.
EMAIL="${EMAIL:-${ADMIN_EMAIL:-$(wpc option get admin_email)}}"
[[ "$EMAIL" != *.invalid ]] || warn "No real email: run again with --email, otherwise password recovery will not work."
wpc option update admin_email "$EMAIL" >/dev/null
wpc option delete new_admin_email >/dev/null 2>&1 || true
ok "Admin email: $EMAIL"

# --- Compte admin : nouveau mot de passe --------------------------------------
PASS="$(gen_password)"
if wpc user get "$ADMIN_LOGIN" --field=ID >/dev/null 2>&1; then
  wpc user update "$ADMIN_LOGIN" --user_pass="$PASS" --user_email="$EMAIL" >/dev/null
  ok "$ADMIN_LOGIN: new password generated"
else
  wpc user create "$ADMIN_LOGIN" "$EMAIL" --role=administrator --user_pass="$PASS" >/dev/null
  ok "$ADMIN_LOGIN created"
fi
wpc user meta update "$ADMIN_LOGIN" show_admin_bar_front false >/dev/null
# Invalider les sessions héritées du blueprint
wpc user session destroy "$ADMIN_LOGIN" --all >/dev/null 2>&1 || true

# --- Clés de sécurité -------------------------------------------------------
# Le blueprint copie wp-config.php : sans cela, tous les sites clients auraient les mêmes clés.
if wpc config shuffle-salts >/dev/null; then
  ok "Security keys renewed"
else
  warn "Security keys: renewal failed, run wp config shuffle-salts"
fi

# --- Autres administrateurs hérités du blueprint ------------------------------
OTHER_ADMINS="$(wpc user list --role=administrator --field=user_login | grep -vxF -- "$ADMIN_LOGIN" || true)"
[[ -z "$OTHER_ADMINS" ]] || warn "Other administrators, with the starter's password: ${OTHER_ADMINS//$'\n'/, } (delete them under Users)"

# --- Langue (optionnel) -----------------------------------------------------
if [[ -n "$LOCALE" ]]; then
  wpc language core install "$LOCALE" --activate >/dev/null 2>&1 && ok "Language: $LOCALE" || warn "Language $LOCALE: installation failed"
fi

# --- Mises à jour automatiques ----------------------------------------------
# Coupées sur le starter seulement : un site client doit recevoir ses correctifs de sécurité.
if wpc config has WP_AUTO_UPDATE_CORE 2>/dev/null; then
  wpc config delete WP_AUTO_UPDATE_CORE >/dev/null
fi
ok "Automatic core updates: on"

# --- Caches et transients ---------------------------------------------------
wpc transient delete --all >/dev/null 2>&1 || true
wpc cache flush >/dev/null 2>&1 || true
wpc elementor flush-css >/dev/null 2>&1 && ok "Elementor CSS regenerated" || true
wpc rewrite flush >/dev/null 2>&1 || true
ok "Transients and caches cleared"

# --- Copie du dépôt starter héritée du blueprint ------------------------------
# Le blueprint embarque starter/ : on garde les skills et les scripts, mais pas le .env
# (licences, WP_PATH du starter) ni le .git (un push partirait vers le dépôt du starter).
# Jamais sur le vrai dépôt : ni le dépôt qui exécute ce script, ni le site wp-starter, ni un lien.
SITE_STARTER="$SITE_DIR/starter"
if [[ -d "$SITE_STARTER" && ! -L "$SITE_STARTER" && "$(basename "$SITE_DIR")" != "wp-starter" \
      && "$(cd "$SITE_STARTER" && pwd -P)" != "$(cd "$STARTER_ROOT" && pwd -P)" ]]; then
  [[ -f "$SITE_STARTER/.env" ]] && rm -f "$SITE_STARTER/.env" && ok "starter/.env inherited from the blueprint removed"
  if [[ -d "$SITE_STARTER/.git" ]]; then
    if grep -q 'wp-starter' "$SITE_STARTER/.git/config" 2>/dev/null; then
      if rm -rf "$SITE_STARTER/.git"; then
        ok "starter/.git inherited from the blueprint removed"
      else
        warn "starter/.git: removal failed"
      fi
    else
      warn "starter/.git kept: it is not a copy of the wp-starter repository"
    fi
  fi
fi

# --- Rappel : indexation ----------------------------------------------------
warn "blog_public = $(wpc option get blog_public) — leave it at 0 during development; set it to 1 when going live."

echo
echo "   ${C_BOLD}Site:${C_RESET} $(wpc option get home)/wp-admin/"
echo "   ${C_BOLD}Username:${C_RESET} $ADMIN_LOGIN"
echo "   ${C_BOLD}Password:${C_RESET} $PASS"
echo "   (shown only once)"
