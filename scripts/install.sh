#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
apply=0; replace=0; profiles=(core)
while [[ $# -gt 0 ]]; do
  case "$1" in
    --apply) apply=1;;
    --replace) replace=1;;
    --profile) shift; [[ $# -gt 0 ]] || exit 2
      case "$1" in backend|frontend|ai|ruby|personal|full) profiles+=("$1");; *) echo "Unknown profile: $1" >&2; exit 2;; esac;;
    --help) echo 'Usage: bash scripts/install.sh [--apply] [--replace] [--profile backend|frontend|ai|ruby|personal|full] (repeatable)'; exit 0;;
    *) echo "Unknown option: $1" >&2; exit 2;;
  esac
  shift
done
[[ "$(uname -s)" == Darwin ]] || { echo 'macOS only' >&2; exit 1; }
run() { printf '+'; printf ' %q' "$@"; printf '\n'; if [[ "$apply" == 1 ]]; then "$@"; fi; }
if ! command -v brew >/dev/null 2>&1; then
  for candidate in /opt/homebrew/bin/brew /usr/local/bin/brew; do
    if [[ -x "$candidate" ]]; then eval "$("$candidate" shellenv)"; break; fi
  done
fi
if ! command -v brew >/dev/null 2>&1; then
  echo 'Install Xcode Command Line Tools and Homebrew (https://brew.sh/) first.'
  if [[ "$apply" == 1 ]]; then exit 1; fi
fi
for profile in "${profiles[@]}"; do
  bundle="$ROOT/profiles/$profile.Brewfile"
  [[ "$profile" != full ]] || bundle="$ROOT/Brewfile"
  run brew bundle install --no-upgrade --file="$bundle"
done
clone_once() {
  if [[ -e "$2" || -L "$2" ]]; then echo "Keep existing checkout: $2"; else
    run mkdir -p "$(dirname "$2")"
    run git clone --depth 1 "$1" "$2"
  fi
}
clone_once https://github.com/ohmyzsh/ohmyzsh.git "$HOME/.oh-my-zsh"
clone_once https://github.com/romkatv/powerlevel10k.git "$HOME/.oh-my-zsh/custom/themes/powerlevel10k"
clone_once https://github.com/zsh-users/zsh-autosuggestions.git "$HOME/.oh-my-zsh/custom/plugins/zsh-autosuggestions"
clone_once https://github.com/zsh-users/zsh-syntax-highlighting.git "$HOME/.oh-my-zsh/custom/plugins/zsh-syntax-highlighting"
backup=''
ensure_backup() {
  if [[ -z "$backup" ]]; then
    if [[ "$apply" == 1 ]]; then
      umask 077; mkdir -p "$HOME/.local/state/dotfiles"
      backup="$(mktemp -d "$HOME/.local/state/dotfiles/restore.XXXXXXXX")"
    else backup="$HOME/.local/state/dotfiles/restore.PREVIEW"; fi
    echo "Backup location: $backup"
  fi
}
install_file() {
  local src="$1" dest="$2" rel="$3"
  if [[ -L "$dest" ]]; then echo "Skip existing symlink: $dest"; return; fi
  if [[ -e "$dest" ]]; then
    if [[ ! -f "$dest" ]]; then echo "Skip non-regular file: $dest"; return; fi
    if cmp -s "$src" "$dest"; then echo "Already current: $dest"; return; fi
    if [[ "$replace" != 1 ]]; then echo "Keep existing file: $dest"; return; fi
    ensure_backup
    run mkdir -p "$(dirname "$backup/$rel")"
    run cp -p "$dest" "$backup/$rel"
  fi
  run mkdir -p "$(dirname "$dest")"
  run install -m 600 "$src" "$dest"
}
for file in .zshrc .zprofile .profile .p10k.zsh; do
  [[ ! -f "$ROOT/$file" ]] || install_file "$ROOT/$file" "$HOME/$file" "$file"
done
install_file "$ROOT/iterm2/dynamic-profile.json" "$HOME/Library/Application Support/iTerm2/DynamicProfiles/dotfiles-development.json" 'iterm2/dotfiles-development.json'
if [[ "$apply" == 0 ]]; then echo 'Preview only. Use --apply to install.'; else echo 'Done. Open a new terminal and run bash scripts/doctor.sh.'; fi
