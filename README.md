# macOS Fullstack Dev Setup

Reproducible setup for a fullstack developer MacBook (Apple Silicon). Clone this
repo on a new Mac and run one script to install the same tools and apply the same
shell / editor / terminal configuration.

## Quick Start

Two tracks — pick one:

```bash
git clone https://github.com/x1wins/macos-setup.git ~/macos-setup
cd ~/macos-setup
chmod +x install.sh

./install.sh            # BASE: dev toolchain, NO AI tools (default)
# or
./install.sh --with-ai  # BASE + AI tools (Codex, Kiro CLI, Ollama, aider)
```

Both tracks install the same base toolchain and dotfiles. The `--with-ai` track
additionally installs the AI tooling layer (`Brewfile.ai`). Run `./install.sh --help`
for usage.

Then open a new terminal. The installer links the settings and installs Vim
and tmux plugins. On the AI track, sign in to Codex and Kiro CLI and pull the
Ollama models you want.

### Letting an AI agent do the whole install

If Codex is already installed on the new Mac, clone the repo as shown above
and run this to open Codex with the setup prompt:

```sh
cd ~/macos-setup
codex 'Read AGENT.md, run ./install.sh --with-ai, and verify the setup. Tell me which sign-in steps I need to finish.'
```

If Codex isn’t installed yet, run `./install.sh --with-ai` directly to install
it. You can also give the same prompt to Kiro CLI or another terminal agent
that can read [AGENT.md](AGENT.md).

When you trust this project, Codex loads the repo's
[`.codex/config.toml`](.codex/config.toml). It uses the `workspace-write`
sandbox with shell-command approvals set to `never`. If installation needs
to write outside Codex's sandbox, run `./install.sh --with-ai` from a regular
terminal.

## What the installer does

1. Installs **Homebrew** (if missing)
2. Installs **Oh My Zsh** (if missing)
3. Installs all CLI tools and apps from the **[Brewfile](Brewfile)** (`brew bundle`)
4. Symlinks the dotfiles from `config/` into your home directory
   (existing files are backed up to `~/.dotfiles-backup/<timestamp>/`)
5. Installs **Vim** and **tmux** plugins with vim-plug and TPM
6. Installs **Ruby 3.3.11** via rbenv and sets it global
7. Loads **fzf** key bindings from the shared Zsh config

## Repo layout

```
macos-setup/
├── README.md            # this file
├── Brewfile             # BASE formulae + casks (no AI) — brew bundle
├── Brewfile.ai          # AI tools layer (Kiro CLI, Ollama) — --with-ai only
├── install.sh           # one-shot setup script (--with-ai / --no-ai), idempotent
├── docs/
│   └── macbook-setup.md # detailed step-by-step guide & troubleshooting
└── config/              # dotfiles (symlinked into $HOME by install.sh)
    ├── .zshrc
    ├── .vimrc
    ├── .tmux.conf
    └── ghostty/config
```

## Config files

| File | Linked to | Purpose |
|------|-----------|---------|
| `config/.zshrc` | `~/.zshrc` | Shell: Oh My Zsh, Starship prompt, aliases, PATHs (rbenv, Java 8, Android SDK, Go, Python 3.12) |
| `config/.vimrc` | `~/.vimrc` | Vim: line numbers, system clipboard, vim-plug + NERDTree/fzf |
| `config/.tmux.conf` | `~/.tmux.conf` | tmux: vi copy mode, macOS clipboard, pane resize, colored status bar, TPM plugins |
| `config/ghostty/config` | `~/.config/ghostty/config` | Ghostty terminal: Nerd Font, Catppuccin Mocha theme, padding/opacity |

In Ghostty, `⌘⇧[` and `⌘⇧]` switch to the previous and next tmux window
using tmux's default `Ctrl+b` prefix. Ghostty's own tabs are still accessible
with `Ctrl+Shift+Tab` and `Ctrl+Tab`.

### Select and copy text in tmux

Double-click a word or drag over text to copy it to the macOS clipboard. An
app with its own mouse mode can handle the click itself. For keyboard
selection, press `Ctrl+b` then `[` to enter copy mode. Move to a word, press
`Ctrl+w` to select it, then press `y` to copy. For a range, press `v`, move
with the arrows or Vim keys, then press `y`.

## tmux job indicators

The installer requires tmux 3.6a or newer. tmux 3.8 and newer use native
command events.

Each pane border shows `●` while a foreground command runs,
`✓` after it succeeds, or `✗` after it fails. A window tab shows `●`
while any pane in that window is busy, then shows the most recent shell
command result. Start new Zsh panes after installing the dotfiles to load the
shell hooks. Try `sleep 5` and `false` to see the indicators.

The Zsh config uses tmux's built-in command tracking when available and pane
options on older servers such as tmux 3.6a. Reload an existing server with
`tmux source-file ~/.tmux.conf` from inside tmux, then start new Zsh panes to
load the shell hooks. Homebrew can update the tmux binary while existing
sessions stay on the older server. Compare `tmux -V` with
`tmux display-message -p '#{version}'`. If the binary is older than 3.8, run
`brew update` and `brew upgrade tmux`. If only the server is older, open a
regular terminal outside tmux and run:

```sh
tmux -L macos-setup new-session -A -s work
```

This starts a separate server and keeps the old sessions available.

The `--with-ai` track installs Codex CLI and merges the
[`config/codex/tmux-hooks.json`](config/codex/tmux-hooks.json) handlers into
`~/.codex/hooks.json` (or `$CODEX_HOME/hooks.json` if set). Existing handlers
are kept. Sign in to Codex, launch it inside tmux, and review the new handlers
in `/hooks` if prompted.

Launching `codex` from a configured Zsh pane also enables a fallback that
follows the spinner in Codex's terminal title when the hooks do not report a
turn state. Both methods show turn activity, while `✓` and `✗` report shell
command exit status.

## Prompt & shell

- **zsh** is the shell, managed by **Oh My Zsh** (git plugin).
- **Starship** renders the prompt (overrides the Oh My Zsh theme). Runs with the
  default config — no `starship.toml` needed.
- **zsh-autosuggestions** + **zsh-syntax-highlighting** for interactive help.
- **eza** aliases replace `ls`; **zoxide** powers smart `cd` and tmux-sessionx.

## Languages / runtimes

- **Ruby** 3.3.11 via rbenv (also 3.0.4 available if you add it)
- **Java 8** (Temurin) with `JAVA_HOME` set; see docs for managing multiple JDKs
- **Go** (latest Homebrew), with `$(go env GOPATH)/bin` on PATH
- **Python** 3.12 (Homebrew), `py` alias
- **Node/Android/iOS** tooling via Android Studio, Xcode (manual), platform-tools

## Manual steps not scripted

- **Xcode**: install from the App Store (`mas install 497799835`) for iOS dev.
- **uBlock Origin** in Firefox (manual add-on install).
- Tool auth: `gh auth login`, cloud profiles, etc.
- **AI track only** (`--with-ai`): pull Ollama models (`ollama pull qwen3:32b`),
  sign in to Kiro CLI.

See **[docs/macbook-setup.md](docs/macbook-setup.md)** for the full guide,
including troubleshooting (Vim clipboard, Ghostty + tmux pane resize, aider patch,
Android emulator, and more).

## Notes

- Targets **Apple Silicon** (Homebrew prefix `/opt/homebrew`). On Intel Macs the
  prefix is `/usr/local` — adjust paths accordingly.
- The installer backs up any existing dotfiles before symlinking, so it's safe
  to run on a machine that already has configs.
- No secrets are stored in this repo. Keep SSH keys, `.env`, and cloud
  credentials out of version control (see `.gitignore`).
