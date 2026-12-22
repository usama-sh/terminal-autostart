# terminal-autostart

Opens your favorite terminal tool automatically in every new terminal: Claude Code, Codex, Gemini CLI, OpenCode, Aider, or anything else you can run by name. Works with zsh and bash on macOS and Linux.

## Install

```
npm install -g usama-sh/terminal-autostart
```

## Use

```
terminal-autostart on claude
terminal-autostart on codex
terminal-autostart on claude --continue
terminal-autostart off
terminal-autostart status
```

Running `on` again with another tool switches to it. Exit the tool to get a normal shell in the same tab. Set `NO_AUTOSTART=1` to skip it.

## Claude Code plugin

If you only use Claude Code, you can install it from inside Claude instead:

```
/plugin marketplace add usama-sh/terminal-autostart
/plugin install terminal-autostart@terminal-autostart
/terminal-autostart:on
```

## What it changes

`on` adds a marked block to your shell startup file and saves a backup next to it as `*.terminal-autostart-backup`. `off` removes the block.

**Run `terminal-autostart off` before uninstalling.** Uninstalling alone leaves the block in place.
