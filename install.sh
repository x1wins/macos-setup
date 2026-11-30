#!/usr/bin/env bash
#
# install.sh — set up a new Mac to match the source machine.
# Idempotent: safe to re-run. Backs up any existing dotfiles before linking.
#
# Two tracks:
#   ./install.sh            # BASE setup, no AI tools (default)
#   ./install.sh --with-ai  # BASE + AI tools (Codex, Kiro CLI, Ollama, aider)
#   ./install.sh --no-ai    # explicit base-only (same as default)
#
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR="$REPO_DIR/config"
BACKUP_DIR="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"

# ── Parse args: default is base-only (no AI) ─────────────────────────
WITH_AI=0
for arg in "$@"; do
  case "$arg" in
    --with-ai) WITH_AI=1 ;;
    --no-ai)   WITH_AI=0 ;;
    -h|--help)
      sed -n '2,10p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
      exit 0 ;;
    *)
      echo "Unknown option: $arg" >&2
      echo "Use --with-ai, --no-ai, or --help." >&2
      exit 1 ;;
  esac
done

info()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
warn()  { printf '\033[1;33m[!]\033[0m %s\n' "$*"; }

# link_file <source> <dest>
link_file() {
  local src="$1" dest="$2"
  mkdir -p "$(dirname "$dest")"
  if [ -L "$dest" ] && [ "$(readlink "$dest")" = "$src" ]; then
    return
  fi
  if [ -e "$dest" ] || [ -L "$dest" ]; then
    mkdir -p "$BACKUP_DIR"
    warn "Backing up existing $dest -> $BACKUP_DIR"
    mv "$dest" "$BACKUP_DIR/"
  fi
  ln -s "$src" "$dest"
  info "Linked $dest -> $src"
}

# ── 1. Homebrew ──────────────────────────────────────────────────────
if ! command -v brew >/dev/null 2>&1; then
  info "Installing Homebrew..."
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  # Load brew into this shell (Apple Silicon default prefix)
  eval "$(/opt/homebrew/bin/brew shellenv)"
else
  info "Homebrew already installed."
fi

# ── 2. Oh My Zsh ─────────────────────────────────────────────────────
if [ ! -d "$HOME/.oh-my-zsh" ]; then
  info "Installing Oh My Zsh..."
  RUNZSH=no CHSH=no sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
else
  info "Oh My Zsh already installed."
fi

# ── 3. Brew packages ─────────────────────────────────────────────────
if [ "$WITH_AI" -eq 1 ]; then
  info "Track: WITH AI (base + AI tools)"
else
  info "Track: BASE only (no AI tools). Re-run with --with-ai to add them."
fi

info "Installing base packages from Brewfile (this can take a while)..."
brew bundle --file="$REPO_DIR/Brewfile"

tmux_version="$(tmux -V 2>/dev/null || true)"
if [[ ! "$tmux_version" =~ ^tmux[[:space:]](3[.]6[a-z]|3[.]([7-9]|[1-9][0-9]+)[a-z]?|([4-9]|[1-9][0-9]+)[.][0-9]+[a-z]?)$ ]]; then
  printf 'tmux 3.6a or newer is required (found %s). Run brew update and brew upgrade tmux, then retry.\n' "${tmux_version:-no tmux on PATH}" >&2
  exit 1
fi

# An upgraded binary can still connect to a server started before the upgrade.
if tmux_server_info="$(tmux -L default display-message -p '#{version} #{m/r:^(3[.]([89]|[1-9][0-9]+)|([4-9]|[1-9][0-9]+)[.]),#{version}}' 2>/dev/null)" &&
   [[ "$tmux_server_info" == *" 0" ]]; then
  warn "The default tmux server is still on ${tmux_server_info% *}. Existing sessions can stay open."
  warn "Reload ~/.tmux.conf and open new Zsh panes to use the older-server indicator fallback."
fi

if [ "$WITH_AI" -eq 1 ]; then
  info "Installing AI tools from Brewfile.ai..."
  brew bundle --file="$REPO_DIR/Brewfile.ai"
  # aider (AI pair-programming CLI) — Python package, not a cask
  if command -v pip3 >/dev/null 2>&1; then
    info "Installing aider-chat via pip3..."
    pip3 install --user aider-chat || warn "aider-chat install failed; install manually later."
  fi
fi

# ── 4. Symlink dotfiles ──────────────────────────────────────────────
info "Linking dotfiles..."
link_file "$CONFIG_DIR/.zshrc"    "$HOME/.zshrc"
link_file "$CONFIG_DIR/.vimrc"    "$HOME/.vimrc"
link_file "$CONFIG_DIR/.tmux.conf" "$HOME/.tmux.conf"
link_file "$CONFIG_DIR/ghostty/config" "$HOME/.config/ghostty/config"

if [ "$WITH_AI" -eq 1 ]; then
  codex_dir="${CODEX_HOME:-$HOME/.codex}"
  codex_hooks="$codex_dir/hooks.json"
  codex_fragment="$CONFIG_DIR/codex/tmux-hooks.json"
  mkdir -p "$codex_dir"
  if [ -e "$codex_hooks" ] || [ -L "$codex_hooks" ]; then
    merged_hooks="$(mktemp "$codex_dir/hooks.XXXXXX")"
    if ! jq -se '.[1].hooks as $new | .[0] |
      reduce ($new | to_entries[]) as $event (.;
        .hooks[$event.key] |= ((. // []) + ($event.value - (. // []))))' \
      "$codex_hooks" "$codex_fragment" > "$merged_hooks"; then
      rm "$merged_hooks"
      warn "Could not merge Codex hooks. Review $codex_hooks before adding $codex_fragment."
    elif jq -se '.[0] == .[1]' "$codex_hooks" "$merged_hooks" >/dev/null; then
      rm "$merged_hooks"
    else
      mkdir -p "$BACKUP_DIR"
      cp "$codex_hooks" "$BACKUP_DIR/codex-hooks.json"
      mv "$merged_hooks" "$codex_hooks"
      info "Added tmux hooks to $codex_hooks"
    fi
  else
    (umask 077; cp "$codex_fragment" "$codex_hooks")
    info "Installed tmux hooks at $codex_hooks"
  fi
fi

# ── 5. Plugin managers ───────────────────────────────────────────────
# vim-plug
if [ ! -f "$HOME/.vim/autoload/plug.vim" ]; then
  info "Installing vim-plug..."
  curl -fLo "$HOME/.vim/autoload/plug.vim" --create-dirs \
    https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim
fi
info "Installing Vim plugins..."
vim -Nu "$CONFIG_DIR/.vimrc" -n -es -c 'PlugInstall --sync' -c 'qa' ||
  warn "Vim plugin install failed. Open Vim and run :PlugInstall."

# tmux TPM
if [ ! -d "$HOME/.tmux/plugins/tpm" ]; then
  info "Installing tmux TPM..."
  git clone https://github.com/tmux-plugins/tpm "$HOME/.tmux/plugins/tpm"
fi

# Install the plugins declared in .tmux.conf (no manual `prefix + I` needed).
if [ -x "$HOME/.tmux/plugins/tpm/bin/install_plugins" ]; then
  info "Installing tmux plugins (TPM)..."
  "$HOME/.tmux/plugins/tpm/bin/install_plugins" || warn "TPM plugin install failed; run 'prefix + I' in tmux later."
fi

# ── 6. Ruby via rbenv ────────────────────────────────────────────────
if command -v rbenv >/dev/null 2>&1; then
  eval "$(rbenv init - zsh)" || true
  if ! rbenv versions --bare | grep -qx "3.3.11"; then
    info "Installing Ruby 3.3.11 (rbenv)..."
    rbenv install 3.3.11
  fi
  rbenv global 3.3.11
fi

cat <<'EOF'

────────────────────────────────────────────────────────────
Setup complete. Remaining manual steps:
  1. Open a NEW terminal (or: exec zsh) to load the new shell.
  2. Vim plugins were installed automatically. If any are missing,
     open Vim and run  :PlugInstall
  3. tmux plugins were installed automatically. If any are missing,
     press  prefix + I  in tmux to install them.
  4. Install Xcode from the App Store if you need iOS dev.
  5. Authenticate tools as needed:  gh auth login
EOF

if [ "$WITH_AI" -eq 1 ]; then
cat <<'EOF'

  AI track extras:
  6. Pull Ollama models you want, e.g.:  ollama pull qwen3:32b
  7. Sign in to Kiro CLI (open the app or run its login flow).
  8. Use aider with a local model:  aider --model ollama/qwen3:32b
EOF
fi

echo "────────────────────────────────────────────────────────────"
