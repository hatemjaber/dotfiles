#!/usr/bin/env bash
set -euo pipefail

# macOS Homebrew provisioning. Manual script; bootstrap.sh does not run this.
# Review before use. It installs/upgrades packages on the current Mac.

if ! command -v brew >/dev/null 2>&1; then
  printf 'Homebrew is not installed. Install it first from https://brew.sh/\n' >&2
  exit 1
fi

brew update
brew upgrade

BREW_PREFIX="$(brew --prefix)"

brew install coreutils
if [ -x "${BREW_PREFIX}/bin/gsha256sum" ] && [ ! -e "${BREW_PREFIX}/bin/sha256sum" ]; then
  ln -s "${BREW_PREFIX}/bin/gsha256sum" "${BREW_PREFIX}/bin/sha256sum"
fi

brew install moreutils
brew install findutils
brew install gnu-sed
brew install bash
brew install bash-completion@2

if ! grep -Fq "${BREW_PREFIX}/bin/bash" /etc/shells; then
  echo "${BREW_PREFIX}/bin/bash" | sudo tee -a /etc/shells >/dev/null
fi
if [ "${SHELL:-}" != "${BREW_PREFIX}/bin/bash" ]; then
  chsh -s "${BREW_PREFIX}/bin/bash"
fi

brew install wget
brew install gnupg
brew install vim
brew install grep
brew install openssh
brew install screen

# Font/web tooling. Taps may change over time; keep this section manual.
brew tap bramstein/webfonttools || true
brew install sfnt2woff || true
brew install sfnt2woff-zopfli || true
brew install woff2 || true

brew install ack
brew install git
brew install git-lfs
brew install ghostscript
brew install imagemagick
brew install lua
brew install lynx
brew install p7zip
brew install pigz
brew install pv
brew install rename
brew install rlwrap
brew install ssh-copy-id
brew install tree
brew install vbindiff
brew install zopfli

brew cleanup
