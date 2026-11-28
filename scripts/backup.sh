#!/usr/bin/env bash
set -euo pipefail
[[ "$(uname -s)" == Darwin ]] || { echo 'macOS only' >&2; exit 1; }
umask 077
mkdir -p "$HOME/.local/state/dotfiles"
dest="$(mktemp -d "$HOME/.local/state/dotfiles/snapshot.XXXXXXXX")"
copy_file() {
  if [[ -f "$1" ]]; then mkdir -p "$(dirname "$dest/$2")"; cp -L "$1" "$dest/$2"; chmod 600 "$dest/$2"; fi
}
for file in .zshrc .zprofile .profile .p10k.zsh .gitconfig; do copy_file "$HOME/$file" "$file"; done
copy_file "$HOME/Library/Application Support/Code/User/settings.json" vscode/settings.json
copy_file "$HOME/Library/Application Support/Code/User/keybindings.json" vscode/keybindings.json
if command -v brew >/dev/null 2>&1; then brew bundle dump --file="$dest/Brewfile" --force; fi
if command -v code >/dev/null 2>&1; then code --list-extensions > "$dest/vscode-extensions.txt"; fi
echo "Private snapshot: $dest"
echo 'Review and redact before copying individual files to Git. Export iTerm2 profiles separately from Settings > Profiles.' 
