---
name: "on"
description: Open Claude automatically in every new terminal
disable-model-invocation: true
---

Add a small block to the user's shell startup file so that every new terminal opens Claude. Change nothing else.

## Find the startup file

First run these four commands. Do not guess the values. A command that prints nothing means the value is not set:

```sh
printenv SHELL
printenv ZDOTDIR
printenv CLAUDE_CONFIG_DIR
uname
```

Then pick the one file that matches, and do not read or change any other startup file:

- zsh with `ZDOTDIR` set: the `.zshrc` inside that folder, not the one in the home folder.
- zsh with `ZDOTDIR` not set: `~/.zshrc`.
- bash on Linux: `~/.bashrc`.
- bash on macOS: the first of `~/.bash_profile`, `~/.bash_login`, `~/.profile` that exists. If none exists, use `~/.bash_profile`.
- Any other shell: say that only zsh and bash are supported, and stop.

The block this plugin manages starts with the line `# >>> terminal-autostart >>>` and ends with the line `# <<< terminal-autostart <<<`.

## Steps

1. Read the startup file, if it exists.
2. If it already contains the start line, say it is already on and stop.
3. If it contains `_claude_autostarted` without the start line, say it was already set up by hand, and stop.
4. If the file exists, copy it to the same path with `.terminal-autostart-backup` added to the end.
5. Add one empty line and then this exact block to the end of the file, creating the file if needed. Keep all existing content exactly as it is.

```sh
# >>> terminal-autostart >>>
# Exit the tool to get a normal shell. Set NO_AUTOSTART=1 to skip it.
if [[ $- == *i* && -t 0 && -t 1 && -z "${ZSH_EXECUTION_STRING:-}${BASH_EXECUTION_STRING:-}" \
      && -z "${NO_AUTOSTART:-}${TERMINAL_AUTOSTART_ACTIVE:-}${CLAUDECODE:-}${GEMINI_CLI:-}" \
      && -z "${_terminal_autostarted:-}" ]] && command -v claude >/dev/null; then
  _terminal_autostarted=1
  TERMINAL_AUTOSTART_ACTIVE=1 claude
fi
# <<< terminal-autostart <<<
```

6. Only if `CLAUDE_CONFIG_DIR` is set: in the block, put `CLAUDE_CONFIG_DIR="<its value>" ` in front of `TERMINAL_AUTOSTART_ACTIVE=1 claude`, on the same line.
7. Read the end of the file to confirm that the block is there once and complete.

Then tell the user in one or two short sentences that new terminals will open Claude, which file changed, and that `/terminal-autostart:off` undoes it. If the user declines a step, stop and say what was and was not changed.
