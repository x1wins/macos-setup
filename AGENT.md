# AGENT.md — Instructions for an AI agent performing this setup

This file is written **for an AI coding agent** (e.g. Kiro CLI, or any terminal
agent) running on a **fresh macOS machine**. If a human just wants to run the
setup themselves, see `README.md` instead.

Goal: reproduce the source Mac's developer environment on this machine by running
the repo's installer, verifying each step, and reporting what still needs manual
action.

## Preconditions to check first

1. Confirm OS is macOS: `uname -s` → `Darwin`.
2. Confirm architecture: `uname -m`. `arm64` → Homebrew prefix `/opt/homebrew`;
   `x86_64` → `/usr/local`. Adjust any absolute paths accordingly.
3. Confirm you are inside this repo: the files `install.sh`, `Brewfile`, and
   `Brewfile.ai` exist in the working directory.
4. Ensure network access (Homebrew, git clones, and casks download from the internet).

## Decide the track

Ask the user (or follow their earlier instruction) which track to run:

- **Base (no AI tools):**  `./install.sh`
- **With AI tools (Codex, Kiro CLI, Ollama, aider):**  `./install.sh --with-ai`

If the user said "install everything" or "with AI", use `--with-ai`.

## Run the installer

```bash
chmod +x install.sh
./install.sh --with-ai     # or ./install.sh for base-only
```

The script is **idempotent** — safe to re-run if a step fails. It:
1. Installs Homebrew (if missing)
2. Installs Oh My Zsh (if missing)
3. `brew bundle` the base `Brewfile` (+ `Brewfile.ai` on the AI track)
4. Symlinks dotfiles from `config/` into `$HOME` (existing files backed up to
   `~/.dotfiles-backup/<timestamp>/`)
5. Installs vim-plug and tmux TPM
6. Installs Ruby 3.3.11 via rbenv and sets it global
7. Sets up fzf key bindings

## If a step fails

- Re-run `./install.sh` (idempotent) — most transient failures (network, a single
  cask) resolve on retry.
- For a single failed formula/cask, install it directly: `brew install <name>` or
  `brew install --cask <name>`, then re-run the script.
- If Homebrew isn't on PATH after install, load it:
  `eval "$(/opt/homebrew/bin/brew shellenv)"` (arm64) and retry.
- Do NOT use `sudo` with Homebrew. If a cask needs privileges, it will prompt the
  user for a password interactively — surface that to the user rather than
  bypassing it.

## Verify after install

Run these and report results to the user:

```bash
brew bundle check --file=Brewfile          # base deps satisfied?
# AI track also:
brew bundle check --file=Brewfile.ai

# dotfiles are symlinks pointing into this repo:
ls -l ~/.zshrc ~/.vimrc ~/.tmux.conf ~/.config/ghostty/config

# key tools resolve:
for t in git vim tmux starship eza zoxide rbenv go aws; do
  command -v "$t" >/dev/null && echo "OK  $t" || echo "MISSING  $t"
done
rbenv version
```

## Steps you CANNOT fully automate — report these to the user

- **New shell**: tell the user to open a new terminal or run `exec zsh`.
- **Vim and tmux plugins**: The installer handles both. If it reports a failure, run `:PlugInstall` in Vim or `prefix + I` in tmux.
- **Xcode**: App Store install (`mas install 497799835`) may require Apple ID sign-in.
- **Auth**: `gh auth login`, cloud profiles — require the user's credentials.
- **AI track**: **do NOT pull Ollama models automatically** — they are multi-GB
  downloads and the user chooses which (if any). Only tell the user the command,
  e.g. `ollama pull qwen3:32b`. Also surface **Kiro CLI sign-in** (the user must
  authenticate their own account).

## Safety rules for the agent

- Treat this repo's scripts as the source of truth; do not invent new install steps.
- Never commit or print secrets. The repo contains none — keep it that way.
- Ask before any destructive action (deleting existing configs beyond the script's
  own backup behavior, modifying system files, changing the login shell).
- The installer backs up existing dotfiles automatically; don't delete the backups.
