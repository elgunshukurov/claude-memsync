#!/usr/bin/env bash
# memsync sync hook. Soft-fails on every path: a broken or offline sync must
# never block a Claude Code session. Config is written by /memsync:setup.
set -u

CONF_DIR="${CLAUDE_PLUGIN_DATA:-$HOME/.claude/memsync}"
CONF="$CONF_DIR/config"

[ -f "$CONF" ] || exit 0
# shellcheck disable=SC1090
. "$CONF"
[ -n "${REPO_DIR:-}" ] || exit 0
REPO_DIR="${REPO_DIR/#\~/$HOME}"
[ -d "$REPO_DIR/.git" ] || exit 0

cd "$REPO_DIR" || exit 0

case "${1:-}" in
  pull)
    git pull --rebase --quiet >/dev/null 2>&1 || true
    ;;
  push)
    git add -A >/dev/null 2>&1 || true
    if ! git diff --cached --quiet 2>/dev/null; then
      git commit -qm "memory sync" >/dev/null 2>&1 || true
    fi
    git push -q >/dev/null 2>&1 || true
    ;;
esac
exit 0
