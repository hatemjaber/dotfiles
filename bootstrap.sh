#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1 && pwd)"
DOTFILES_DIR="${DOTFILES_DIR:-$SCRIPT_DIR}"
LOCAL_BIN_DIR="${HOME}/.local/bin"

DRY_RUN=false
FORCE=false
FORCE_SYMLINKS=false
CHECK_DEPS=true

COMMON_SYMLINK_ITEMS=(
  "shell/aliases|.aliases|shared shell aliases"
  "shell/bash_profile|.bash_profile|shared Bash login entrypoint"
  "shell/bash_prompt|.bash_prompt|shared Bash prompt"
  "shell/bashrc|.bashrc|shared interactive Bash loader"
  "shell/curlrc|.curlrc|shared curl defaults"
  "shell/exports|.exports|shared non-secret exports"
  "shell/functions|.functions|shared shell functions"
  "shell/wgetrc|.wgetrc|shared wget defaults"
  ".fonts|.fonts|font collection"
)

MACOS_SYMLINK_ITEMS=(
  "platform/macos/hushlogin|.hushlogin|macOS login banner suppression"
  "platform/macos/screenrc|.screenrc|macOS screen defaults"
)

COMMON_COMMANDS=(
  "bash|run these dotfiles"
  "git|prompt status and git alias workflows"
  "python3|HTTP server, python alias target, and urlencode helper"
  "gzip|gz helper"
  "bc|gz compression ratio math"
  "file|dataurl MIME detection"
  "openssl|dataurl and certificate helpers"
  "tar|targz helper"
  "stat|targz archive size reporting"
  "du|fs size helper"
  "curl|isup and install script workflows"
  "vim|v helper and editor workflows"
  "dig|digga helper"
)

LINUX_COMMANDS=(
  "dircolors|GNU ls colors"
  "xdg-open|open/o helper fallback"
  "xclip|clipx clipboard helper"
  "notify-send|alert and isup desktop notifications"
  "feh|openimage helper"
  "pcregrep|ifactive alias"
  "lwp-request|HTTP method aliases"
)

MACOS_COMMANDS=(
  "pbcopy|clipboard alias"
  "defaults|Finder/Desktop defaults aliases"
  "killall|restart Finder/SystemUIServer after defaults changes"
  "mdutil|Spotlight aliases"
  "osascript|cdf Finder-directory helper"
  "ipconfig|phpserver IP lookup"
)

log() {
  printf '[bootstrap] %s\n' "$1"
}

warn() {
  printf '[bootstrap][warn] %s\n' "$1" >&2
}

run() {
  if $DRY_RUN; then
    printf '[dry-run] '
    printf '%q ' "$@"
    printf '\n'
  else
    "$@"
  fi
}

usage() {
  cat <<'EOF'
Usage: bootstrap.sh [--dry-run] [--force] [--force-symlinks] [--no-deps]

Installs cross-platform dotfiles using this model:
  symlink stable shared runtime files
  symlink small platform runtime files where appropriate
  copy local/private files from platform samples only when missing

Options:
  --dry-run        Show what would happen without making changes
  --force          Replace existing files/symlinks/directories, backing them up first
  --force-symlinks Replace existing symlink targets only; preserve copied local files
  --no-deps        Skip dependency inventory checks
  -h, --help  Show this help
EOF
}

parse_args() {
  while (($#)); do
    case "$1" in
      --dry-run) DRY_RUN=true ;;
      --force)   FORCE=true ;;
      --force-symlinks) FORCE_SYMLINKS=true ;;
      --no-deps) CHECK_DEPS=false ;;
      -h|--help)
        usage
        exit 0
        ;;
      *)
        warn "Unknown argument: $1"
        usage
        exit 1
        ;;
    esac
    shift
  done
}

platform_name() {
  case "$(uname -s)" in
    Darwin) printf 'macos' ;;
    Linux)  printf 'linux' ;;
    *)      printf 'unknown' ;;
  esac
}

ensure_exists() {
  local path="$1"
  if [[ ! -e "$path" ]]; then
    warn "Source does not exist: $path"
    return 1
  fi
  return 0
}

target_exists() {
  local target="$1"
  [[ -e "$target" || -L "$target" ]]
}

backup_target() {
  local target="$1"
  local backup="${target}.bak.$(date +%Y%m%d%H%M%S)"
  log "Backing up existing target: $target -> $backup"
  run mv "$target" "$backup"
}

create_symlink() {
  local source_rel="$1"
  local target_name="$2"
  local reason="$3"
  local source="${DOTFILES_DIR}/${source_rel}"
  local target="${HOME}/${target_name}"

  ensure_exists "$source" || return 0

  if [[ -L "$target" ]]; then
    local current_target
    current_target="$(readlink "$target" || true)"
    if [[ "$current_target" == "$source" ]]; then
      log "Symlink already correct (${reason}): $target -> $source"
      return 0
    fi
  fi

  if target_exists "$target"; then
    if ! $FORCE && ! $FORCE_SYMLINKS; then
      log "Exists, skipping symlink (${reason}): $target"
      return 0
    fi
    backup_target "$target"
  fi

  log "Symlinking (${reason}): $target -> $source"
  run ln -s "$source" "$target"
}

first_existing_source() {
  local candidate
  for candidate in "$@"; do
    if [[ -e "${DOTFILES_DIR}/${candidate}" ]]; then
      printf '%s' "${DOTFILES_DIR}/${candidate}"
      return 0
    fi
  done
  printf '%s' "${DOTFILES_DIR}/$1"
  return 1
}

copy_item_from_candidates() {
  local target_name="$1"
  local reason="$2"
  shift 2

  local source
  source="$(first_existing_source "$@")"
  local target="${HOME}/${target_name}"

  ensure_exists "$source" || return 0

  if target_exists "$target"; then
    if ! $FORCE; then
      log "Exists, skipping copied local file (${reason}): $target"
      return 0
    fi
    backup_target "$target"
  fi

  log "Copying local file (${reason}): $source -> $target"
  run cp -a "$source" "$target"
}

check_command_group() {
  local label="$1"
  shift

  local missing=()
  local entry cmd reason
  for entry in "$@"; do
    cmd="${entry%%|*}"
    reason="${entry#*|}"
    if ! command -v "$cmd" >/dev/null 2>&1; then
      missing+=("${cmd}: ${reason}")
    fi
  done

  if ((${#missing[@]} == 0)); then
    log "Dependency check (${label}): all commands found"
    return 0
  fi

  warn "Dependency check (${label}): missing ${#missing[@]} command(s)"
  for entry in "${missing[@]}"; do
    warn "  ${entry}"
  done
}

check_dependencies() {
  local platform="$1"

  check_command_group "common runtime" "${COMMON_COMMANDS[@]}"
  case "$platform" in
    macos) check_command_group "macOS runtime" "${MACOS_COMMANDS[@]}" ;;
    linux) check_command_group "Linux runtime" "${LINUX_COMMANDS[@]}" ;;
    *) warn "Dependency check: unknown platform $(uname -s); only common commands checked" ;;
  esac
}

install_symlink_group() {
  local entry source_rel target_name reason
  for entry in "$@"; do
    IFS='|' read -r source_rel target_name reason <<< "$entry"
    create_symlink "$source_rel" "$target_name" "$reason"
  done
}

main() {
  parse_args "$@"
  local platform
  platform="$(platform_name)"

  if [[ ! -d "$DOTFILES_DIR" ]]; then
    printf 'Error: dotfiles directory not found: %s\n' "$DOTFILES_DIR" >&2
    exit 1
  fi

  if [[ ! -d "$LOCAL_BIN_DIR" ]]; then
    log "Creating directory: $LOCAL_BIN_DIR"
    run mkdir -p "$LOCAL_BIN_DIR"
  else
    log "Directory already exists: $LOCAL_BIN_DIR"
  fi

  log "Repository: $DOTFILES_DIR"
  log "Detected platform: $platform"

  install_symlink_group "${COMMON_SYMLINK_ITEMS[@]}"
  if [[ "$platform" == "macos" ]]; then
    install_symlink_group "${MACOS_SYMLINK_ITEMS[@]}"
  fi

  copy_item_from_candidates ".path" "machine-local PATH/tool initialization" \
    "platform/${platform}/path.sample" \
    "shell/path.sample"
  copy_item_from_candidates ".extra" "private/local shell overrides" \
    "platform/${platform}/extra.sample" \
    "shell/extra.sample"
  copy_item_from_candidates ".gitconfig" "private/local Git configuration" \
    "platform/${platform}/gitconfig.sample" \
    "samples/gitconfig"

  if $CHECK_DEPS; then
    check_dependencies "$platform"
  fi

  log "Done. Provisioning scripts were not run; invoke them manually from provisioning/ when needed."
}

main "$@"
