# terminal-autostart

Opens Claude Code automatically in every new terminal. Works with zsh and bash on macOS and Linux.

## Install

Inside Claude Code:

```
/plugin marketplace add usama-sh/terminal-autostart
/plugin install terminal-autostart@terminal-autostart
```

Then turn it on (restart Claude first if the command is missing):

```
/terminal-autostart:on
```

## Commands

- `/terminal-autostart:on`: open Claude in every new terminal
- `/terminal-autostart:off`: go back to a normal shell
- `/terminal-autostart:status`: show the current state

Exit Claude to get a normal shell in the same tab. Set `NO_AUTOSTART=1` to skip it.

## What it changes

`on` adds a marked block to your shell startup file and saves a backup next to it as `*.terminal-autostart-backup`. `off` removes the block.

**Run `/terminal-autostart:off` before uninstalling.** Uninstalling the plugin alone leaves the block in place.
