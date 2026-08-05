---
tags: []
keywords: []
name: consolidate-shell-dotfiles
description: "Consolidate shell dotfiles into shared symlinked files plus copied local/private files, with macOS/Linux-specific content separated cleanly."
type: plan
project: dotfiles
scope: general
status: archived
created: 2026-04-22
updated: 2026-05-30
distilled_to_memory: no
distill_reason: Superseded by the more explicit reorganize-cross-platform-dotfiles plan; no separate durable memory needed because the new plan carries the reviewed current state and implementation guidance.
superseded_by: plan:reorganize-cross-platform-dotfiles
memory_tier: deep
archived_from_status: completed
---

# Plan: consolidate-shell-dotfiles

Consolidate shell dotfiles into shared symlinked files plus copied local/private files, with macOS/Linux-specific content separated cleanly.

## Tasks

- [ ] Make .exports the shared symlinked environment defaults file for stable non-secret exports such as history, locale, editor, and shell defaults.
- [ ] Keep .path copied and local/OS-specific for install-location-sensitive PATH/tool initialization such as Homebrew, NVM, Go, pnpm, rbenv, ~/.local/bin, and ~/bin.
- [ ] Keep .extra private/local for secrets, Git author env vars, work-machine overrides, and one-off aliases; track only .extra_sample.
- [ ] Treat .gitconfig as private/local and track .gitconfig_sample for aliases, colors, defaults, and placeholder user identity.
- [ ] Move common aliases into .aliases and macOS/Linux-only aliases into OS-specific overlay files.
- [ ] Move common functions into .functions and macOS/Linux-only functions into OS-specific overlay files.
- [ ] Move risky/destructive helpers such as Docker remove-all helpers and reset_git_repos into an opt-in file instead of loading them by default.
- [ ] Update bootstrap.sh to symlink shared files, copy local files from platform-specific sources or *_sample fallbacks, and report missing helper dependencies by platform.
- [ ] Validate with bash -n and bootstrap dry-runs after each mechanical step.

## Progress

- 2026-05-30: 2026-05-30 deeper repo pass: Beyond shell files, repo also tracks platform/provisioning artifacts that should be separated from dotfile runtime: macos/.macos is a large destructive/preferences script requiring sudo and containing system mutations; macos/brew.sh uses outdated Homebrew flags and should be treated as macOS provisioning, not shell dotfiles. Linux-specific provisioning/config includes battery_threshold systemd scripts, Docker apt installers/remover, GNOME dconf backup, netplan bridge configs including .bak/.old files, and thinkfan hardware-specific config. Tracked cleanup candidates include etc/netplan/*.bak/*.old and ignored .DS_Store files in working tree. .extra and .gitconfig currently equal their samples but remain tracked despite ignore rules. Current plan should expand from shell-only consolidation into a repo layout split: shell runtime, platform overlays, provisioning scripts, host-specific hardware/network configs, samples, and archived/manual files.

- 2026-05-30: 2026-05-30 review: Plan direction remains valid, but repo still needs structural clarification. bootstrap.sh currently symlinks root .aliases/.functions/.exports and copies .path/.extra/.gitconfig with platform/sample fallback. macos/.aliases and macos/.functions exist but are not loaded by bootstrap/runtime as overlays. .extra and .gitconfig are ignored but still tracked. Root .bashrc contains Linux-specific startup/aliases, while macos/.bash_profile contains macOS completion setup but is not installed by bootstrap. Risky helpers remain loaded by default: Docker remove-all aliases/functions and reset_git_repos. bash -n passed for current shell scripts; bootstrap --dry-run --no-deps on macOS only reported skipped existing targets plus would-create symlinks for .curlrc/.fonts/.wgetrc.

- 2026-04-22: Inventory note: .exports should become symlinked/shared; .path, .extra, and .gitconfig should remain copied/local. Current bootstrap changes already move .exports to symlinked items, add *_sample fallback, add dependency checks, and add .gitconfig_sample, but existing .extra/.gitconfig are not yet untracked and aliases/functions have not yet been split.
