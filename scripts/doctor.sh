#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
echo "System: $(uname -s) $(uname -m)"
for cmd in git gh brew zsh java node npm python3 docker code; do
  if command -v "$cmd" >/dev/null 2>&1; then printf 'OK       %s\n' "$cmd"; else printf 'MISSING  %s (may be optional)\n' "$cmd"; fi
done
for file in .zshrc .zprofile; do
  if [[ -f "$HOME/$file" ]]; then zsh -n "$HOME/$file" && echo "Syntax OK: $file" || echo "Syntax error: $file"; fi
done
for script in "$ROOT"/scripts/*.sh; do bash -n "$script"; done
if [[ -r "$HOME/.p10k.zsh" ]]; then echo 'OK       Powerlevel10k settings'; else echo 'OPTIONAL Missing .p10k.zsh: run p10k configure or restore reviewed backup.'; fi
echo 'No changes made.' 
