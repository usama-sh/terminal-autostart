---
name: "status"
description: Show whether Claude opens automatically in new terminals
disable-model-invocation: true
---

Tell the user whether new terminals open a tool automatically. Do not change any file.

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

1. Read the startup file.
2. If it contains the start line, say it is on, and name the command after `TERMINAL_AUTOSTART_ACTIVE=1` in the block and the file.
3. If it contains `_claude_autostarted` without the start line, say it is on but was set up by hand.
4. Otherwise, say it is off.

Answer in one short sentence.
