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
    *) die "Option inconnue : $a" ;;
  esac
done

title "wp-starter · installation"
info "WordPress : $WP_PATH"
wpc core is-installed || die "WordPress n'est pas installé dans $WP_PATH (créer le site dans LocalWP d'abord)."
info "Version : $(wpc core version)"

# --- 1. Langue ---------------------------------------------------------------
title "Langue"
LOCALE="$(json_get "$CONFIG_DIR/settings.json" '$d["language"]["locale"]')"
if [[ "$(wpc language core list --status=active --field=language)" == "$LOCALE" ]]; then
  ok "$LOCALE déjà active"
else
  (( DRY_RUN )) || wpc language core install "$LOCALE" --activate
  ok "$LOCALE installée et activée"
fi

# --- 2. Thème ----------------------------------------------------------------
title "Thème"
THEME_SLUG="$(json_get "$CONFIG_DIR/stack.json" '$d["theme"]["slug"]')"
THEME_VER="$(json_get "$CONFIG_DIR/stack.json" '$d["theme"]["version"]')"
if wpc theme is-installed "$THEME_SLUG"; then
  ok "$THEME_SLUG déjà installé ($(wpc theme get "$THEME_SLUG" --field=version))"
else
  (( DRY_RUN )) || wpc theme install "$THEME_SLUG" --version="$THEME_VER"
  ok "$THEME_SLUG $THEME_VER installé"
fi
(( DRY_RUN )) || wpc theme activate "$THEME_SLUG" >/dev/null
ok "$THEME_SLUG actif"

# --- 3. Extensions -----------------------------------------------------------
title "Extensions"
# Suppression des extensions indésirables fournies par défaut
while IFS= read -r slug; do
  [[ -z "$slug" ]] && continue
  if wpc plugin is-installed "$slug" 2>/dev/null; then
    (( DRY_RUN )) || wpc plugin delete "$slug" >/dev/null
    ok "supprimé : $slug"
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
    ok "$name déjà installé ($(wpc plugin get "$slug" --field=version))"
  else
    case "$source" in
      wporg)
        (( DRY_RUN )) || wpc plugin install "$slug" --version="$version" >/dev/null
        ok "$name $version installé depuis WordPress.org"
        ;;
      zip)
        zip="$(premium_zip_for "$slug")"
        if [[ -z "$zip" ]]; then
          warn "$name : aucun zip de cette extension dans premium/ — ignoré"
          MISSING_PREMIUM+=("$name")
          continue
        fi
        (( DRY_RUN )) || wpc plugin install "$zip" >/dev/null
        ok "$name installé depuis $(basename "$zip")"
        ;;
      *) warn "$name : source inconnue « $source »" ; continue ;;
    esac
  fi

  if [[ "$activate" == "1" ]] && ! (( DRY_RUN )); then
    wpc plugin activate "$slug" >/dev/null 2>&1 && ok "$name actif" || warn "$name : activation échouée (dépendance manquante ?)"
  fi
done < <(plugin_slugs)

# Traductions du cœur, des extensions et du thème
title "Traductions"
if (( DRY_RUN )); then
  sync_translations dry-run || warn "Traductions : contrôle incomplet (voir ci-dessus)"
else
  sync_translations || warn "Traductions incomplètes (voir ci-dessus) : relancer scripts/update.sh"
fi
# Langues livrées avec WordPress mais inutilisées : wp-admin réclamerait sans fin leurs traductions.
if (( DRY_RUN )); then
  EXTRA_LANGS="$(extra_languages)" || warn "Langues en trop : contrôle impossible"
  [[ -z "$EXTRA_LANGS" ]] || info "retirerait les langues inutilisées : ${EXTRA_LANGS//$'\n'/, }"
else
  remove_extra_languages || warn "Langues inutilisées : nettoyage incomplet (voir wp language core list --status=installed)"
fi

# --- 4. Réglages -------------------------------------------------------------
title "Réglages"
if (( DRY_RUN )); then
  wpc eval-file "$SCRIPTS_DIR/php/apply-settings.php" "$CONFIG_DIR/settings.json" dry-run
else
  wpc eval-file "$SCRIPTS_DIR/php/apply-settings.php" "$CONFIG_DIR/settings.json"
fi

# Le starter ne change de version que par update.sh, pour rester aligné sur le lock.
# new-site.sh retire cette constante : les sites clients gardent leurs mises à jour automatiques.
(( DRY_RUN )) || wpc config set WP_AUTO_UPDATE_CORE false --raw --type=constant >/dev/null
ok "Mises à jour automatiques du cœur coupées sur le starter"

# --- 5. Compte administrateur ------------------------------------------------
if (( SKIP_ADMIN )); then
  info "Compte admin : ignoré (--skip-admin)"
else
  title "Compte administrateur"
  ADMIN_LOGIN="$(json_get "$CONFIG_DIR/settings.json" '$d["admin"]["user_login"]')"
  ADMIN_NAME="$(json_get "$CONFIG_DIR/settings.json" '$d["admin"]["display_name"]')"
  ADMIN_EMAIL="${ADMIN_EMAIL:-admin@repotz.com}"
  PASS="$(gen_password)"
  # Le compte créé avec le site LocalWP a souvent déjà ce courriel, et WordPress refuse les doublons.
  EMAIL_OWNER="$(wpc user get "$ADMIN_EMAIL" --field=user_login 2>/dev/null || true)"
  [[ "$EMAIL_OWNER" != "$ADMIN_LOGIN" ]] || EMAIL_OWNER=""
  if (( DRY_RUN )); then
    [[ -z "$EMAIL_OWNER" ]] || info "libérerait $ADMIN_EMAIL, utilisé par le compte $EMAIL_OWNER (adresse neutre à la place)"
    info "créerait/réinitialiserait $ADMIN_LOGIN <$ADMIN_EMAIL>"
  else
    if [[ -n "$EMAIL_OWNER" ]]; then
      if wpc user update "$EMAIL_OWNER" --user_email="$EMAIL_OWNER@wp-starter.invalid" --skip-email >/dev/null; then
        warn "$ADMIN_EMAIL était utilisé par le compte $EMAIL_OWNER : remplacé par $EMAIL_OWNER@wp-starter.invalid"
      else
        warn "$ADMIN_EMAIL est utilisé par le compte $EMAIL_OWNER et n'a pas pu être libéré"
      fi
    fi
    # Un échec ici n'arrête pas l'installation : les étapes suivantes n'en dépendent pas.
    ADMIN_DONE=""
    if wpc user get "$ADMIN_LOGIN" --field=ID >/dev/null 2>&1; then
      wpc user update "$ADMIN_LOGIN" --user_pass="$PASS" --user_email="$ADMIN_EMAIL" --role=administrator --display_name="$ADMIN_NAME" >/dev/null \
        && ADMIN_DONE="$ADMIN_LOGIN existant : mot de passe réinitialisé"
    else
      wpc user create "$ADMIN_LOGIN" "$ADMIN_EMAIL" --role=administrator --user_pass="$PASS" --display_name="$ADMIN_NAME" >/dev/null \
        && ADMIN_DONE="$ADMIN_LOGIN créé"
    fi
    if [[ -n "$ADMIN_DONE" ]]; then
      ok "$ADMIN_DONE"
      echo
      echo "   ${C_BOLD}Identifiant :${C_RESET} $ADMIN_LOGIN"
      echo "   ${C_BOLD}Mot de passe :${C_RESET} $PASS"
      echo "   (affiché une seule fois — le noter dans le gestionnaire de mots de passe)"
    else
      fail "$ADMIN_LOGIN : création ou réinitialisation échouée (voir ci-dessus), relancer scripts/install.sh après correction"
    fi
  fi
fi

# Barre d'outils masquée sur le site pour tous les comptes existants (réglage propre à chaque compte).
if ! (( DRY_RUN )); then
  while IFS= read -r user_id; do
    [[ -n "$user_id" ]] && wpc user meta update "$user_id" show_admin_bar_front false >/dev/null
  done < <(wpc user list --field=ID)
fi
ok "Barre d'outils masquée sur le site pour les comptes existants"

# --- 6. Skills Claude Code -----------------------------------------------------
# Dans app/public du starter, pour que le blueprint les embarque : un site créé depuis le
# blueprint les a dès sa création, avant même new-site.sh.
title "Skills Claude Code"
if (( DRY_RUN )); then
  info "copierait .claude/skills dans $WP_PATH/.claude/skills"
elif copy_skills_to "$WP_PATH" mirror; then
  ok "Skills copiés dans app/public/.claude/skills (agent-skills@$(cat "$WP_PATH/.claude/skills/.agent-skills-commit" 2>/dev/null || echo '?'))"
else
  warn "Skills non copiés dans $WP_PATH/.claude/skills (absents du dépôt, ou copie échouée) : scripts/setup-skills.sh --local"
fi

# --- 7. Bilan ----------------------------------------------------------------
title "Bilan"
wpc plugin list --fields=name,status,version
echo
if (( ${#MISSING_PREMIUM[@]} )); then
  warn "Extensions premium non installées : ${MISSING_PREMIUM[*]+"${MISSING_PREMIUM[*]}"}"
  warn "Déposer les zips dans premium/ puis relancer scripts/install.sh"
fi
info "Étapes manuelles restantes : activer la licence Elementor Pro dans wp-admin,"
info "configurer les langues Polylang si le site est bilingue, puis LocalWP → Save as Blueprint."
