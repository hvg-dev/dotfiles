#!/usr/bin/env bash

DOTFILES_DIR=$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )

mkdir -p "$HOME/.antigen"

curl -LsS git.io/antigen > "$HOME/.antigen/antigen.zsh"

curl -sS https://starship.rs/install.sh | sh -s -- -y

ln -sn "$DOTFILES_DIR/antigenrc" "$HOME/.antigenrc"

if [ -f "$HOME/.tmux.conf" ] ; then
    rm "$HOME/.tmux.conf"
fi
ln -sn "$DOTFILES_DIR/tmux.conf" "$HOME/.tmux.conf"

mkdir -p "$HOME/.config"

ln -sn "$DOTFILES_DIR/starship.toml" "$HOME/.config/"

tee -a "$HOME/.zshrc" <<'EOF'

# Load Antigen
source "$HOME/.antigen/antigen.zsh"

# Load Antigen configurations
antigen init ~/.antigenrc

eval "$(starship init zsh)"
EOF

# Sandboxed GnuPG (e.g. the VS Code Flatpak) falls back to ~/.gnupg as its
# socket dir and would autostart its own cardless gpg-agent. This Assuan
# redirect sends it to the host (systemd) agent instead.
mkdir -p "$HOME/.gnupg" && chmod 700 "$HOME/.gnupg"
printf '%%Assuan%%\nsocket=/run/user/%s/gnupg/S.gpg-agent\n' "$(id -u)" > "$HOME/.gnupg/S.gpg-agent"
chmod 600 "$HOME/.gnupg/S.gpg-agent"

# VS Code (Flatpak) extensions, if VS Code is installed
if flatpak info com.visualstudio.code >/dev/null 2>&1; then
    while read -r ext; do
        [ -n "$ext" ] && flatpak run --command=code com.visualstudio.code --install-extension "$ext"
    done < "$DOTFILES_DIR/vscode/extensions.txt"
fi
