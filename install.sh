#!/usr/bin/env bash
set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DRY_RUN=false
SKIP_BREW=false

for arg in "$@"; do
  case "$arg" in
    --dry-run) DRY_RUN=true ;;
    --skip-brew) SKIP_BREW=true ;;
    -h|--help)
      echo "Usage: ./install.sh [--dry-run] [--skip-brew]"
      exit 0
      ;;
  esac
done

run() {
  if [ "$DRY_RUN" = true ]; then
    echo "[dry-run] $*"
  else
    "$@"
  fi
}

echo "==> Dotfiles directory: $DOTFILES"

# 1. Homebrew + Brewfile
if [ "$SKIP_BREW" = false ]; then
  if ! command -v brew >/dev/null 2>&1; then
    echo "==> Installing Homebrew..."
    if [ "$DRY_RUN" = true ]; then
      echo "[dry-run] install homebrew"
    else
      /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
      eval "$(/opt/homebrew/bin/brew shellenv)"
    fi
  fi

  if [ -f "$DOTFILES/Brewfile" ]; then
    echo "==> Installing Homebrew packages & apps from Brewfile..."
    run brew bundle --file="$DOTFILES/Brewfile"
  fi
fi

# 2. Oh My Zsh + Custom Theme & Plugins
if [ ! -d "$HOME/.oh-my-zsh" ]; then
  echo "==> Installing Oh My Zsh..."
  if [ "$DRY_RUN" = true ]; then
    echo "[dry-run] install oh-my-zsh"
  else
    RUNZSH=no CHSH=no sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
  fi
fi

ZSH_CUSTOM="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"

clone_if_missing() {
  local repo="$1"
  local dest="$2"
  if [ ! -d "$dest" ]; then
    echo "==> Cloning $(basename "$dest")..."
    run git clone --depth=1 "$repo" "$dest"
  else
    echo "OK: $(basename "$dest") already installed"
  fi
}

clone_if_missing "https://github.com/romkatv/powerlevel10k.git" "$ZSH_CUSTOM/themes/powerlevel10k"
clone_if_missing "https://github.com/zsh-users/zsh-autosuggestions.git" "$ZSH_CUSTOM/plugins/zsh-autosuggestions"
clone_if_missing "https://github.com/zsh-users/zsh-syntax-highlighting.git" "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting"

# 3. Symlink Configs
link_item() {
  local src="$1"
  local dst="$2"

  if [ ! -e "$src" ]; then
    echo "SKIP (source missing): $src"
    return
  fi

  run mkdir -p "$(dirname "$dst")"

  if [ -L "$dst" ] && [ "$(readlink "$dst")" = "$src" ]; then
    echo "OK: $dst -> $src"
    return
  fi

  if [ -e "$dst" ] || [ -L "$dst" ]; then
    local backup="${dst}.backup.$(date +%Y%m%d%H%M%S)"
    echo "BACKUP: $dst -> $backup"
    run mv "$dst" "$backup"
  fi

  echo "LINK: $dst -> $src"
  run ln -s "$src" "$dst"
}

echo "==> Linking configuration files..."
link_item "$DOTFILES/zsh/.zshrc" "$HOME/.zshrc"
link_item "$DOTFILES/zsh/.zprofile" "$HOME/.zprofile"
link_item "$DOTFILES/zsh/.p10k.zsh" "$HOME/.p10k.zsh"
link_item "$DOTFILES/aerospace.toml" "$HOME/.config/aerospace/aerospace.toml"
link_item "$DOTFILES/nvim" "$HOME/.config/nvim"
link_item "$DOTFILES/doom" "$HOME/.config/doom"
link_item "$DOTFILES/kitty" "$HOME/.config/kitty"
link_item "$DOTFILES/ghostty/config" "$HOME/Library/Application Support/com.mitchellh.ghostty/config"
link_item "$DOTFILES/linearmouse/linearmouse.json" "$HOME/.config/linearmouse/linearmouse.json"
link_item "$DOTFILES/zed/settings.json" "$HOME/.config/zed/settings.json"
link_item "$DOTFILES/neofetch/config.conf" "$HOME/.config/neofetch/config.conf"
link_item "$DOTFILES/vscode/settings.json" "$HOME/Library/Application Support/Code/User/settings.json"
link_item "$DOTFILES/vscode/keybindings.json" "$HOME/Library/Application Support/Code/User/keybindings.json"

echo ""
echo "Done! Restart your terminal (or run 'exec zsh') to apply shell changes."
