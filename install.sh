#!/usr/bin/env bash
# Installs this Neovim config and everything it needs.
#   ./install.sh                 everything
#   ./install.sh --no-packages   leave system packages alone
set -euo pipefail

REPO="${NVIM_REPO:-https://github.com/99brutyan/nvim-dotfiles.git}"
TARGET="${XDG_CONFIG_HOME:-$HOME/.config}/nvim"
PACKAGES=true

for arg in "$@"; do
  case "$arg" in
    --no-packages) PACKAGES=false ;;
    -h | --help) sed -n '2,4s/^# \{0,1\}//p' "$0"; exit 0 ;;
    *) echo "Unknown option: $arg" >&2; exit 1 ;;
  esac
done

step() { printf '\n\033[1;34m==>\033[0m \033[1m%s\033[0m\n' "$1"; }
warn() { printf '\033[1;33mNote:\033[0m %s\n' "$1"; }
die() { printf '\033[1;31mError:\033[0m %s\n' "$1" >&2; exit 1; }
has() { command -v "$1" >/dev/null 2>&1; }

install_packages() {
  # keep password and yes/no questions working with `curl ... | bash`
  if { : </dev/tty; } 2>/dev/null; then exec 3</dev/tty; else exec 3</dev/null; fi
  if has pacman; then
    sudo pacman -S --needed neovim git curl unzip base-devel nodejs npm python ripgrep \
      clang gdb lazygit wl-clipboard ttf-jetbrains-mono-nerd <&3
  elif has apt-get; then
    sudo apt-get update <&3
    sudo apt-get install neovim git curl unzip build-essential nodejs npm python3 python3-venv \
      ripgrep clang-format gdb wl-clipboard <&3
  elif has dnf; then
    sudo dnf install neovim git curl unzip gcc gcc-c++ make nodejs npm python3 ripgrep \
      clang-tools-extra gdb wl-clipboard <&3
  elif has brew; then
    brew install neovim git node python ripgrep clang-format gdb lazygit
    brew install --cask font-jetbrains-mono-nerd-font
  else
    warn "Unknown package manager, continuing with what is installed"
  fi
  exec 3<&-
}

if $PACKAGES; then
  step "System packages"
  install_packages
fi

step "Checking requirements"
for tool in nvim git curl unzip tar node npm python3; do
  has "$tool" || die "$tool is missing. Install it and run this script again."
done
has cc || has gcc || has clang || die "A C compiler is missing (gcc or clang)."
nvim --headless -u NONE "+lua if vim.fn.has 'nvim-0.12' == 0 then vim.cmd 'cquit' end" +qa 2>/dev/null \
  || die "Neovim 0.12 or newer is needed, this is $(nvim --version | head -n 1). See https://github.com/neovim/neovim/releases"
has rg || warn "ripgrep is missing: searching text in a project will not work"
has lazygit || warn "lazygit is missing: Space g g will not work. See https://github.com/jesseduffield/lazygit#installation"
has gdb || warn "gdb is missing: the C/C++ debugger will not work"
has clang-format || warn "clang-format is missing: C/C++ files will not be formatted"
echo "ok"

step "Config"
here="$(cd "$(dirname "${BASH_SOURCE[0]:-.}")" && pwd -P)"
if [ -f "$here/init.lua" ] && [ -d "$TARGET" ] && [ "$here" = "$(cd "$TARGET" && pwd -P)" ]; then
  echo "Already in $TARGET"
else
  if [ -e "$TARGET" ] || [ -L "$TARGET" ]; then
    old="$TARGET.old-$(date +%Y%m%d-%H%M%S)"
    mv "$TARGET" "$old"
    echo "Your old config is now in $old"
  fi
  mkdir -p "$(dirname "$TARGET")"
  git clone "$REPO" "$TARGET"
fi

step "Plugins"
# the first start may pick newer versions, so go back to the tested ones
lock="$(mktemp)"
cp "$TARGET/lazy-lock.json" "$lock"
nvim --headless "+Lazy! install" +qa
cp "$lock" "$TARGET/lazy-lock.json"
rm -f "$lock"
nvim --headless "+Lazy! restore" +qa
nvim --headless "+lua require('base46').load_all_highlights()" +qa

step "Language tools (takes a few minutes)"
nvim --headless "+lua if not require('setup').run() then vim.cmd 'cquit' end" +qa \
  || warn "Some tools are missing. Open nvim and run :SetupTools to try again."

step "Done"
echo "Start nvim and press Space ? to search all keys."
echo "Icons need a Nerd Font in your terminal, for example JetBrainsMono Nerd Font."
