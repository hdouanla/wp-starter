#!/usr/bin/env bash
# Interroge WordPress.org (et les updaters des fournisseurs) et compare au lock.
# N'installe rien.
#
# Usage : scripts/check-updates.sh [--json]
#   --json   sortie JSON (aussi écrite dans reports/check-updates-<date>.json)

# shellcheck disable=SC1091
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

JSON=0
[[ "${1:-}" == "--json" ]] && JSON=1

if (( JSON )); then
  out="$REPORTS_DIR/check-updates-$(today).json"
  wpc eval-file "$SCRIPTS_DIR/php/check-updates.php" "$CONFIG_DIR/plugins.json" "$CONFIG_DIR/stack.json" json | tee "$out"
  info "Report: $out" >&2
else
  title "wp-starter · update check ($(today))"
  wpc eval-file "$SCRIPTS_DIR/php/check-updates.php" "$CONFIG_DIR/plugins.json" "$CONFIG_DIR/stack.json"

  rc=0; sync_translations check || rc=$?
  case "$rc" in
    0) ;;
    2) warn "Translations to install or update (scripts/update.sh)" ;;
    *) warn "Translations: incomplete check (see above)" ;;
  esac

  # Skills Claude Code : commit versionné ici / trunk de WordPress/agent-skills. Sans réseau, on le signale et on continue.
  skills_have="$(cat "$STARTER_ROOT/.claude/skills/.agent-skills-commit" 2>/dev/null || true)"
  skills_trunk="$(GIT_TERMINAL_PROMPT=0 git ls-remote https://github.com/WordPress/agent-skills refs/heads/trunk 2>/dev/null | cut -c1-40 || true)"
  if [[ -z "$skills_trunk" ]]; then
    warn "Skills: WordPress/agent-skills trunk unreachable (installed: ${skills_have:-unknown})"
  elif [[ -n "$skills_have" && "$skills_trunk" == "$skills_have"* ]]; then
    ok "Skills: up to date (agent-skills@$skills_have)"
  else
    warn "Skills: agent-skills@${skills_have:-unknown} → ${skills_trunk:0:7} available (scripts/setup-skills.sh, to be done at the next /release)"
  fi
fi
