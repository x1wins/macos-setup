# macOS Fullstack Dev Setup

Reproducible setup for a fullstack developer MacBook (Apple Silicon). Clone this
repo on a new Mac and run one script to install the same tools and apply the same
shell / editor / terminal configuration.

## Quick Start

Two tracks — pick one:

```bash
git clone <this-repo-url> ~/macos-setup
cd ~/macos-setup
chmod +x install.sh

./install.sh            # BASE: dev toolchain, NO AI tools (default)
# or
./install.sh --with-ai  # BASE + AI tools (Kiro CLI, Ollama, aider)
```

Both tracks install the same base toolchain and dotfiles. The `--with-ai` track
additionally installs the AI tooling layer (`Brewfile.ai`). Run `./install.sh --help`
for usage.

Then open a new terminal and finish the manual steps the script prints at the end
(`:PlugInstall` in Vim, `prefix + I` in tmux, and — on the AI track — pull Ollama
models and sign in to Kiro CLI).

### Letting an AI agent do the whole install

If you'd rather have an AI agent (Kiro CLI or any terminal agent) run the setup for
you on the new Mac, point it at **[AGENT.md](AGENT.md)** — a guide written for the
agent. Clone the repo, then tell the agent something like:

> Read AGENT.md and perform the setup with the AI track (`--with-ai`).

The agent will check preconditions, run `install.sh`, verify each step, and report
the interactive/auth steps it can't do for you (Vim `:PlugInstall`, tmux `prefix+I`,
Xcode, `gh auth login`, Ollama pulls, Kiro sign-in).

## What the installer does

1. Installs **Homebrew** (if missing)
2. Installs **Oh My Zsh** (if missing)
3. Installs all CLI tools and apps from the **[Brewfile](Brewfile)** (`brew bundle`)
4. Symlinks the dotfiles from `config/` into your home directory
   (existing files are backed up to `~/.dotfiles-backup/<timestamp>/`)
5. Installs **vim-plug** and **tmux TPM** plugin managers
6. Installs **Ruby 3.3.11** via rbenv and sets it global
7. Sets up **fzf** key bindings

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

## tmux job indicators

On tmux 3.8, each pane border shows `●` while a foreground command runs,
`✓` after it succeeds, or `✗` after it fails. A window tab shows `●`
while any pane in that window is busy, then shows the most recent shell
command result. Start new Zsh panes after installing the dotfiles to load the
shell hooks. Try `sleep 5` and `false` to see the indicators.

For Codex CLI, add the handlers from
[`config/codex/tmux-hooks.json`](config/codex/tmux-hooks.json) to the matching
event arrays in `~/.codex/hooks.json`, keeping any existing handlers. If you
have no hooks file, copy the fragment there as `hooks.json`. Relaunch Codex
inside tmux and review the new handlers in `/hooks` if prompted.

If the hooks cannot reach the tmux server, enable title-spinner tracking in
the pane where you'll run Codex:

```sh
tmux set-option -p -t "$TMUX_PANE" @codex-title-tracking 1
codex
```

This fallback follows the spinner in Codex's terminal title. Both methods
show turn activity, while `✓` and `✗` report shell command exit status.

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
