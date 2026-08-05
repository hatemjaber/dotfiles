---
name: Merged cross-platform dotfiles reorganization into main with safer symlink-only bootstrap mode.
description: Merged cross-platform dotfiles reorganization into main with safer symlink-only bootstrap mode.
type: session
project: dotfiles
scope: general
id: 2026-05-30-merged-cross-platform-dotfiles
created: 2026-05-30
generated: { by: "process:luam-migrate", at: "2026-05-30T14:58:58.015Z" }
---

# Session: Merged cross-platform dotfiles reorganization into main with safer symlink-only bootstrap mode.

Date: 2026-05-30 Project: dotfiles

## What Was Accomplished

- Committed the ~/dotfiles-reorg worktree branch as 08005ca: reorganize dotfiles
  for cross-platform bootstrap.
- Fast-forward merged reorganize-cross-platform-dotfiles into main after
  main-bak had been created as a pre-merge backup branch.
- Ran validation after merge: bash -n across bootstrap/runtime/provisioning
  scripts and git diff --check.
- Ran ./bootstrap.sh --dry-run --force and found it would also replace copied
  local files ~/.path, ~/.extra, and ~/.gitconfig with samples after backup.
- Added and committed safer ./bootstrap.sh --force-symlinks mode as 37ccb05 so
  stale symlinks can be rewired while preserving copied local/private files.
- Verified ./bootstrap.sh --dry-run --force-symlinks rewires symlink targets and
  skips copied local files.

## Open Questions / Next Steps

- [ ] Ask user to confirm before running the real ./bootstrap.sh
      --force-symlinks because it modifies home dotfile symlinks.
- [ ] After symlink rewiring, start a fresh Bash shell or source ~/.bashrc to
      smoke-test the new runtime.
- [ ] Push main only after user confirms local bootstrap behavior is acceptable.
