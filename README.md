# Dotfiles — Reproducible MacBook Development Environment

A version-controlled macOS development setup for restoring a familiar terminal, shell, tooling and application selection on a new MacBook. Designed for Apple Silicon, with Intel Homebrew path detection.

## Quick start

Install Xcode Command Line Tools (`xcode-select --install`) and Homebrew from [brew.sh](https://brew.sh/). Then:

```bash
git clone https://github.com/choafros/dotfiles.git ~/Projects/dotfiles
cd ~/Projects/dotfiles
bash scripts/install.sh
bash scripts/install.sh --apply
bash scripts/doctor.sh
```

Preview is the default. Existing regular files are preserved unless `--replace` is explicitly supplied. Existing symlinks are skipped. To replace files after backing them up:

```bash
bash scripts/install.sh --apply --replace
```

Backups live under `~/.local/state/dotfiles/restore.*`; copy reviewed files back to their original locations to restore. No apps are removed or services started automatically by the scripts.

## Installation profiles

Core always runs. Add optional profiles as needed:

| Profile | Contents |
| --- | --- |
| core | Git, GitHub CLI, ripgrep, iTerm2, Meslo font, VS Code and extensions |
| backend | Java 21, Python 3.11/3.14, PostgreSQL 14, Docker, Supabase |
| frontend | NVM; choose a supported Node version separately |
| ai | Gemini CLI, LM Studio, Cline extension |
| ruby | chruby, ruby-install, OpenSSL |
| personal | Media, messaging and browser apps from the original inventory |
| full | Original Brewfile snapshot, including older packages and npm tools; review first |

```bash
bash scripts/install.sh --profile backend --profile frontend --profile ai
bash scripts/install.sh --apply --profile backend --profile frontend --profile ai
```

The original Brewfile is retained, including older versions. Upstream availability may change. Package versions and plugin revisions are not pinned.

## Runtime setup

After installing the frontend profile, open a new Zsh session:

```bash
mkdir -p ~/.nvm
nvm install --lts
nvm use --lts
npm install -g @openai/codex eas-cli
```

The existing Node 20 path is a fallback only if installed; prefer a supported LTS for new projects. The Ruby profile installs managers; install Ruby separately using ruby-install and install colorls as a gem if desired. The Ruby 3.3.6 preference is guarded. Docker Desktop, LM Studio models, Android SDK, credentials, licences and application data require separate setup.

## Terminal and editor

The installer adds a separate iTerm2 dynamic profile called **Dotfiles – Development**, retaining the existing MesloLGS NF 20-point font and colours. Select it in iTerm2 and set it as default if desired. See [dynamic profiles](https://iterm2.com/documentation-dynamic-profiles.html).

Oh My Zsh, Powerlevel10k, autosuggestions and syntax highlighting are installed if missing. The exact `.p10k.zsh` configuration has not yet been captured. Run `p10k configure` or restore your reviewed backup. The existing custom `PROMPT` assignment is preserved; comment it out if you want Powerlevel10k to control the prompt.

## Back up and maintain

```bash
bash scripts/backup.sh
```

This creates a private local snapshot of shell files, Git configuration, VS Code settings and package inventory outside the repository. Review and redact before copying individual files into Git. Export iTerm2 profiles separately through Settings > Profiles > Other Actions > Save Profile as JSON.

**Public repository:** Never commit secrets, tokens, SSH keys, shell history, private hostnames or unreviewed settings. Use `~/.zshrc.local` for machine-specific overrides. Revoke any previously exposed credential; deleting a file does not erase Git history.

## Structure

```text
.zshrc / .zprofile / .profile
Brewfile                    # original software inventory
profiles/                   # curated installation profiles
iterm2/                     # exported and dynamic profiles
scripts/install.sh          # preview-first bootstrap
scripts/backup.sh           # private snapshot
scripts/doctor.sh           # read-only checks
```

## Verify

```bash
for script in scripts/*.sh; do bash -n "$script"; done
zsh -n .zshrc
zsh -n .zprofile
bash scripts/doctor.sh
```

This is reproducible configuration, not a bit-for-bit system image. Review before installing.
