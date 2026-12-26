#!/bin/bash
set -euo pipefail

# ~/ 直下にリンクするパッケージ（例: foo/.foorc -> ~/.foorc）
STOW_HOME_PACKAGES=()

# ~/.config/<パッケージ名>/ 配下にリンクするパッケージ（例: git/config -> ~/.config/git/config）
STOW_CONFIG_PACKAGES=(
  git
)

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET_DIR="${TARGET_DIR:-$HOME}"
if [ -n "${CONFIG_DIR:-}" ]; then
  :
elif [ "$TARGET_DIR" = "$HOME" ] && [ -n "${XDG_CONFIG_HOME:-}" ]; then
  CONFIG_DIR="$XDG_CONFIG_HOME"
else
  CONFIG_DIR="$TARGET_DIR/.config"
fi

if ! command -v stow >/dev/null 2>&1; then
  echo "Error: stow is not installed. Run ./prepare.sh first." >&2
  exit 1
fi

# --no-folding を指定してディレクトリ自体がシンボリックリンク化されるのを防ぎ、
# ファイル単位でリンクを作成する
if [ "${#STOW_HOME_PACKAGES[@]}" -gt 0 ]; then
  stow \
    --dir="$DOTFILES_DIR" \
    --target="$TARGET_DIR" \
    --restow \
    --no-folding \
    --verbose \
    "${STOW_HOME_PACKAGES[@]}"
fi

if [ "${#STOW_CONFIG_PACKAGES[@]}" -gt 0 ]; then
  for pkg in "${STOW_CONFIG_PACKAGES[@]}"; do
    mkdir -p "$CONFIG_DIR/$pkg"
    stow \
      --dir="$DOTFILES_DIR" \
      --target="$CONFIG_DIR/$pkg" \
      --restow \
      --no-folding \
      --verbose \
      "$pkg"
  done
fi
