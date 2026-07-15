#!/usr/bin/env bash
# memsync sync hook. Soft-fails on every path: a broken or offline sync must
# never block a Claude Code session. Config is written by /memsync:setup.
set -u

# Config lookup: the plugin data dir varies by install method, so the stable
# ~/.claude/memsync/config written by setup is the primary location.
CONF=""
for c in "$HOME/.claude/memsync/config" "${CLAUDE_PLUGIN_DATA:-}/config"; do
  if [ -n "$c" ] && [ -f "$c" ]; then CONF="$c"; break; fi
done
[ -n "$CONF" ] || exit 0

# shellcheck disable=SC1090
. "$CONF"
[ -n "${REPO_DIR:-}" ] || exit 0
REPO_DIR="${REPO_DIR/#\~/$HOME}"
[ -d "$REPO_DIR/.git" ] || exit 0

cd "$REPO_DIR" || exit 0

case "${1:-}" in
  pull)
    git pull --rebase --quiet >/dev/null 2>&1 || true
    # self-heal: a SessionEnd push can be cut short (e.g. terminal closed);
    # send any commit left behind by the previous session
    git push -q >/dev/null 2>&1 || true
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
