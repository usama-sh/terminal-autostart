#!/usr/bin/env bash
# Open a terminal tool (claude, codex, gemini, ...) in every new terminal.
set -euo pipefail
BEGIN='# >>> terminal-autostart >>>'
END='# <<< terminal-autostart <<<'

usage() {
  cat <<'USAGE'
Usage:
  terminal-autostart on <tool> [args...]   open <tool> in every new terminal
  terminal-autostart off                   go back to a normal shell
  terminal-autostart status                show the current state

Examples:
  terminal-autostart on claude
  terminal-autostart on claude --continue
  terminal-autostart on codex
USAGE
}

find_rc() {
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
}

has() { [ -f "$rc" ] && grep -qxF -- "$1" "$rc"; }
by_hand() { ! has "$BEGIN" && [ -f "$rc" ] && grep -q _claude_autostarted "$rc"; }

# Print the startup file without our block (and the blank line we added before it)
without_block() {
  [ -f "$rc" ] || return 0
  awk -v b="$BEGIN" -v e="$END" '
    $0==b {skip=1; held=0; next}
    $0==e {skip=0; next}
    skip {next}
    held {print ""; held=0}
    $0=="" {held=1; next}
    {print}
    END {if (held) print ""}' "$rc"
}

check_markers() {
  if has "$BEGIN" && ! has "$END"; then
    echo "End marker missing in $rc; not touching it." >&2; exit 1
  fi
}

new_tmp() { tmp="$(mktemp)"; trap 'rm -f "$tmp"' EXIT; }

turn_on() {
  if [ $# -eq 0 ]; then usage >&2; exit 2; fi
  case "$1" in -*|*=*) echo "Not a tool name: $1" >&2; exit 2 ;; esac
  if ! command -v -- "$1" >/dev/null; then
    echo "Can't find '$1'. Install it first, then try again." >&2; exit 1
  fi
  if by_hand; then
    echo "Already set up by hand in $rc. Remove that block first, then try again." >&2; exit 1
  fi
  check_markers
  local tool run env=''
  tool="$(printf '%q' "$1")"
  run="$(printf '%q ' "$@")"; run="${run% }"
  # Keep a custom Claude config folder if this session uses one
  if [ "$(basename -- "$1")" = claude ] && [ -n "${CLAUDE_CONFIG_DIR:-}" ]; then
    env="CLAUDE_CONFIG_DIR=$(printf '%q' "$CLAUDE_CONFIG_DIR") "
  fi
  new_tmp
  without_block > "$tmp"
  cat >> "$tmp" <<BLOCK

$BEGIN
# Exit the tool to get a normal shell. Set NO_AUTOSTART=1 to skip it.
if [[ \$- == *i* && -t 0 && -t 1 && -z "\${ZSH_EXECUTION_STRING:-}\${BASH_EXECUTION_STRING:-}" \\
      && -z "\${NO_AUTOSTART:-}\${TERMINAL_AUTOSTART_ACTIVE:-}\${CLAUDECODE:-}\${GEMINI_CLI:-}" \\
      && -z "\${_terminal_autostarted:-}" ]] && command -v $tool >/dev/null; then
  _terminal_autostarted=1
  ${env}TERMINAL_AUTOSTART_ACTIVE=1 $run
fi
$END
BLOCK
  if [ -f "$rc" ] && ! has "$BEGIN"; then cp "$rc" "$rc.terminal-autostart-backup"; fi
  cat "$tmp" > "$rc"   # keeps symlinks and permissions
  echo "On. New terminals will open: $run ($rc)"
}

turn_off() {
  if by_hand; then echo "Set up by hand in $rc. Remove that block yourself."; return; fi
  if ! has "$BEGIN"; then echo "Already off."; return; fi
  check_markers
  new_tmp
  without_block > "$tmp"
  cat "$tmp" > "$rc"
  echo "Off. New terminals will open a normal shell ($rc)."
}

status() {
  if by_hand; then echo "On, set up by hand in $rc."
  elif has "$BEGIN"; then
    local run
    run="$(sed -n 's/^.*TERMINAL_AUTOSTART_ACTIVE=1 //p' "$rc" | head -1)"
    echo "On: ${run:-claude} ($rc)"
  else echo "Off."; fi
}

cmd="${1:-}"; if [ $# -gt 0 ]; then shift; fi
case "$cmd" in
  on) find_rc; turn_on "$@" ;;
  off) find_rc; turn_off ;;
  status) find_rc; status ;;
  -h|--help|help) usage ;;
  *) usage >&2; exit 2 ;;
esac
