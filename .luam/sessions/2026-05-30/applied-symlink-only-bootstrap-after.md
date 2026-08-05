---
name: Applied symlink-only bootstrap after cross-platform dotfiles merge.
description: Applied symlink-only bootstrap after cross-platform dotfiles merge.
type: session
project: dotfiles
scope: general
id: 2026-05-30-applied-symlink-only-bootstrap-after
created: 2026-05-30
generated: { by: "process:luam-migrate", at: "2026-05-30T15:04:32.233Z" }
---

# Session: Applied symlink-only bootstrap after cross-platform dotfiles merge.

Date: 2026-05-30 Project: dotfiles

## What Was Accomplished

- Ran ./bootstrap.sh --force-symlinks from ~/dotfiles after user confirmed
  backups of copied files existed.
- Bootstrap backed up and rewired shared symlink targets for Bash, exports,
  aliases, functions, prompt, and macOS hushlogin/screenrc files.
- Bootstrap created symlinks for .curlrc, .wgetrc, and .fonts.
- Bootstrap skipped copied local/private files .path, .extra, and .gitconfig,
  preserving them as regular files.
- Verified all expected symlinks point to the new shell/platform paths and
  copied files remain regular files.
- Ran an interactive Bash smoke test: DOTFILES_PLATFORM=macos, macOS alias
  loaded, path function loaded, and reset_git_repos is not available by default.
- Ran luam graph build for the restructured repo.

## Open Questions / Next Steps

- [ ] User should open a fresh terminal or run source ~/.bashrc to use the new
      runtime in an interactive session.
- [ ] If shell behavior looks good, push main; current main is ahead of origin
      by 2 commits.
- [ ] Keep main-bak until the new layout has been used successfully on macOS and
      ideally checked on Linux.
