---
name: dotfiles-follow-up-enhancements
description: "Optional follow-up improvements after the completed macOS/Linux dotfiles reorganization: bootstrap health checks, optional config installers, PATH helpers, sample docs, completions organization, provisioning guardrails, and recovery notes."
type: plan
project: dotfiles
scope: general
status: pending
created: 2026-05-30
---

# Plan: dotfiles-follow-up-enhancements

Track optional improvements after the cross-platform dotfiles reorganization was completed and validated on macOS and Linux.

## Context

The main reorganization is complete:

- Shared shell runtime lives under `shell/`.
- Platform overlays live under `platform/macos/` and `platform/linux/`.
- Local/private files `.path`, `.extra`, and `.gitconfig` are copied/preserved, not symlinked.
- Provisioning and host-specific configs are manual.
- Dangerous helpers are opt-in via `shell/dangerous`.
- `bootstrap.sh` auto-detects OS and has `--force-symlinks` for safe transition rewiring.

These items are enhancements, not blockers.

## Recommendations

### 1. Add a bootstrap health/check mode

Add a command such as:

```bash
./bootstrap.sh --check
```

It should verify:

- expected symlinks point to repo files
- `.path`, `.extra`, and `.gitconfig` exist and are regular files
- platform detection works
- platform overlays are loadable
- dangerous helpers are not loaded by default

Acceptance criteria:

- `./bootstrap.sh --check` exits non-zero on broken symlinks or missing required runtime files.
- Output clearly distinguishes OK, warning, and error states.

### 2. Add optional config installers

Current organized configs such as `config/ghostty/config` are not installed by bootstrap. Consider an optional installer model, for example:

```bash
./bootstrap.sh --install-config ghostty
```

or separate scripts under `scripts/install/`.

Acceptance criteria:

- Config installers are opt-in only.
- Dry-run output shows target paths before changing anything.
- Existing user configs are backed up or skipped unless forced.

### 3. Improve PATH helpers

Add reusable local helpers to avoid duplicate PATH entries, e.g. `path_prepend` and `path_append`, and consider documenting them in `shell/path.sample`, `platform/macos/path.sample`, and `platform/linux/path.sample`.

Acceptance criteria:

- Samples show how to add Rust/Cargo, Deno, Go, pnpm, Homebrew, and local bin paths without duplicate entries.
- Existing local `.path` files can adopt the helpers gradually.

### 4. Expand sample-file documentation

Strengthen comments in:

- `shell/path.sample`
- `shell/extra.sample`
- `samples/gitconfig`

Clarify:

- `.path` is for local tool paths and PATH mutation.
- `.extra` is for private/work/secret/machine-specific exports and overrides.
- `samples/gitconfig` is a template and real identity belongs in local `~/.gitconfig` or `~/.extra`.

Acceptance criteria:

- A new user can decide where to put Rust, Go, Deno, AWS, Git identity, and work-specific values by reading the samples.

### 5. Consider shell completions organization

If completions grow, add structure such as:

```text
shell/completions/
platform/macos/completions/
platform/linux/completions/
```

Acceptance criteria:

- Completion loading is guarded and does not error when tools are absent.
- Platform-specific completions stay in platform overlays.

### 6. Add stronger provisioning guardrails

Provisioning scripts are manual, but should eventually expose consistent help/dry-run behavior where practical.

Targets:

- `provisioning/macos/macos-defaults.sh`
- `provisioning/macos/brew.sh`
- `provisioning/linux/docker/*`
- `provisioning/linux/battery-threshold/*`

Acceptance criteria:

- Scripts document platform, prerequisites, effects, and verification.
- Destructive scripts require confirmation.
- Scripts that can support `--dry-run` do so.

### 7. Add recovery notes to README

Document how to recover from the migration or a bad bootstrap:

- use `main-bak` while it exists
- restore `~/.file.bak.TIMESTAMP` backups
- rerun `./bootstrap.sh --force-symlinks`
- distinguish symlinked files from copied local files

Acceptance criteria:

- README has a concise recovery/troubleshooting section.

## Out of scope

- Reworking the core cross-platform layout again unless new issues appear.
- Automatically running provisioning scripts during normal bootstrap.
- Removing large font history from Git.
