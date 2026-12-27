#!/usr/bin/env bash

# packages
pkgs=(
  anki
  bat
  eza
  fish
  fzf
  fd
  sd
  godot-mono
  keyd
  proton-vpn-gtk-app
  ruff
  neovim-nightly-bin
  steam
  ttf-fira-code
  tealdeer
  tree-sitter-cli
  uv
  wl-clipboard
  zoxide
)

sudo pacman -Syu --needed "${pkgs[@]}"

sd -p 'quiet' 'systemd.zram=0 zswap.enabled=1 zswap.compressor=lz4 acpi_backlight=native quiet' /etc/default/limine
sd -p '^MODULES=\((.*)\)' 'MODULES=(${1} lz4)' /etc/mkinitcpio.conf
read -r -p "Update system? [y/N] " confirm
if [[ $confirm =~ ^[yY]$ ]]; then
  sudo sd 'quiet' 'systemd.zram=0 zswap.enabled=1 zswap.compressor=lz4 acpi_backlight=native quiet' /etc/default/limine
  sudo sd '^MODULES=\((.*)\)' 'MODULES=(${1} lz4)' /etc/mkinitcpio.conf
  sudo touch /etc/udev/rules.d/30-zram.rules
  sudo limine-mkinitcpio
else
  echo "Cancelled"
fi

sudo pacman -Rns btrfs-assistant

chsh -s /usr/bin/fish
sudo pkgfile -u
tldr -u

# symlinks
dotdir="$HOME/dotfiles"
confs=(
  Proton
  fish
  git
  nvim
)
if [ -d "$dotdir" ]; then
  for conf in "${confs[@]}"; do
    confpath="$HOME/.config/$conf"
    if [ -e "$confpath" ]; then
      mv "$confpath" "$confpath.bak"
    fi
    ln -s "$dotdir/config/$conf" "$confpath"
  done
else
  echo "No $dotdir directory"
fi
