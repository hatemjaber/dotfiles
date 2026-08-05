---
name: Fixed stale VS Code PROMPT_COMMAND hook error on macOS reload.
description: Fixed stale VS Code PROMPT_COMMAND hook error on macOS reload.
type: session
project: dotfiles
scope: general
id: 2026-05-30-fixed-stale-vs-code-prompt-command-hook
created: 2026-05-30
generated: { by: "process:luam-migrate", at: "2026-05-30T15:43:31.577Z" }
---

# Session: Fixed stale VS Code PROMPT_COMMAND hook error on macOS reload.
Date: 2026-05-30
Project: dotfiles

## What Was Accomplished

- Investigated reload error: bash: __vsc_prompt_cmd_original: command not found.
- Found reload alias in shell/aliases and PROMPT_COMMAND appends in shell/platform/local files; issue is stale VS Code prompt hook inherited without its backing function after exec/login shell reload.
- Added shell/bashrc guard to remove known VS Code PROMPT_COMMAND hooks when their function is unavailable before dotfiles append prompt commands.
- Verified shell/bashrc syntax and simulated inherited PROMPT_COMMAND='__vsc_prompt_cmd_original; echo ok' is pruned to 'echo ok'.
- Committed fix as c680b16.

## Open Questions / Next Steps

- [ ] User should open a new shell or run reload again on macOS to confirm the VS Code hook error is gone.
- [ ] If another missing __vsc_* hook appears, add it to the same prune list or generalize matching.
