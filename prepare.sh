#!/bin/bash
set -euo pipefail

# インストールするパッケージ（Debian/Ubuntu・Fedora 共通）
PACKAGES=(
  stow
  direnv
  curl
)

# ディストリビューション固有のパッケージ（パッケージ名が異なる場合などに追記）
APT_PACKAGES=()
DNF_PACKAGES=()

if [ ! -f /etc/os-release ]; then
  echo "Unsupported OS: /etc/os-release not found." >&2
  exit 1
fi

# shellcheck source=/dev/null
. /etc/os-release

OS_FAMILY=""
case " ${ID:-} ${ID_LIKE:-} " in
  *" debian "*|*" ubuntu "*)
    OS_FAMILY="debian"
    ;;
  *" fedora "*)
    OS_FAMILY="fedora"
    ;;
  *)
    echo "Unsupported distribution: ${ID:-unknown}" >&2
    exit 1
    ;;
esac

SUDO=""
if [ "$(id -u)" -ne 0 ]; then
  SUDO="sudo"
fi

pkgs=()
if [ "${#PACKAGES[@]}" -gt 0 ]; then
  pkgs+=("${PACKAGES[@]}")
fi

case "$OS_FAMILY" in
  debian)
    if [ "${#APT_PACKAGES[@]}" -gt 0 ]; then
      pkgs+=("${APT_PACKAGES[@]}")
    fi
    if [ "${#pkgs[@]}" -gt 0 ]; then
      $SUDO apt-get update
      $SUDO apt-get install -y "${pkgs[@]}"
    fi
    ;;
  fedora)
    if [ "${#DNF_PACKAGES[@]}" -gt 0 ]; then
      pkgs+=("${DNF_PACKAGES[@]}")
    fi
    if [ "${#pkgs[@]}" -gt 0 ]; then
      $SUDO dnf install -y "${pkgs[@]}"
    fi
    ;;
esac

# mise を ~/.local/bin/mise にインストール
MISE_BIN="$HOME/.local/bin/mise"
if [ ! -x "$MISE_BIN" ]; then
  mkdir -p "$HOME/.local/bin"
  curl -fsSL https://mise.run | MISE_INSTALL_PATH="$MISE_BIN" sh
fi

# スクリプト内の後続処理向けに ~/.local/bin を PATH に追加
case ":$PATH:" in
  *":$HOME/.local/bin:"*) ;;
  *) export PATH="$HOME/.local/bin:$PATH" ;;
esac
