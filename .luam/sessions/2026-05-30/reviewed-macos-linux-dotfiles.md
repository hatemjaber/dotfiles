---
name: Reviewed macOS/Linux dotfiles consolidation plan against current repo layout.
description: Reviewed macOS/Linux dotfiles consolidation plan against current repo layout.
type: session
project: dotfiles
scope: general
id: 2026-05-30-reviewed-macos-linux-dotfiles
created: 2026-05-30
generated: { by: "process:luam-migrate", at: "2026-05-30T14:01:38.939Z" }
---

# Session: Reviewed macOS/Linux dotfiles consolidation plan against current repo layout.
Date: 2026-05-30
Project: dotfiles

## What Was Accomplished

- Loaded LUAM startup context and inspected the pending consolidate-shell-dotfiles plan.
- Examined bootstrap.sh, shared shell files, macOS shell files, tracked file list, gitignore, and support directories.
- Confirmed working tree is clean and current bash syntax checks pass for shell scripts examined.
- Ran bootstrap.sh --dry-run --no-deps on macOS; it would create missing symlinks for .curlrc, .fonts, and .wgetrc while skipping existing targets.
- Updated the LUAM plan with review findings: overlays are still not wired, .extra/.gitconfig remain tracked despite ignore rules, root .bashrc has Linux-specific behavior, macOS bash profile is not installed, and risky helpers still load by default.

## Open Questions / Next Steps

- [ ] Decide desired final install model: common loader plus OS overlays versus separate platform profiles.
- [ ] Untrack .extra and .gitconfig after preserving local copies, if the user approves the git rm --cached step.
- [ ] Refactor shell loading so common files load first, OS overlay files load conditionally, and opt-in risky helpers are not sourced by default.
- [ ] Update bootstrap dependency checks and validation once aliases/functions are split.
