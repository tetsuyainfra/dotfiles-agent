#!/bin/bash
set -euo pipefail

# ~/ 直下にリンクするパッケージ（例: foo/.foorc -> ~/.foorc）
STOW_HOME_PACKAGES=(
  bash
  profile
)

# ~/.config/<パッケージ名>/ 配下にリンクするパッケージ（例: git/config -> ~/.config/git/config）
STOW_CONFIG_PACKAGES=(
  git
)

FORCE=false
for arg in "$@"; do
  case "$arg" in
    -f|--force)
      FORCE=true
      ;;
    -h|--help)
      echo "Usage: $0 [-f|--force]"
      echo "  -f, --force  Remove existing conflicting files before stowing"
      exit 0
      ;;
    *)
      echo "Unknown option: $arg" >&2
      echo "Usage: $0 [-f|--force]" >&2
      exit 1
      ;;
  esac
done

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

remove_conflicts() {
  local pkg_dir="$1"
  local dest_dir="$2"
  local src rel target

  while IFS= read -r -d '' src; do
    rel="${src#"$pkg_dir/"}"
    target="$dest_dir/$rel"

    # すでにこの dotfiles 内の対象ファイルへのリンクなら削除しない
    if [ -L "$target" ] && [ "$(readlink -f "$target" 2>/dev/null || true)" = "$(readlink -f "$src" 2>/dev/null || true)" ]; then
      continue
    fi

    if [ -f "$target" ] || [ -L "$target" ]; then
      echo "REMOVE (force): $target"
      rm -f "$target"
    fi
  done < <(find "$pkg_dir" \( -type f -o -type l \) -print0)
}

# --no-folding を指定してディレクトリ自体がシンボリックリンク化されるのを防ぎ、
# ファイル単位でリンクを作成する
if [ "${#STOW_HOME_PACKAGES[@]}" -gt 0 ]; then
  if [ "$FORCE" = true ]; then
    for pkg in "${STOW_HOME_PACKAGES[@]}"; do
      remove_conflicts "$DOTFILES_DIR/$pkg" "$TARGET_DIR"
    done
  fi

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
    if [ "$FORCE" = true ]; then
      remove_conflicts "$DOTFILES_DIR/$pkg" "$CONFIG_DIR/$pkg"
    fi
    stow \
      --dir="$DOTFILES_DIR" \
      --target="$CONFIG_DIR/$pkg" \
      --restow \
      --no-folding \
      --verbose \
      "$pkg"
  done
fi
