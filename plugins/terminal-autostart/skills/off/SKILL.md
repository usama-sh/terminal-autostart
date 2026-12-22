---
name: off
description: Stop opening Claude automatically in new terminals
disable-model-invocation: true
allowed-tools: Bash(bash *autostart.sh*)
---

Run this command, then tell the user its result in one short sentence. Do not edit any shell files yourself.

```sh
bash "${CLAUDE_PLUGIN_ROOT}/scripts/autostart.sh" off
```
