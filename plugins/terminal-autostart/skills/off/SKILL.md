---
name: "off"
description: Stop opening Claude automatically in new terminals
disable-model-invocation: true
---

Remove the block that `/terminal-autostart:on` added to the user's shell startup file. Change nothing else.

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

1. Read the startup file. If it does not contain the start line, say it is already off and stop. If it contains `_claude_autostarted`, say instead that it was set up by hand and must be removed by hand.
2. If the start line is there but the end line is missing, change nothing, tell the user, and stop.
3. Remove everything from the start line through the end line, and the one empty line just before the start line. Keep all other content exactly as it is.
4. Read the file again to confirm that the block is gone and the rest is unchanged.

Then tell the user in one short sentence that new terminals will open a normal shell. Do not delete the backup file.
