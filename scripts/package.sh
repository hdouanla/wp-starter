#!/usr/bin/env bash
# Fabrique un site wp-starter prêt à importer dans LocalWP : reports/wp-starter-<version>.zip
#
# Le site est construit à neuf dans un dossier temporaire, avec son propre serveur MySQL : rien ne
# vient de la base du site wp-starter, qui n'est pas modifié. Sans Elementor Pro (payant), sans clés
# de sécurité (WordPress génère les siennes au premier chargement) et avec un mot de passe inconnu.
#
# Usage : scripts/package.sh [--version X]   (défaut : git describe ; seul ce qui est commité est inclus)

# shellcheck disable=SC1091
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

VERSION=""
while (( $# )); do
  case "$1" in
    --version) VERSION="${2:?--version : valeur manquante}"; shift ;;
    *) die "Option inconnue : $1" ;;
  esac
  shift
done
require_cmd git zip unzip mysqld mysqladmin mysqldump mysql
[[ -n "$VERSION" ]] || VERSION="$(git -C "$STARTER_ROOT" describe --tags --always)"
VERSION="${VERSION#v}"
OUT="$REPORTS_DIR/wp-starter-$VERSION.zip"
[[ ! -e "$OUT" ]] || die "$OUT existe déjà : le déplacer ou choisir --version."

SOURCE_CONF="$(dirname "$(dirname "$WP_PATH")")/conf"
[[ -d "$SOURCE_CONF" ]] || die "Modèles de configuration LocalWP introuvables : $SOURCE_CONF"
NOVAMIRA_ZIP="$(premium_zip_for novamira)"
[[ -n "$NOVAMIRA_ZIP" ]] || die "Zip de Novamira absent de premium/."
ADMIN_LOGIN="$(json_get "$CONFIG_DIR/settings.json" '$d["admin"]["user_login"]')"
ADMIN_NAME="$(json_get "$CONFIG_DIR/settings.json" '$d["admin"]["display_name"]')"
LOCALE="$(json_get "$CONFIG_DIR/settings.json" '$d["language"]["locale"]')"
CORE_VER="$(json_get "$CONFIG_DIR/stack.json" '$d["wordpress"]["version"]')"

WORK="$(mktemp -d "${TMPDIR:-/tmp}/wps.XXXXXX")"
SITE="$WORK/wp-starter"; SOCK="$WORK/my.sock"; MYSQL_PID=""
stop_mysql() { [[ -z "$MYSQL_PID" ]] || { kill "$MYSQL_PID" 2>/dev/null || true; wait "$MYSQL_PID" 2>/dev/null || true; MYSQL_PID=""; }; }
trap stop_mysql EXIT
title "wp-starter · package $VERSION"
info "Dossier de travail : $WORK"

# --- 1. Base temporaire (aucun port réseau) ------------------------------------
mkdir -p "$SITE/app/public" "$SITE/app/sql" "$SITE"/logs/{mailpit,mysql,nginx,php} "$SITE/starter"
mysqld --no-defaults --initialize-insecure --datadir="$WORK/data" >"$WORK/mysql.log" 2>&1 || die "MySQL temporaire : voir $WORK/mysql.log"
mysqld --no-defaults --datadir="$WORK/data" --socket="$SOCK" --pid-file="$WORK/my.pid" --skip-networking --mysqlx=OFF >>"$WORK/mysql.log" 2>&1 &
MYSQL_PID=$!
for _ in $(seq 1 60); do mysqladmin --no-defaults -uroot -S "$SOCK" ping >/dev/null 2>&1 && break; sleep 0.5; done
sql() { MYSQL_PWD=root mysql --no-defaults -uroot -S "$SOCK" -N -B "$@"; }
mysql --no-defaults -uroot -S "$SOCK" -e "ALTER USER root@localhost IDENTIFIED BY 'root'; CREATE DATABASE local CHARACTER SET utf8mb4" || die "MySQL temporaire injoignable : voir $WORK/mysql.log"
ok "MySQL temporaire démarré"

# --- 2. WordPress neuf, puis installation habituelle ---------------------------
git -C "$STARTER_ROOT" archive HEAD | tar -xf - -C "$SITE/starter"
cp "$NOVAMIRA_ZIP" "$SITE/starter/premium/"
tmpwp() { wp --path="$SITE/app/public" --no-color "$@"; }
tmpwp core download --version="$CORE_VER" --locale="$LOCALE" >/dev/null
tmpwp config create --dbname=local --dbuser=root --dbpass=root --dbhost="localhost:$SOCK" --locale="$LOCALE" >/dev/null
tmpwp config set WP_ENVIRONMENT_TYPE local --type=constant >/dev/null
tmpwp core install --url=http://wp-starter.local --title=wp-starter --admin_user="$ADMIN_LOGIN" \
  --admin_password="$(gen_password)" --admin_email="$ADMIN_LOGIN@wp-starter.invalid" --skip-email >/dev/null
tmpwp user update "$ADMIN_LOGIN" --display_name="$ADMIN_NAME" --skip-email >/dev/null
ok "WordPress $CORE_VER ($LOCALE) installé"
info "Installation du starter (journal : $WORK/install.log)…"
env WP_PATH="$SITE/app/public" "$SITE/starter/scripts/install.sh" --skip-admin >"$WORK/install.log" 2>&1 \
  || { tail -20 "$WORK/install.log" >&2; die "install.sh a échoué"; }
grep -E '^(!|✗)' "$WORK/install.log" || true

# --- 3. Versions : exactement celles du lock -----------------------------------
while IFS= read -r slug; do
  want="$(plugin_field "$slug" version)"
  if [[ "$slug" == "elementor-pro" ]]; then
    [[ ! -e "$SITE/app/public/wp-content/plugins/$slug" ]] || die "Elementor Pro est dans le package"
    continue
  fi
  have="$(tmpwp plugin get "$slug" --field=version 2>/dev/null || true)"
  [[ "$have" == "$want" ]] || die "$slug : installé « $have », lock « $want »"
  want="inactive"; [[ "$(plugin_field "$slug" activate)" != "1" ]] || want="active"
  have="$(tmpwp plugin get "$slug" --field=status)"
  [[ "$have" == "$want" ]] || die "$slug : $have, attendu $want"
done < <(plugin_slugs)
ok "Extensions conformes au lock, sans Elementor Pro"

# --- 4. Rien d'unique ni de secret ---------------------------------------------
tmpwp transient delete --all >/dev/null
# Clés du site : la valeur par défaut oblige chaque WordPress à générer les siennes, en base.
for k in AUTH SECURE_AUTH LOGGED_IN NONCE; do
  tmpwp config set "${k}_KEY" 'put your unique phrase here' --type=constant >/dev/null
  tmpwp config set "${k}_SALT" 'put your unique phrase here' --type=constant >/dev/null
done
tmpwp config delete WP_CACHE_KEY_SALT >/dev/null 2>&1 || true
tmpwp config set DB_HOST localhost --type=constant >/dev/null
# Plus aucune commande WordPress après ce point : elle recréerait ces clés dans la base.
sql local -e "DELETE FROM wp_options WHERE option_name IN
  ('auth_key','auth_salt','secure_auth_key','secure_auth_salt','logged_in_key','logged_in_salt','nonce_key','nonce_salt','secret_key')
  OR option_name LIKE '\_transient\_%' OR option_name LIKE '\_site\_transient\_%';
  DELETE FROM wp_usermeta WHERE meta_key='session_tokens';"
MYSQL_PWD=root mysqldump --no-defaults -uroot -S "$SOCK" --no-tablespaces --skip-comments local >"$SITE/app/sql/local.sql"
MYSQL_VER="$(sql -e 'SELECT VERSION()')"
stop_mysql

# --- 5. Fiche LocalWP ----------------------------------------------------------
cp -R "$SOURCE_CONF" "$SITE/conf"
find "$SITE" \( -name .DS_Store -o -name local-xdebuginfo.php \) -delete
find "$SITE/starter/premium" -name '*.zip' -delete
php -r '
  $stack = json_decode(file_get_contents($argv[1]), true);
  $svc = fn($n, $v, $r, $p) => array_filter(["name" => $n, "version" => $v, "type" => "lightning", "role" => $r, "ports" => $p]);
  echo json_encode([
    "id" => substr(bin2hex(random_bytes(8)), 0, 9), "name" => "wp-starter", "path" => "~/Local Sites/wp-starter",
    "domain" => "wp-starter.local", "localVersion" => "10.2.0+7022",
    "mysql" => ["database" => "local", "user" => "root", "password" => "root"], "environment" => "custom",
    "services" => [
      "mailpit" => $svc("mailpit", "1.24.1", null, ["WEB" => [10000], "SMTP" => [10001]]),
      "php"     => $svc("php", PHP_VERSION, "php", ["cgi" => [10002]]),
      "mysql"   => $svc("mysql", $argv[2], "db", ["MYSQL" => [10003]]),
      "nginx"   => $svc("nginx", preg_replace("/^nginx /", "", $stack["localwp"]["web_server"]), "http", ["HTTP" => [10004]]),
    ],
    "workspace" => null, "multiSite" => "", "xdebugEnabled" => false, "ports" => new stdClass,
    "oneClickAdminID" => "1", "oneClickAdminDisplayName" => $argv[3],
  ], JSON_PRETTY_PRINT | JSON_UNESCAPED_SLASHES | JSON_UNESCAPED_UNICODE), "\n";
' "$CONFIG_DIR/stack.json" "$MYSQL_VER" "$ADMIN_NAME" >"$SITE/local-site.json"

# --- 6. Contrôle de confidentialité : au moindre doute, pas de zip -------------
title "Contrôle de confidentialité"
LEAK=0
leak() { fail "$1"; LEAK=1; }
bad_files="$(cd "$SITE" && find . \( -name .env -o -name .git -o -name .envrc -o -name '*.log' -o -name 'elementor-pro*' \
  -o \( -name '*.sql' ! -path ./app/sql/local.sql \) \) ! -path './app/public/wp-content/plugins/*/vendor*' -print)"
[[ -z "$bad_files" ]] || leak "Fichiers interdits : $bad_files"
for needle in "$HOME" "$WORK" "$(git -C "$STARTER_ROOT" config user.email || true)" "${ADMIN_EMAIL:-}" "${ELEMENTOR_PRO_LICENSE:-}" "${NOVAMIRA_LICENSE:-}"; do
  [[ -n "$needle" && "$needle" != "admin@repotz.com" ]] || continue
  hits="$(grep -rlF -- "$needle" "$SITE" 2>/dev/null | sed "s#^$SITE/##" || true)"
  [[ -z "$hits" ]] || leak "Donnée de cet ordinateur trouvée dans : $hits"   # la valeur n'est pas affichée
done
(( LEAK == 0 )) || die "Package non créé. À examiner : $SITE"
ok "Ni compte, ni courriel, ni licence, ni chemin de cet ordinateur"

(cd "$SITE" && zip -qrX "$OUT" .)
unzip -tq "$OUT" >/dev/null || die "Zip illisible : $OUT"
# Empreinte à publier avec le zip (chemin relatif, pour que shasum -c fonctionne partout).
(cd "$REPORTS_DIR" && if command -v shasum >/dev/null 2>&1; then shasum -a 256 "$(basename "$OUT")"; else sha256sum "$(basename "$OUT")"; fi) >"$OUT.sha256"
echo
ok "$OUT ($(du -h "$OUT" | cut -f1 | tr -d ' '))"
info "Empreinte SHA-256 : $(cut -d" " -f1 "$OUT.sha256")"
info "Fichiers de travail laissés dans $WORK (peuvent être supprimés)."
