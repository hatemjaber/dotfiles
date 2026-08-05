---
tags: []
keywords: []
name: reorganize-cross-platform-dotfiles
description: "Superseding explicit plan to reorganize dotfiles for safe cross-platform macOS/Linux use, separating shell runtime, platform overlays, local/private files, provisioning, host-specific configs, samples, and dangerous opt-in helpers."
type: plan
project: dotfiles
scope: general
status: archived
created: 2026-05-30
updated: 2026-05-30
distilled_to_memory: yes
distill_reason: distilled
distill_memory: projects/dotfiles/general/memory/reorganize-cross-platform-dotfiles-plan.md
memory_tier: deep
archived_from_status: completed
---

# Plan: reorganize-cross-platform-dotfiles

## Purpose

Reorganize this dotfiles repository into a clear, cross-platform structure that
works predictably on both macOS and Linux. The result should separate
always-loaded shell runtime files from platform overlays, private/local files,
provisioning scripts, machine-specific hardware/network configs, and
legacy/archive material.

A future agent should be able to resume this plan without re-discovering the
current state or guessing which files are safe to load by default.

## Current repository state observed on 2026-05-30

### Root shell runtime files

- `.bashrc` is currently symlinked by `bootstrap.sh`, but it contains
  Linux/Debian-specific startup behavior:
  - `/usr/bin/lesspipe`
  - `dircolors`
  - GNU `ls --color` aliases
  - `notify-send` alert alias
  - Debian/Ubuntu bash completion paths
  - unconditional `$HOME/.local/bin` PATH prepending
- `.bash_profile` sources `.bashrc`.
- `.bash_prompt` is a mostly shared prompt and includes Ghostty/terminfo
  fallback handling.
- `.exports` contains shared environment defaults and is already in
  `SYMLINK_ITEMS`.
- `.path` is currently copied/local and contains Linux-ish
  install-location-sensitive PATH setup:
  - `NVM_DIR="$HOME/bin/.nvm"`
  - `/usr/local/go/bin`
  - `GOPATH="$HOME/bin/.go"`
  - `/usr/local/bin`, `/sbin`, `/usr/local/sbin`
- `.aliases` mixes common aliases, Linux/macOS conditional ls handling, Docker
  aliases, Python aliasing, `pcregrep` network alias, `lwp-request` HTTP method
  aliases, and path/reload helpers.
- `.functions` mixes common functions, Linux-specific helpers, cross-platform
  open wrappers, Docker helpers, and destructive Git reset helpers.

### macOS files

- `macos/.aliases`, `macos/.functions`, `macos/.exports`, `macos/.path`,
  `macos/.bash_profile`, `macos/.bashrc`, `macos/.bash_prompt`,
  `macos/.hushlogin`, `macos/.screenrc`, `macos/.macos`, and `macos/brew.sh`
  exist.
- `bootstrap.sh` currently only uses `macos/<name>` through `copy_source_for`
  for copied files such as `.path`, `.extra`, and `.gitconfig`.
- `macos/.aliases` and `macos/.exports` source root dotfiles directly, but the
  current runtime/bootstrap does not install or load them as first-class
  overlays.
- `macos/.path` contains macOS/Homebrew/NVM/pnpm/rbenv setup and hard-codes
  `~/Library/pnpm`.
- `macos/.bash_profile` contains macOS completion and Terminal CWD behavior, but
  `bootstrap.sh` does not install it.
- `macos/.macos` is a large macOS defaults/system preferences script that
  requires sudo and mutates system state. It should be provisioning/manual, not
  default shell runtime.
- `macos/brew.sh` is provisioning. It contains likely outdated Homebrew flags
  such as `--with-default-names`, `--with-iri`, `--with-override-system-vi`, and
  `imagemagick --with-webp`.

### Linux/provisioning/host-specific files

- `battery_threshold/` contains Linux/systemd ThinkPad-style battery threshold
  setup:
  - `battery_thresholds.service`
  - `bootstrap.sh`
  - `set_battery_thresholds.sh`
- `thinkfan/thinkfan.p1g4.conf` is hardware-specific and references
  `/sys/class/hwmon/...` paths that vary by host.
- `etc/netplan/` contains host/network-specific bridge configs plus tracked
  backup/old files:
  - `01-netcfg.yaml`
  - `01-netcfg.yaml.bak`
  - `01-netcfg.yaml.old`
  - `01-network-manager-all.yaml`
- `install_scripts/` contains Linux provisioning scripts:
  - Docker CE install script using apt
  - Docker Compose install script writing to `/usr/local/bin`
  - Docker removal script that deletes apt repo/key and Docker Compose binary
  - GNOME dconf dump/restore script
  - tracked `gnome_settings_backup.txt`

### Private/local files and samples

- `.extra` and `.gitconfig` are ignored by `.gitignore`, but still tracked by
  Git.
- On 2026-05-30, `.extra` is byte-identical to `.extra_sample` and `.gitconfig`
  is byte-identical to `.gitconfig_sample`.
- `.gitconfig_sample` contains useful aliases/defaults and placeholder user
  identity.
- `.extra_sample` contains placeholder Git identity setup and history logging.

### Bootstrap state

- `bootstrap.sh` currently:
  - assumes `DOTFILES_DIR="$HOME/dotfiles"`
  - symlinks `.aliases`, `.bash_prompt`, `.bashrc`, `.curlrc`, `.exports`,
    `.fonts`, `.functions`, `.wgetrc`
  - copies `.extra`, `.path`, `.gitconfig`
  - supports `--dry-run`, `--force`, and `--no-deps`
  - detects macOS/Linux for copied source fallback
  - reports missing common/Linux/macOS dependencies
- `bash -n` passed for current shell scripts during 2026-05-30 review.
- `bash bootstrap.sh --dry-run --no-deps` completed on macOS during 2026-05-30
  review.

### Cleanup/archive candidates

- Ignored `.DS_Store` files exist in the working tree:
  - `.DS_Store`
  - `.fonts/.DS_Store`
  - `macos/.DS_Store`
- Tracked backup/old netplan files likely do not belong in active dotfiles:
  - `etc/netplan/01-netcfg.yaml.bak`
  - `etc/netplan/01-netcfg.yaml.old`

## Target structure

Use this target structure unless implementation reveals a better equivalent. If
changing the names, update this plan with the reason before continuing.

```text
.
├── bootstrap.sh
├── shell/
│   ├── bashrc
│   ├── bash_profile
│   ├── bash_prompt
│   ├── exports
│   ├── aliases
│   ├── functions
│   ├── path.sample
│   ├── extra.sample
│   └── dangerous.sample
├── platform/
│   ├── macos/
│   │   ├── aliases
│   │   ├── functions
│   │   ├── exports
│   │   ├── path.sample
│   │   ├── bash_profile.extra
│   │   ├── hushlogin
│   │   ├── screenrc
│   │   ├── brew.sh
│   │   └── macos-defaults.sh
│   └── linux/
│       ├── aliases
│       ├── functions
│       ├── exports
│       ├── path.sample
│       ├── bashrc.extra
│       └── gnome/
│           ├── dump-restore.sh
│           └── settings-backup.txt
├── config/
│   └── ghostty/config
├── provisioning/
│   ├── macos/
│   └── linux/
│       ├── docker/
│       ├── battery-threshold/
│       └── thinkfan/
├── hosts/
│   └── examples/
│       └── netplan/
├── scripts/
│   ├── cleanup/
│   └── maintenance/
└── samples/
    └── gitconfig
```

Notes:

- The exact layout may be simplified if preferred, but the conceptual buckets
  must remain separate:
  1. shell runtime loaded by every shell
  2. platform shell overlays
  3. local/private copied files
  4. provisioning scripts/manual setup
  5. host-specific configs
  6. samples/templates
  7. dangerous/opt-in helpers
- Do not make provisioning scripts part of default bootstrap unless explicitly
  requested.
- Do not load destructive helpers by default.

## Runtime loading model

Implement a predictable shell loading model.

### Desired load order

For interactive Bash shells:

1. shared exports
2. shared path defaults if any are truly portable
3. platform exports
4. local copied path file
5. shared aliases
6. platform aliases
7. shared functions
8. platform functions
9. optional opt-in dangerous aliases/functions, only if explicitly enabled
10. local `.extra`
11. prompt last

### Requirements

- Shared files must be safe to source on both macOS and Linux.
- Platform overlays must be loaded by platform detection, not by requiring a
  user to symlink different root files manually.
- Local/private files must be copied, not symlinked, so users can edit them per
  machine.
- `.extra` must load last so private/work-machine overrides win.
- Prompt should load after functions/exports so it can use defined
  variables/functions.
- All source operations should guard with readable-file checks.
- Avoid hard-coded user home paths like `~/` in tracked runtime files; use
  `$HOME`.

## Bootstrap model

Update `bootstrap.sh` so installation matches the target runtime model.

### Bootstrap requirements

- Keep `--dry-run`, `--force`, and `--no-deps` behavior.
- Continue to back up replaced targets when `--force` is used.
- Symlink stable shared runtime files into home:
  - `~/.bashrc`
  - `~/.bash_profile`
  - `~/.bash_prompt`
  - `~/.aliases`
  - `~/.functions`
  - `~/.exports`
  - `.curlrc` / `.wgetrc` if retained
- Copy local/private files into home if absent or when forced:
  - `~/.path`
  - `~/.extra`
  - `~/.gitconfig`
- Provide platform-specific sample fallback for copied local files:
  - prefer platform-specific sample/source when present
  - fall back to generic sample
  - never fail just because private files are absent if a sample exists
- Decide explicitly whether `.fonts` should remain symlinked by bootstrap. If
  retained, document that it is large and cross-platform but not shell runtime.
- Add a clear `--list` or dry-run output that explains what is symlinked vs
  copied and why, if feasible.
- Dependency checks should match the files actually loaded by default. Do not
  warn about dependencies for opt-in dangerous/provisioning scripts unless those
  scripts are being invoked.

## Detailed implementation phases

### Phase 1 — Preserve and prepare

Problem: Several files are ignored but still tracked, and some active files are
machine-specific or generated backups.

Steps:

- Confirm working tree is clean with `git status --short --branch`.
- Before any destructive Git operation, ask the user explicitly.
- For `.extra` and `.gitconfig`:
  - Confirm they still match `.extra_sample` and `.gitconfig_sample` or ask
    before untracking.
  - With user approval, untrack them while leaving local files in place, e.g.
    `git rm --cached .extra .gitconfig`.
  - Ensure `.gitignore` continues to ignore `.extra` and `.gitconfig`.
- For `.DS_Store` files:
  - Do not track them.
  - Clean working-tree generated files only after user approval because cleanup
    commands may remove files.
- For tracked netplan `.bak`/`.old` files:
  - Move to `hosts/examples/netplan/` only if they are useful examples, or
    untrack/remove them with user approval if they are stale backups.

Acceptance criteria:

- `.extra` and `.gitconfig` are not tracked but samples remain tracked.
- No generated `.DS_Store` files are staged/tracked.
- Backup/old netplan files are no longer active tracked config unless
  intentionally preserved as examples.
- `git status` shows only expected changes.

Verification:

- `git ls-files .extra .gitconfig`
- `git status --short --ignored`
- `git diff --stat`

### Phase 2 — Establish directory layout

Problem: Runtime files, platform files, provisioning scripts, and host-specific
configs are currently mixed.

Steps:

- Create the agreed layout buckets.
- Move current root shell files into `shell/` or keep root compatibility symlink
  sources if minimizing disruption. Pick one approach and document it in this
  plan before continuing.
- Move macOS shell overlay files under `platform/macos/`.
- Create `platform/linux/` overlay files for Linux-specific content extracted
  from root files.
- Move provisioning scripts:
  - `macos/.macos` -> `platform/macos/macos-defaults.sh` or
    `provisioning/macos/macos-defaults.sh`
  - `macos/brew.sh` -> `platform/macos/brew.sh` or `provisioning/macos/brew.sh`
  - Docker scripts -> `provisioning/linux/docker/`
  - battery threshold scripts/service -> `provisioning/linux/battery-threshold/`
  - thinkfan config -> `provisioning/linux/thinkfan/`
  - GNOME dconf script/settings -> `platform/linux/gnome/` or
    `provisioning/linux/gnome/`
- Move host/network examples:
  - netplan examples -> `hosts/examples/netplan/`
- Move utility scripts into clearer subdirectories if useful:
  - cleanup scripts under `scripts/cleanup/`
  - maintenance scripts under `scripts/maintenance/`

Acceptance criteria:

- A future reader can tell from path alone whether a file is shell runtime,
  platform overlay, provisioning, host-specific, sample, or utility.
- No provisioning or host-specific file is loaded by default shell startup.
- `git diff --name-status` clearly shows mechanical moves.

Verification:

- `find . -maxdepth 3 -type f | sort`
- `git diff --name-status`

### Phase 3 — Split shared shell content from platform overlays

Problem: Current shared files include Linux-specific, macOS-specific, dangerous,
and common content.

Steps:

#### `.exports`

- Keep only stable, non-secret, cross-platform exports in shared exports:
  - `SHELL` if still desired
  - history settings
  - locale settings
  - `EDITOR`
  - other shell defaults that are safe everywhere
- Move macOS-only exports to macOS overlay:
  - `BASH_SILENCE_DEPRECATION_WARNING`
- Move Linux-only exports to Linux overlay if needed.
- Keep secrets, Git identity, and work-machine values in `.extra` only.

#### `.path`

- Keep `.path` copied/local, not symlinked.
- Remove hard-coded user paths from tracked samples.
- Create platform path samples:
  - macOS sample for Homebrew, NVM, pnpm, rbenv
  - Linux sample for NVM, Go, `~/.local/bin`, `~/bin`, distro-specific paths if
    desired
- Prefer guarded initialization:
  - check Homebrew path before `eval "$(${brew} shellenv)"`
  - check `rbenv` before `eval "$(rbenv init -)"`
  - check NVM files before sourcing

#### `.aliases`

- Shared aliases should include only portable aliases:
  - navigation aliases
  - `g=git`
  - reload/path helpers
  - date/week if portable
  - sudo alias if desired
- Move Linux aliases to Linux overlay:
  - GNU `ls --color` defaults if not handled portably
  - `alert=notify-send...`
  - `ifactive` using `pcregrep`, unless rewritten portably
  - HTTP method aliases requiring `lwp-request`, unless considered optional
    Linux dependency
- Move macOS aliases to macOS overlay:
  - `pbcopy` clipboard alias
  - Finder/defaults/Dock/Spotlight aliases
  - Airport, PlistBuddy, AFK, etc.
- Move Docker remove-all aliases to opt-in dangerous aliases.
- Fix Python 2-era alias/function content such as
  `urlencode='python -c "import sys, urllib as ul; print ul.quote_plus(...)"'`;
  use Python 3 or remove.

#### `.functions`

- Shared functions should be portable or guard their dependencies:
  - `mkd`, `tmpd`, `gz`, `dataurl`, `targz`, `fs`, `digga`, `o`, `v`, `man` if
    portable enough
- Move Linux-specific functions to Linux overlay:
  - `clipx`
  - `isup` using `notify-send`
  - `openimage` using `feh`
  - WSL `/proc/version` handling if desired
- Move macOS-specific functions to macOS overlay:
  - `cdf`
  - `phpserver` using `ipconfig`
  - `getcertnames` if desired and tested on macOS/shared
  - Terminal CWD update if macOS-specific
- Move Docker mutating helpers to opt-in dangerous functions unless they are
  harmless build/run helpers.
- Move `reset_git_repos` to opt-in dangerous functions.
- All functions that call external commands should either guard dependencies or
  be in a platform/dangerous/provisioning file whose dependency list documents
  them.

Acceptance criteria:

- Shared shell files can be sourced on both macOS and Linux without command
  errors.
- Platform-only commands appear only in platform overlays or guarded functions.
- Dangerous helpers are not loaded unless explicit opt-in is set.

Verification:

- `bash -n` on all shell files.
- Source shared files in a clean Bash subprocess.
- On macOS, run bootstrap dry-run and start a new shell.
- On Linux, run bootstrap dry-run and start a new shell when available.

### Phase 4 — Implement opt-in dangerous helpers

Problem: Destructive helpers currently load by default.

Dangerous current examples:

- `dc_stop_all`, `dc_rm_all`, `di_rmi_all`
- `docker_stop_containers`
- `docker_rm_containers`
- `docker_rmi_images`
- `reset_git_repos`
- cleanup aliases/scripts that remove `.DS_Store` or trash/system files

Steps:

- Create an opt-in file such as `shell/dangerous.sample` or `shell/dangerous`.
- Do not source it by default.
- Choose an explicit opt-in mechanism, for example:
  - source `~/.dotfiles_dangerous` only if the local user creates it
  - or load dangerous helpers only when `DOTFILES_ENABLE_DANGEROUS=1`
- Add warning comments in the dangerous file explaining what it can
  delete/reset.
- Keep dangerous helper names explicit; avoid short aliases for destructive
  operations unless user insists.

Acceptance criteria:

- A default shell has no remove-all Docker aliases/functions and no
  `reset_git_repos`.
- A user can opt in locally without modifying tracked shared files.
- Bootstrap dependency checks do not warn about Docker solely because opt-in
  helpers exist.

Verification:

- In a default shell: `type reset_git_repos` should fail.
- In an opt-in test shell: dangerous helpers should load.

### Phase 5 — Modernize bootstrap and dependency checks

Problem: Bootstrap dependency checks currently reflect mixed old runtime content
and provisioning scripts.

Steps:

- Update dependency arrays after splitting files.
- Separate dependency categories:
  - `common runtime`
  - `macOS runtime`
  - `Linux runtime`
  - `optional/dangerous`
  - `provisioning` only when provisioning scripts are invoked
- Make bootstrap paths repo-relative rather than assuming `$HOME/dotfiles` if
  feasible:
  - use the directory of `bootstrap.sh` as `DOTFILES_DIR` by default
  - allow override with environment variable if useful
- Ensure bootstrap can be run from any current working directory.
- Preserve existing safety behavior for `--force` backups.

Acceptance criteria:

- Dry-run output is understandable and distinguishes symlink/copy/platform
  decisions.
- Dependency warnings only mention default-loaded files unless optional modes
  are requested.
- Bootstrap works when run from the repo path even if the repo is not exactly
  `$HOME/dotfiles`, or documents the `$HOME/dotfiles` assumption clearly.

Verification:

- `bash bootstrap.sh --dry-run --no-deps`
- `bash bootstrap.sh --dry-run`
- `bash -n bootstrap.sh`

### Phase 6 — Provisioning scripts review and quarantine

Problem: Provisioning scripts are useful but risky/outdated/machine-specific.

Steps:

- Mark provisioning scripts as manual, not part of default bootstrap.
- Add guardrails to scripts that mutate system state:
  - usage text
  - platform checks
  - root/sudo checks
  - dry-run where practical
  - confirmation prompts for destructive operations
- Modernize macOS Homebrew script:
  - remove deprecated install flags or replace with current equivalents
  - guard symlink creation for `sha256sum`
  - avoid assuming Intel vs Apple Silicon paths; use `brew --prefix`
- Quarantine or document `macos-defaults.sh` as personal/opinionated and
  destructive.
- For Linux Docker scripts:
  - ensure root/sudo handling is explicit
  - avoid relying on `$USER` under sudo without checking intended target user
  - make removal script clearly destructive and confirmation-gated
- For battery threshold, thinkfan, and netplan:
  - keep as host-specific examples unless explicitly installing on matching
    hardware/host
  - document that `/sys/class/hwmon` and network interface names vary

Acceptance criteria:

- Provisioning scripts are not invoked by normal shell bootstrap.
- Each provisioning script states platform, prerequisites, what it changes, and
  how to verify.
- Destructive scripts require explicit confirmation if executed interactively.

Verification:

- `bash -n` on provisioning scripts.
- Manual dry-run/help checks where implemented.

### Phase 7 — Documentation and final validation

Problem: A future user/agent needs a map of how to use and maintain the repo.

Steps:

- Add or update a repo README if the user wants repo documentation. If not, keep
  durable operational details in LUAM and comments in scripts.
- Document:
  - install/bootstrap command
  - symlinked vs copied files
  - macOS/Linux overlay loading
  - private file workflow
  - dangerous helper opt-in
  - provisioning scripts are manual
- Run final validation:
  - `git status --short --branch`
  - `bash -n` on all shell scripts
  - bootstrap dry-run with deps disabled
  - bootstrap dry-run with deps enabled
  - shell source smoke tests

Acceptance criteria:

- Fresh clone instructions are understandable.
- Default bootstrap is safe and cross-platform-aware.
- Runtime shell files are separated from provisioning and host-specific
  material.
- LUAM plan reflects final outcome and any intentional deviations.

## Out of scope unless user explicitly asks

- Removing large font files from Git history.
- Replacing Bash with Zsh/fish.
- Fully testing macOS defaults or Linux provisioning scripts on real machines
  during this plan unless access is available.
- Running destructive cleanup/removal commands without explicit user approval.
- Applying host-specific netplan, thinkfan, or battery threshold configs
  automatically.

## Global safety rules for this plan

- Ask before running any command that invokes `rm` or removes/untracks files.
- Ask before running provisioning scripts or commands that require
  sudo/system-level changes.
- Prefer `--dry-run`, syntax checks, and `git diff` review before applying
  changes.
- Keep local/private data out of tracked files.
- Update this LUAM plan whenever implementation discovers that a proposed
  structure should change.

## Progress

- 2026-05-30: 2026-05-30 follow-up fix: User reported macOS reload produced
  'bash: __vsc_prompt_cmd_original: command not found'. Added shell/bashrc
  startup guard that prunes known VS Code PROMPT_COMMAND hooks
  (__vsc_prompt_cmd_original, __vsc_update_prompt, __vsc_update_cwd) when their
  backing function is unavailable before dotfiles append prompt commands.
  Verified with bash -n and a simulated inherited PROMPT_COMMAND. Committed as
  c680b16 prune stale vscode prompt hooks on shell startup.

- 2026-05-30: 2026-05-30 bootstrap applied: Ran ./bootstrap.sh --force-symlinks
  on main. It backed up and rewired home symlinks for .aliases, .bash_profile,
  .bash_prompt, .bashrc, .exports, .functions, .hushlogin, .screenrc; created
  symlinks for .curlrc, .wgetrc, .fonts; and skipped copied local/private files
  .path, .extra, .gitconfig. Verified symlinks point to new shell/platform
  paths, copied files remain regular files, and interactive Bash smoke test on
  macOS reports DOTFILES_PLATFORM=macos, macOS alias loads, path function loads,
  and reset_git_repos remains unavailable by default. Rebuilt LUAM graph for the
  restructured repo. Main is ahead of origin by 2 commits.

- 2026-05-30: 2026-05-30 merge pass: Committed worktree branch (08005ca
  reorganize dotfiles for cross-platform bootstrap) and fast-forward merged into
  main. Created main-bak beforehand as a snapshot of pre-merge main. After
  merge, dry-run of bootstrap --force showed it would also overwrite copied
  local files (.path/.extra/.gitconfig) with samples, so added safer
  --force-symlinks mode in commit 37ccb05. Validation passed: bash -n on
  bootstrap/runtime/provisioning scripts, git diff --check, and bootstrap
  --dry-run --force-symlinks. Main is now ahead of origin by 2 commits. Real
  home symlink rewiring has not been run yet; recommended command is
  ./bootstrap.sh --force-symlinks after user confirms dry-run output.

- 2026-05-30: 2026-05-30 implementation pass: Created isolated worktree
  ~/dotfiles-reorg on branch reorganize-cross-platform-dotfiles and performed
  the cross-platform restructure there only. Implemented shell/, platform/macos,
  platform/linux, provisioning/, hosts/examples, scripts cleanup/maintenance,
  samples, README, rewritten bootstrap with OS auto-detection and
  symlink-vs-copy behavior, shared/platform shell loader, platform path samples,
  opt-in shell/dangerous helpers, and provisioning guardrails. Validation
  passed: bash -n on runtime/provisioning scripts, git diff --check, bootstrap
  --dry-run --no-deps, bootstrap --dry-run on macOS, and interactive Bash smoke
  tests confirming macOS overlay loads and dangerous helpers are off by
  default/on with DOTFILES_ENABLE_DANGEROUS=1. No merge performed. Worktree has
  uncommitted review changes.
