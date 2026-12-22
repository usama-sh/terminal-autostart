#!/usr/bin/env bash
# Usage: autostart.sh on|off|status
set -euo pipefail
BEGIN='# >>> terminal-autostart >>>'
END='# <<< terminal-autostart <<<'

case "$(basename "${SHELL:-}")" in
  zsh) rc="${ZDOTDIR:-$HOME}/.zshrc" ;;
  bash)
    rc="$HOME/.bashrc"
    # macOS terminals open bash as a login shell, which skips .bashrc
    if [ "$(uname)" = Darwin ]; then
      rc="$HOME/.bash_profile"
      if [ ! -e "$rc" ]; then
        for f in "$HOME/.bash_login" "$HOME/.profile"; do
          if [ -e "$f" ]; then rc="$f"; break; fi
        done
      fi
    fi ;;
  *) echo "Unsupported shell: ${SHELL:-unknown}. Only zsh and bash work." >&2; exit 1 ;;
esac

has() { [ -f "$rc" ] && grep -qF -- "$1" "$rc"; }

case "${1:-}" in
  on)
    if has "$BEGIN"; then echo "Already on ($rc)."; exit 0; fi
    if has _claude_autostarted; then
      echo "Already set up by hand in $rc. Remove that block first to let the plugin manage it."; exit 0
    fi
    if [ -f "$rc" ]; then cp "$rc" "$rc.terminal-autostart-backup"; fi
    run=claude
    # Keep a custom config folder if this session uses one
    if [ -n "${CLAUDE_CONFIG_DIR:-}" ]; then
      run="CLAUDE_CONFIG_DIR=$(printf %q "$CLAUDE_CONFIG_DIR") claude"
    fi
    cat >> "$rc" <<BLOCK

$BEGIN
# Exit Claude to get a normal shell. Set NO_CLAUDE=1 to skip.
if [[ \$- == *i* && -t 0 && -t 1 && -z "\${ZSH_EXECUTION_STRING:-}\${BASH_EXECUTION_STRING:-}" \\
      && -z "\${CLAUDECODE:-}" && -z "\${NO_CLAUDE:-}" && -z "\${_claude_autostarted:-}" ]] \\
      && command -v claude >/dev/null; then
  _claude_autostarted=1
  $run
fi
$END
BLOCK
    echo "On. New terminals will open Claude ($rc)." ;;
  off)
    if ! has "$BEGIN"; then
      if has _claude_autostarted; then echo "Set up by hand in $rc, not by this plugin. Remove that block yourself."
      else echo "Already off."; fi
      exit 0
    fi
    if ! has "$END"; then echo "End marker missing in $rc; not touching it." >&2; exit 1; fi
    tmp="$(mktemp)"; trap 'rm -f "$tmp"' EXIT
    awk -v b="$BEGIN" -v e="$END" '
      $0==b {skip=1; held=0; next}
      $0==e {skip=0; next}
      skip {next}
      held {print ""; held=0}
      $0=="" {held=1; next}
      {print}
      END {if (held) print ""}' "$rc" > "$tmp"
    cat "$tmp" > "$rc"   # keeps symlinks and permissions
    echo "Off. New terminals will open a normal shell ($rc)." ;;
  status)
    if has "$BEGIN"; then echo "On ($rc)."
    elif has _claude_autostarted; then echo "On, set up by hand in $rc (not managed by this plugin)."
    else echo "Off."; fi ;;
  *) echo "Usage: autostart.sh on|off|status" >&2; exit 2 ;;
esac
