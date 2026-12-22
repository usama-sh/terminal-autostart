# terminal-autostart

Opens Claude Code automatically in every new terminal. Exit Claude and you are back in your normal shell, in the same tab. Works with zsh and bash on macOS and Linux.

## Commands

- `/terminal-autostart:on`: open Claude in every new terminal
- `/terminal-autostart:off`: go back to a normal shell
- `/terminal-autostart:status`: show the current state

Nothing changes until you run `/terminal-autostart:on`. Claude then makes the change itself, and asks for your permission first unless your own settings already allow it.

## What it changes on your computer

- `on` adds one clearly marked block to the end of your shell startup file: `.zshrc` for zsh, `.bashrc` for bash on Linux, or your bash login file (usually `.bash_profile`) for bash on macOS.
- Before adding the block, it saves a copy of that file next to it, ending in `.terminal-autostart-backup`.
- If you use a custom Claude config folder (`CLAUDE_CONFIG_DIR`), the block includes that folder's path so new terminals use the same one.
- `off` removes the block and leaves the rest of the file as it was. The backup copy stays.

It changes no other files and no Claude settings. It makes no network requests, collects no data, and installs no packages. The plugin contains no scripts or programs, only written instructions for Claude in `skills/`, including the exact block it adds.

## When it does not start Claude

The block is skipped in scripts, in shells that Claude itself opens, and when `NO_AUTOSTART=1` is set.

## Before you uninstall

Run `/terminal-autostart:off` first. Uninstalling the plugin alone leaves the block in your startup file. You can also delete the block by hand: it sits between the two `terminal-autostart` marker lines.
