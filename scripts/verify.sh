#!/usr/bin/env bash
# Vérifie l'état du site starter : extensions du lock présentes et actives, thème, réglages clés,
# intégrité du cœur, réponse HTTP sans erreur fatale. Code de retour 1 si un contrôle bloquant échoue.
#
# Usage : scripts/verify.sh [--quick]   (--quick saute la vérification des checksums du cœur)

# shellcheck disable=SC1091
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

QUICK=0; [[ "${1:-}" == "--quick" ]] && QUICK=1
ERRORS=0; WARNINGS=0
check_ok()   { ok "$*"; }
check_fail() { fail "$*"; ERRORS=$((ERRORS+1)); }
check_warn() { warn "$*"; WARNINGS=$((WARNINGS+1)); }

title "wp-starter · check ($(today))"

# --- 1. WordPress charge sans erreur fatale ---------------------------------
if out="$(wpc eval 'echo "ok";' 2>&1)" && [[ "$out" == "ok" ]]; then
  check_ok "WordPress loads (core $(wpc core version), PHP $(php -r 'echo PHP_VERSION;'))"
else
  check_fail "WordPress does not load: $out"
fi

# --- 2. Intégrité du cœur ---------------------------------------------------
if (( QUICK )); then
  info "core checksums: skipped (--quick)"
elif wpc core verify-checksums --quiet 2>/dev/null; then
  check_ok "core checksums match"
else
  check_warn "core checksums: differences found (see: wp core verify-checksums)"
fi

CORE_LOCK="$(json_get "$CONFIG_DIR/stack.json" '$d["wordpress"]["version"]')"
CORE_VER="$(wpc core version)"
if [[ "$CORE_VER" == "$CORE_LOCK" ]]; then
  check_ok "core $CORE_VER matches the lock"
else
  check_warn "core: installed $CORE_VER, lock $CORE_LOCK (run scripts/snapshot.sh or update.sh)"
fi
# Le starter ne change de version que par update.sh (voir install.sh).
if [[ "$(wpc config get WP_AUTO_UPDATE_CORE 2>/dev/null || true)" == "" ]] && wpc config has WP_AUTO_UPDATE_CORE 2>/dev/null; then
  check_ok "automatic core updates are off"
else
  check_warn "automatic core updates are on (wp config set WP_AUTO_UPDATE_CORE false --raw)"
fi

# --- 3. Thème ---------------------------------------------------------------
THEME_SLUG="$(json_get "$CONFIG_DIR/stack.json" '$d["theme"]["slug"]')"
ACTIVE_THEME="$(wpc theme list --status=active --field=name)"
if [[ "$ACTIVE_THEME" == "$THEME_SLUG" ]]; then
  check_ok "active theme: $THEME_SLUG $(wpc theme get "$THEME_SLUG" --field=version)"
else
  check_fail "active theme: $ACTIVE_THEME (expected: $THEME_SLUG)"
fi
# Thèmes en trop : le blueprint les copierait sur chaque site.
KEEP_THEMES="$(php -r '$d=json_decode(file_get_contents($argv[1]),true); echo implode("\n", $d["cleanup"]["delete_default_themes_except"] ?? []);' "$CONFIG_DIR/settings.json")"
EXTRA_THEMES="$(wpc theme list --status=inactive --field=name | grep -vxF "$KEEP_THEMES" || true)"
if [[ -z "$EXTRA_THEMES" ]]; then
  check_ok "no extra themes"
else
  check_warn "extra themes: ${EXTRA_THEMES//$'\n'/, } (wp theme delete <theme>)"
fi

# --- 4. Extensions du lock --------------------------------------------------
while IFS= read -r slug; do
  [[ -z "$slug" ]] && continue
  name="$(plugin_field "$slug" name)"
  want_active="$(plugin_field "$slug" activate)"
  lock_ver="$(plugin_field "$slug" version)"
  if ! wpc plugin is-installed "$slug"; then
    if [[ "$(plugin_field "$slug" source)" == "zip" ]]; then
      check_warn "$name: not installed (zip missing from premium/?)"
    else
      check_fail "$name: not installed"
    fi
    continue
  fi
  status="$(wpc plugin get "$slug" --field=status)"
  ver="$(wpc plugin get "$slug" --field=version)"
  if [[ "$want_active" == "1" && "$status" != "active" ]]; then
    check_fail "$name $ver: $status (should be active)"
  elif [[ "$want_active" != "1" && "$status" == "active" ]]; then
    check_warn "$name $ver: active, but the starter keeps it inactive (wp plugin deactivate $slug)"
  elif [[ "$ver" != "$lock_ver" ]]; then
    check_warn "$name: installed $ver, lock $lock_ver (run scripts/snapshot.sh or update.sh)"
  else
    check_ok "$name $ver ($status)"
  fi
  # Cohérence zip premium ↔ lock
  if [[ "$(plugin_field "$slug" source)" == "zip" ]]; then
    zip="$(premium_zip_for "$slug")"
    if [[ -n "$zip" ]]; then
      zip_ver="$(zip_plugin_version "$zip" "$slug")"
      [[ "$zip_ver" == "$lock_ver" ]] || check_warn "$name: zip $(basename "$zip") is version $zip_ver, lock $lock_ver"
    fi
  fi
done < <(plugin_slugs)

# Extensions hors lock
while IFS= read -r slug; do
  [[ -z "$slug" ]] && continue
  if ! grep -qx "$slug" <<<"$(plugin_slugs)"; then
    check_warn "plugin not in the lock: $slug (add it to config/plugins.json or delete it)"
  fi
done < <(wpc plugin list --field=name)

# --- 5. Réglages clés -------------------------------------------------------
expect_option() {
  local key="$1" want="$2" got
  got="$(wpc option get "$key" 2>/dev/null || echo '')"
  if [[ "$got" == "$want" ]]; then check_ok "$key = $want"; else check_fail "$key = '$got' (expected '$want')"; fi
}
expect_option permalink_structure "$(json_get "$CONFIG_DIR/settings.json" '$d["options"]["permalink_structure"]')"
expect_option timezone_string "$(json_get "$CONFIG_DIR/settings.json" '$d["options"]["timezone_string"]')"
expect_option blog_public "$(json_get "$CONFIG_DIR/settings.json" '$d["options"]["blog_public"]')"
expect_option default_comment_status "$(json_get "$CONFIG_DIR/settings.json" '$d["options"]["default_comment_status"]')"
if [[ "$(wpc option pluck disable_comments_options remove_everywhere 2>/dev/null || true)" == "1" ]]; then
  check_ok "Disable Comments is on everywhere"
else
  check_fail "Disable Comments is not on everywhere (wp eval-file scripts/php/apply-settings.php config/settings.json)"
fi
LOCALE_WANT="$(json_get "$CONFIG_DIR/settings.json" '$d["language"]["locale"]')"
LOCALE_GOT="$(wpc language core list --status=active --field=language)"
[[ "$LOCALE_GOT" == "$LOCALE_WANT" ]] && check_ok "language $LOCALE_GOT" || check_fail "language $LOCALE_GOT (expected $LOCALE_WANT)"
if EXTRA_LANGS="$(extra_languages)"; then
  [[ -z "$EXTRA_LANGS" ]] && check_ok "no unused languages" \
    || check_warn "unused languages: ${EXTRA_LANGS//$'\n'/, } (wp language core uninstall <language>, then plugin and theme with --all)"
else
  check_warn "unused languages: could not check"
fi
rc=0; sync_translations check || rc=$?
case "$rc" in
  0) ;;
  2) check_warn "$LOCALE_WANT translations to install or update (run scripts/update.sh)" ;;
  *) check_warn "$LOCALE_WANT translations: incomplete check (see above)" ;;
esac
ADMIN_LOGIN="$(json_get "$CONFIG_DIR/settings.json" '$d["admin"]["user_login"]')"
if wpc user get "$ADMIN_LOGIN" --field=ID >/dev/null 2>&1; then
  check_ok "$ADMIN_LOGIN account found"
  if [[ "$(wpc user meta get "$ADMIN_LOGIN" show_admin_bar_front 2>/dev/null || true)" == "false" ]]; then
    check_ok "toolbar hidden on the site for $ADMIN_LOGIN"
  else
    check_warn "toolbar shown on the site for $ADMIN_LOGIN (wp user meta update $ADMIN_LOGIN show_admin_bar_front false)"
  fi
else
  check_warn "$ADMIN_LOGIN account missing (scripts/install.sh)"
fi
# Tout autre administrateur se retrouverait, avec son mot de passe, sur chaque site créé depuis le blueprint.
OTHER_ADMINS="$(wpc user list --role=administrator --field=user_login | grep -vx "$ADMIN_LOGIN" || true)"
if [[ -n "$OTHER_ADMINS" ]]; then
  check_warn "other administrators: ${OTHER_ADMINS//$'\n'/, } (delete before the blueprint, once logged in as $ADMIN_LOGIN)"
fi

# --- 6. Réponse HTTP --------------------------------------------------------
SITE_URL="${SITE_URL:-$(wpc option get home)}"
if command -v curl >/dev/null 2>&1; then
  # Page de connexion : l'adresse réelle (WPS Hide Login remplace /wp-login.php, qui répond alors 404).
  LOGIN_URL="$(wpc eval 'echo wp_login_url();' 2>/dev/null || true)"
  LOGIN_PATH="${LOGIN_URL#"$(wpc option get siteurl)"}"
  [[ "$LOGIN_PATH" == /* ]] || LOGIN_PATH="/wp-login.php"
  for path in "/" "$LOGIN_PATH"; do
    code="$(curl -sk -o /dev/null -w '%{http_code}' --max-time 20 "${SITE_URL}${path}" 2>/dev/null || true)"
    [[ -z "$code" ]] && code=000
    body="$(curl -sk --max-time 20 "${SITE_URL}${path}" 2>/dev/null || true)"
    if [[ "$code" == "200" ]] && ! grep -qi "fatal error\|There has been a critical error" <<<"$body"; then
      check_ok "HTTP $code ${SITE_URL}${path}"
    elif [[ "$code" == "000" ]]; then
      check_warn "HTTP unreachable ${SITE_URL}${path} (site stopped in LocalWP?)"
    else
      check_fail "HTTP $code ${SITE_URL}${path}"
    fi
  done
fi

# --- 7. Skills Claude Code --------------------------------------------------
if compgen -G "$STARTER_ROOT/.claude/skills/*/SKILL.md" >/dev/null; then
  check_ok "Claude Code skills found (agent-skills@$(cat "$STARTER_ROOT/.claude/skills/.agent-skills-commit" 2>/dev/null || echo '?'))"
else
  check_warn "Claude Code skills missing from .claude/skills/ (git checkout -- .claude/skills, or scripts/setup-skills.sh)"
fi
# Copie dans app/public : c'est elle que le blueprint embarque et que Claude Code charge sur un site.
if ! compgen -G "$WP_PATH/.claude/skills/*/SKILL.md" >/dev/null; then
  check_warn "Claude Code skills missing from app/public/.claude/skills (scripts/setup-skills.sh --local)"
elif ! diff -rq -x .DS_Store "$STARTER_ROOT/.claude/skills" "$WP_PATH/.claude/skills" >/dev/null 2>&1; then
  check_warn "skills in app/public/.claude/skills differ from the repository (scripts/setup-skills.sh --local)"
else
  check_ok "Claude Code skills copied to app/public/.claude/skills"
fi

# --- Bilan ------------------------------------------------------------------
echo
if (( ERRORS )); then
  fail "$ERRORS error(s), $WARNINGS warning(s)."
  exit 1
fi
ok "No errors, $WARNINGS warning(s)."
