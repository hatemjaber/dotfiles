---
name: Updated bootstrap to support OS-aware copied files and dependency reminders.
description: Updated bootstrap to support OS-aware copied files and dependency reminders.
type: session
project: dotfiles
scope: general
id: 2026-04-22-updated-bootstrap-to-support-os-aware
created: 2026-04-22
generated: { by: "process:luam-migrate", at: "2026-04-22T20:33:51.527Z" }
---

# Session: Updated bootstrap to support OS-aware copied files and dependency reminders.
Date: 2026-04-22
Project: dotfiles

## What Was Accomplished

- Kept symlinked shell files separate from copied machine-local files: .exports, .extra, .path, and .gitconfig remain copied.
- Added platform detection so copied files prefer macos/<name> or linux/<name> when present, falling back to the root file.
- Added advisory dependency checks for common, Linux, and macOS helper commands used by aliases, functions, and install scripts.
- Added --no-deps to skip dependency inventory checks.

## Open Questions / Next Steps

- [ ] Continue splitting shared shell content from OS-specific overlays.
- [ ] Refine the dependency inventory as aliases/functions are moved into common, Linux, and macOS files.
