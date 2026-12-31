#!/usr/bin/env bash
# Installation complète du starter sur un WordPress vierge (site LocalWP fraîchement créé).
# Idempotent : relançable sans casser ce qui est déjà en place.
#
# Usage : scripts/install.sh [--skip-admin] [--dry-run]
#   --skip-admin  ne crée pas / ne réinitialise pas le compte repotzadmin
#   --dry-run     affiche ce qui serait fait pour les réglages, sans installer

# shellcheck disable=SC1091
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

SKIP_ADMIN=0; DRY_RUN=0
for a in "$@"; do
  case "$a" in
    --skip-admin) SKIP_ADMIN=1 ;;
    --dry-run) DRY_RUN=1 ;;
    *) die "Unknown option: $a" ;;
  esac
done

title "wp-starter · installation"
info "WordPress: $WP_PATH"
wpc core is-installed || die "WordPress is not installed in $WP_PATH (create the site in LocalWP first)."
info "Version: $(wpc core version)"

# --- 1. Langue ---------------------------------------------------------------
title "Language"
LOCALE="$(json_get "$CONFIG_DIR/settings.json" '$d["language"]["locale"]')"
if [[ "$(wpc language core list --status=active --field=language)" == "$LOCALE" ]]; then
  ok "$LOCALE already active"
else
  (( DRY_RUN )) || wpc language core install "$LOCALE" --activate
  ok "$LOCALE installed and activated"
fi

# --- 2. Thème ----------------------------------------------------------------
title "Theme"
THEME_SLUG="$(json_get "$CONFIG_DIR/stack.json" '$d["theme"]["slug"]')"
THEME_VER="$(json_get "$CONFIG_DIR/stack.json" '$d["theme"]["version"]')"
if wpc theme is-installed "$THEME_SLUG"; then
  ok "$THEME_SLUG already installed ($(wpc theme get "$THEME_SLUG" --field=version))"
else
  (( DRY_RUN )) || wpc theme install "$THEME_SLUG" --version="$THEME_VER"
  ok "$THEME_SLUG $THEME_VER installed"
fi
(( DRY_RUN )) || wpc theme activate "$THEME_SLUG" >/dev/null
ok "$THEME_SLUG active"

# --- 3. Extensions -----------------------------------------------------------
title "Plugins"
# Suppression des extensions indésirables fournies par défaut
while IFS= read -r slug; do
  [[ -z "$slug" ]] && continue
  if wpc plugin is-installed "$slug" 2>/dev/null; then
    (( DRY_RUN )) || wpc plugin delete "$slug" >/dev/null
    ok "deleted: $slug"
  fi
done < <(php -r '$d=json_decode(file_get_contents($argv[1]),true); foreach(($d["remove_if_present"]??[]) as $s) echo $s,"\n";' "$CONFIG_DIR/plugins.json")

MISSING_PREMIUM=()
while IFS= read -r slug; do
  [[ -z "$slug" ]] && continue
  name="$(plugin_field "$slug" name)"
  version="$(plugin_field "$slug" version)"
  source="$(plugin_field "$slug" source)"
  activate="$(plugin_field "$slug" activate)"

  if wpc plugin is-installed "$slug"; then
    ok "$name already installed ($(wpc plugin get "$slug" --field=version))"
  else
    case "$source" in
      wporg)
        (( DRY_RUN )) || wpc plugin install "$slug" --version="$version" >/dev/null
        ok "$name $version installed from WordPress.org"
        ;;
      zip)
        zip="$(premium_zip_for "$slug")"
        if [[ -z "$zip" ]]; then
          warn "$name: no zip for this plugin in premium/ — skipped"
          MISSING_PREMIUM+=("$name")
          continue
        fi
        (( DRY_RUN )) || wpc plugin install "$zip" >/dev/null
        ok "$name installed from $(basename "$zip")"
        ;;
      *) warn "$name: unknown source '$source'" ; continue ;;
    esac
  fi

  if [[ "$activate" == "1" ]] && ! (( DRY_RUN )); then
    wpc plugin activate "$slug" >/dev/null 2>&1 && ok "$name active" || warn "$name: activation failed (missing dependency?)"
  fi
done < <(plugin_slugs)

# Traductions du cœur, des extensions et du thème
title "Translations"
if (( DRY_RUN )); then
  sync_translations dry-run || warn "Translations: incomplete check (see above)"
else
  sync_translations || warn "Translations incomplete (see above): run scripts/update.sh again"
fi
# Langues livrées avec WordPress mais inutilisées : wp-admin réclamerait sans fin leurs traductions.
if (( DRY_RUN )); then
  EXTRA_LANGS="$(extra_languages)" || warn "Extra languages: could not check"
  [[ -z "$EXTRA_LANGS" ]] || info "would remove the unused languages: ${EXTRA_LANGS//$'\n'/, }"
else
  remove_extra_languages || warn "Unused languages: incomplete cleanup (see wp language core list --status=installed)"
fi

# --- 4. Réglages -------------------------------------------------------------
title "Settings"
if (( DRY_RUN )); then
  wpc eval-file "$SCRIPTS_DIR/php/apply-settings.php" "$CONFIG_DIR/settings.json" dry-run
else
  wpc eval-file "$SCRIPTS_DIR/php/apply-settings.php" "$CONFIG_DIR/settings.json"
fi

# Le starter ne change de version que par update.sh, pour rester aligné sur le lock.
# new-site.sh retire cette constante : les sites clients gardent leurs mises à jour automatiques.
(( DRY_RUN )) || wpc config set WP_AUTO_UPDATE_CORE false --raw --type=constant >/dev/null
ok "Automatic core updates turned off on the starter"

# --- 5. Compte administrateur ------------------------------------------------
if (( SKIP_ADMIN )); then
  info "Admin account: skipped (--skip-admin)"
else
  title "Administrator account"
  ADMIN_LOGIN="$(json_get "$CONFIG_DIR/settings.json" '$d["admin"]["user_login"]')"
  ADMIN_NAME="$(json_get "$CONFIG_DIR/settings.json" '$d["admin"]["display_name"]')"
  ADMIN_EMAIL="${ADMIN_EMAIL:-admin@repotz.com}"
  PASS="$(gen_password)"
  # Le compte créé avec le site LocalWP a souvent déjà ce courriel, et WordPress refuse les doublons.
  EMAIL_OWNER="$(wpc user get "$ADMIN_EMAIL" --field=user_login 2>/dev/null || true)"
  [[ "$EMAIL_OWNER" != "$ADMIN_LOGIN" ]] || EMAIL_OWNER=""
  if (( DRY_RUN )); then
    [[ -z "$EMAIL_OWNER" ]] || info "would free $ADMIN_EMAIL, used by the $EMAIL_OWNER account (neutral address instead)"
    info "would create/reset $ADMIN_LOGIN <$ADMIN_EMAIL>"
  else
    if [[ -n "$EMAIL_OWNER" ]]; then
      if wpc user update "$EMAIL_OWNER" --user_email="$EMAIL_OWNER@wp-starter.invalid" --skip-email >/dev/null; then
        warn "$ADMIN_EMAIL was used by the $EMAIL_OWNER account: replaced with $EMAIL_OWNER@wp-starter.invalid"
      else
        warn "$ADMIN_EMAIL is used by the $EMAIL_OWNER account and could not be freed"
      fi
    fi
    # Un échec ici n'arrête pas l'installation : les étapes suivantes n'en dépendent pas.
    ADMIN_DONE=""
    if wpc user get "$ADMIN_LOGIN" --field=ID >/dev/null 2>&1; then
      wpc user update "$ADMIN_LOGIN" --user_pass="$PASS" --user_email="$ADMIN_EMAIL" --role=administrator --display_name="$ADMIN_NAME" >/dev/null \
        && ADMIN_DONE="$ADMIN_LOGIN already exists: password reset"
    else
      wpc user create "$ADMIN_LOGIN" "$ADMIN_EMAIL" --role=administrator --user_pass="$PASS" --display_name="$ADMIN_NAME" >/dev/null \
        && ADMIN_DONE="$ADMIN_LOGIN created"
    fi
    if [[ -n "$ADMIN_DONE" ]]; then
      ok "$ADMIN_DONE"
      echo
      echo "   ${C_BOLD}Username:${C_RESET} $ADMIN_LOGIN"
      echo "   ${C_BOLD}Password:${C_RESET} $PASS"
      echo "   (shown only once — save it in your password manager)"
    else
      fail "$ADMIN_LOGIN: creation or reset failed (see above), run scripts/install.sh again once fixed"
    fi
  fi
fi

# Barre d'outils masquée sur le site pour tous les comptes existants (réglage propre à chaque compte).
if ! (( DRY_RUN )); then
  while IFS= read -r user_id; do
    [[ -n "$user_id" ]] && wpc user meta update "$user_id" show_admin_bar_front false >/dev/null
  done < <(wpc user list --field=ID)
fi
ok "Toolbar hidden on the site for existing accounts"

# --- 6. Skills Claude Code -----------------------------------------------------
# Dans app/public du starter, pour que le blueprint les embarque : un site créé depuis le
# blueprint les a dès sa création, avant même new-site.sh.
title "Claude Code skills"
if (( DRY_RUN )); then
  info "would copy .claude/skills to $WP_PATH/.claude/skills"
elif copy_skills_to "$WP_PATH" mirror; then
  ok "Skills copied to app/public/.claude/skills (agent-skills@$(cat "$WP_PATH/.claude/skills/.agent-skills-commit" 2>/dev/null || echo '?'))"
else
  warn "Skills not copied to $WP_PATH/.claude/skills (missing from the repository, or copy failed): scripts/setup-skills.sh --local"
fi

# --- 7. Bilan ----------------------------------------------------------------
title "Summary"
wpc plugin list --fields=name,status,version
echo
if (( ${#MISSING_PREMIUM[@]} )); then
  warn "Premium plugins not installed: ${MISSING_PREMIUM[*]+"${MISSING_PREMIUM[*]}"}"
  warn "Add the zips to premium/, then run scripts/install.sh again"
fi
info "Manual steps left: activate the Elementor Pro license in wp-admin,"
info "set up the Polylang languages if the site is bilingual, then LocalWP → Save as Blueprint."
