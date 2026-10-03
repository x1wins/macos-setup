# New MacBook Pro Setup — Fullstack Developer

## Prerequisites

Install Xcode Command Line Tools:

```bash
xcode-select --install
```

Install full Xcode (for iOS development):

1. Open App Store and install Xcode, or use `mas`:

```bash
mas install 497799835
```

2. Then run:

```bash
sudo xcode-select -s /Applications/Xcode.app/Contents/Developer
sudo xcodebuild -license accept
```

Install Homebrew:

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

## Oh My Zsh

```bash
sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
```

## CLI Tools

```bash
brew install git
brew install vim
brew install fzf
brew install ripgrep
brew install tmux
brew install zoxide
brew install bat
brew install eza
brew install fd
brew install lazygit
brew install starship
brew install zsh-autosuggestions
brew install zsh-syntax-highlighting
brew install mactop
brew install gh
brew install heroku
brew install rbenv
brew install ruby-build
brew install docker-compose
brew install mas
brew install --cask temurin@8
brew install --cask android-platform-tools
```

## Vim Plugins

Install a plugin manager (vim-plug):

```bash
curl -fLo ~/.vim/autoload/plug.vim --create-dirs \
  https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim
```

Add to `~/.vimrc`:

```vim
set number
set relativenumber
set rtp+=/opt/homebrew/opt/fzf

call plug#begin('~/.vim/plugged')

Plug 'preservim/nerdtree'
Plug 'junegunn/fzf', { 'do': { -> fzf#install() } }
Plug 'junegunn/fzf.vim'

call plug#end()
```

Then run `:PlugInstall` in Vim.

### Fix: Vim yank (`y`) won't paste (Cmd+V) in another terminal/tmux pane

**Cause:** Vim's `y` copies to Vim's internal register, not the macOS system clipboard. So Cmd+V in another pane has nothing to paste.

**Requirements:**

1. Use a Vim compiled with clipboard support (Homebrew Vim, not `/usr/bin/vim`). Verify:

```bash
which vim                      # should be /opt/homebrew/bin/vim
vim --version | grep clipboard # want +clipboard (not -clipboard)
```

2. Route yanks to the system clipboard by adding to `~/.vimrc`:

```vim
set clipboard=unnamed
```

Then either yank normally (with the setting above `y` goes to the clipboard), or explicitly yank to the `+`/`*` register: select in visual mode and press `"+y`.

**Verify it works:** in Vim press `yy` on a line, quit, then run `pbpaste` — the line should print.

**Reload `.vimrc` correctly:** never run `source ~/.vimrc` at the shell prompt — that's vimscript, and zsh will throw errors like `command not found: Plug` and `parse error near '}'`. Reload from **inside** Vim instead:

```vim
:source ~/.vimrc
```

**tmux users:** if yank still doesn't reach the macOS clipboard inside tmux, ensure `set -g set-clipboard on` is in `~/.tmux.conf` (see the tmux section below).

## Desktop Applications (Casks)

```bash
brew install --cask firefox
brew install --cask ghostty
brew install --cask font-meslo-lg-nerd-font
brew install --cask tailscale
brew install --cask keepingyouawake
brew install --cask caffeine
brew install --cask sourcetree
brew install --cask rubymine
brew install --cask intellij-idea
brew install --cask android-studio
brew install --cask datagrip
brew install --cask slack
brew install --cask docker
brew install --cask postman
brew install --cask ollama
```

## Post-Install Setup

### rbenv

Add to `~/.zshrc`:

```bash
eval "$(rbenv init - zsh)"
```

Then install a Ruby version:

```bash
rbenv install 3.3.11
rbenv global 3.3.11
```

### JDK (Java 1.8)

You need JDK 1.8 (Java 8). Temurin 8 (Eclipse Adoptium) is installed via the cask above.

**Note:** Java 8 casks may require the versions tap on some Homebrew setups. If `brew install --cask temurin@8` fails, run:

```bash
brew tap homebrew/cask-versions
brew install --cask temurin@8
# alternative distribution:
brew install --cask zulu@8
```

Verify (should report `1.8.0_xxx`):

```bash
java -version
javac -version
/usr/libexec/java_home -V    # lists all installed JDKs
```

Set `JAVA_HOME` to Java 8 in `~/.zshrc`:

```bash
export JAVA_HOME="$(/usr/libexec/java_home -v 1.8)"
export PATH="$JAVA_HOME/bin:$PATH"
```

**Heads-up on Android Studio + Java 8:** Java 8 is fine for legacy Java projects, but modern Android Gradle Plugin (AGP) versions require JDK 17+. Android Studio bundles its own JDK (JetBrains Runtime) for in-IDE builds, so it won't use this Java 8 install. Keep Java 8 as your command-line default only if your projects actually need it. To run command-line Gradle for modern Android, point that project at a newer JDK.

**Managing multiple JDKs:** if you also need a newer JDK alongside 1.8, install it and switch with `/usr/libexec/java_home -v <version>`, or use `jenv`:

```bash
brew install jenv
```

Then add to `~/.zshrc`:

```bash
export PATH="$HOME/.jenv/bin:$PATH"
eval "$(jenv init -)"
```

Register JDKs with jenv and pick a default:

```bash
jenv add "$(/usr/libexec/java_home -v 1.8)"
jenv global 1.8
```

### Android Studio

Launch Android Studio from Applications and complete the Setup Wizard — it installs the Android SDK, platform-tools, and an emulator.

**SDK location prompt:** when the wizard asks for the SDK path, use the absolute path (note the leading `/`):

```
/Users/<your-username>/Library/Android/sdk
```

Gotchas seen in practice:
- The path must be **absolute** — `Users/...` (no leading slash) is rejected as invalid.
- The error *"The SDK path does not belong to a directory"* means the **parent directory must already exist**. Create it first if needed: `mkdir -p ~/Library/Android/sdk`.
- An empty SDK folder is normal before the wizard downloads — the SDK files appear only after you click through **Next → Standard → Accept licenses → Finish** and let the download complete (a few GB).

Add the SDK environment variables to `~/.zshrc`:

```bash
export ANDROID_HOME="$HOME/Library/Android/sdk"
export PATH="$ANDROID_HOME/emulator:$ANDROID_HOME/platform-tools:$ANDROID_HOME/cmdline-tools/latest/bin:$PATH"
```

Reload your shell (`source ~/.zshrc`) and verify:

```bash
adb --version          # platform-tools
emulator -list-avds    # available virtual devices
```

**CLI launcher (`studio`):** add a function to `~/.zshrc` to open Studio from the terminal (detached, so your shell stays free):

```bash
studio() {
  open -na "Android Studio" --args "$@"
}
```

Then: `studio` (open Studio), `studio .` (open current dir as a project), or `studio ~/path/to/project`.

**Note on `adb`:** it's also provided by the `android-platform-tools` cask (in the CLI list). Android Studio bundles its own copy under `$ANDROID_HOME/platform-tools`; the PATH order above prefers the SDK's version. If you see a client/server version mismatch, remove one.

#### Android Emulator (GUI — recommended)

The SDK's Setup Wizard installs the `emulator` binary but **not** a system image or a virtual device (AVD). The easiest way to get a running emulator is Android Studio's Device Manager, which downloads the system image and creates the AVD in one flow:

1. Open Android Studio → Welcome screen → **More Actions → Virtual Device Manager** (or in a project: **Tools → Device Manager**).
2. Click **Create Device** (**+**).
3. Pick a hardware profile (e.g. **Pixel 7**) → **Next**.
4. Select a system image (e.g. **API 34 / Android 14**) and click **Download** next to it → wait → **Next**.
   - On Apple Silicon, choose an **arm64-v8a** image — it runs natively and fast. x86 images are painfully slow under emulation.
5. Name the AVD → **Finish**.
6. Click the **▶ Play** button to launch the emulator.

Once an AVD exists, you can launch it from the terminal anytime:

```bash
emulator -list-avds
emulator -avd <avd_name>
```

#### Android Emulator (terminal — optional)

The GUI installs everything you need, so this is only if you prefer the command line. It requires the cmdline-tools (`sdkmanager`/`avdmanager`), which aren't installed by default:

```bash
brew install --cask android-commandlinetools
```

Then (Apple Silicon → arm64 image):

```bash
sdkmanager "system-images;android-34;google_apis;arm64-v8a"
avdmanager create avd -n pixel7 -k "system-images;android-34;google_apis;arm64-v8a" -d pixel_7
emulator -avd pixel7
```

### Ollama — Recommended Models (48GB Mac)

```bash
ollama pull qwen3:32b
ollama pull gemma3:27b
ollama pull qwen3:30b-a3b
```

| Model | RAM Usage | Speed | Coding Quality |
|-------|-----------|-------|---------------|
| `qwen3:32b` | ~20GB | Good | ★★★★★ |
| `gemma3:27b` | ~18GB | Good | ★★★★ |
| `qwen3:30b-a3b` | ~18GB | Fast (3B active) | ★★★★ |

**Note:** Kimi K2 (1T params) requires 200GB+ RAM — won't fit on this machine.

### Firefox + uBlock Origin (Ad-Free YouTube)

1. Open Firefox
2. Install uBlock Origin: https://addons.mozilla.org/en-US/firefox/addon/ublock-origin/
3. Set Firefox as default browser for YouTube (optional — keep Safari for everything else)

**Tip:** uBlock Origin works out of the box. No configuration needed for YouTube ad blocking.

### Docker

Launch Docker Desktop from Applications — it handles the Docker daemon and docker-compose integration.

### Terminal Enhancements (prompt, fonts, zsh plugins, modern CLI)

These turn the default shell into a fancier, more capable terminal. Base tools
(`fzf`, `zoxide`, `bat`, `ripgrep`) are already in the CLI Tools list.

```bash
brew install starship zsh-autosuggestions zsh-syntax-highlighting eza fd lazygit
brew install --cask font-meslo-lg-nerd-font
```

- **starship** — fast cross-shell prompt (git status, language versions, exec time)
- **zsh-autosuggestions** — fish-style greyed-out suggestions from history
- **zsh-syntax-highlighting** — colors commands as you type (green valid / red typo)
- **eza** — modern `ls` with icons, colors, git status
- **fd** — friendlier `find`
- **lazygit** — git TUI (pairs well with tmux)
- **font-meslo-lg-nerd-font** — Nerd Font so prompt/`eza` icons render (else you get boxes)

Add to the **end** of `~/.zshrc` (order matters — syntax-highlighting must be last):

```bash
# ── Terminal enhancements ────────────────────────────────────────────
# eza (modern ls) aliases
alias ls="eza --icons --group-directories-first"
alias ll="eza -la --icons --group-directories-first --git"
alias lt="eza --tree --level=2 --icons"

# zsh-autosuggestions (fish-style history suggestions)
source /opt/homebrew/share/zsh-autosuggestions/zsh-autosuggestions.zsh

# Starship prompt (keep before syntax-highlighting)
eval "$(starship init zsh)"

# zsh-syntax-highlighting — MUST be sourced last
source /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
```

Then set the Nerd Font in your terminal. For **Ghostty**, create
`~/.config/ghostty/config`:

```ini
# Font — Nerd Font so Starship/eza icons render
font-family = "MesloLGS Nerd Font"
font-size = 14

# Appearance
theme = "catppuccin-mocha"
background-opacity = 0.95
background-blur-radius = 20
cursor-style = block

# Padding
window-padding-x = 8
window-padding-y = 8
```

Reload Ghostty config with `Cmd+Shift+,`. List built-in themes with
`ghostty +list-themes`; validate your config with `ghostty +show-config`.

Starship works with zero config; customize via `~/.config/starship.toml` if desired.

### tmux Plugin Manager (TPM)

Install TPM:

```bash
git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm
```

Add to `~/.tmux.conf`:

```bash
# Vim-style copy mode and scrolling
setw -g mode-keys vi
bind -T copy-mode-vi v send -X begin-selection
bind -T copy-mode-vi C-u send -X halfpage-up
bind -T copy-mode-vi C-d send -X halfpage-down

# Clipboard sharing with macOS
set -g set-clipboard on
bind -T copy-mode-vi y send -X copy-pipe-and-cancel "pbcopy"
bind -T copy-mode-vi MouseDragEnd1Pane send -X copy-pipe-and-cancel "pbcopy"

# Pane resizing — prefix + H/J/K/L (repeatable: tap prefix once, then H H H…)
# Ghostty strips the modifier from Ctrl/Alt-arrow, so plain letters are used instead.
bind -r H resize-pane -L 5
bind -r J resize-pane -D 5
bind -r K resize-pane -U 5
bind -r L resize-pane -R 5

# List of plugins
set -g @plugin 'tmux-plugins/tpm'
set -g @plugin 'tmux-plugins/tmux-resurrect'
set -g @plugin 'tmux-plugins/tmux-continuum'
set -g @plugin 'omerxx/tmux-sessionx'

# Auto-save and restore sessions
set -g @continuum-restore 'on'

# tmux-sessionx: bind to prefix + o (default is prefix + O)
set -g @sessionx-bind 'o'

# Initialize TPM (keep at bottom)
run '~/.tmux/plugins/tpm/tpm'
```

Then press `prefix + I` (capital i) inside tmux to install plugins.

- **tmux-resurrect** — manually save/restore sessions with `prefix + Ctrl-s` (save) and `prefix + Ctrl-r` (restore)
- **tmux-continuum** — auto-saves sessions every 15 minutes and restores on tmux start
- **tmux-sessionx** — interactive fuzzy session switcher (see below)

#### tmux-sessionx (fuzzy session switcher)

A fuzzy-finder popup for listing, switching, creating, renaming, and killing tmux
sessions — press `prefix + o` to open it.

**Dependencies:** `fzf` is required (already in the CLI Tools list). `zoxide` and `bat`
are optional but recommended — zoxide adds a mode to jump to/create sessions from your
most-used directories, and bat gives syntax-highlighted previews.

```bash
brew install zoxide bat
```

For zoxide to track directories, add to `~/.zshrc`:

```bash
eval "$(zoxide init zsh)"
```

Install the plugin (after adding the `@plugin` line above): press `prefix + I` inside
tmux, or run it non-interactively:

```bash
~/.tmux/plugins/tpm/bin/install_plugins
```

Then reload the config (`tmux source-file ~/.tmux.conf`) and press `prefix + o`.

**Note:** the plugin's default binding is `prefix + O` (capital); the `@sessionx-bind 'o'`
line above remaps it to lowercase `o`.

#### Pane resizing (and why Ctrl/Alt-arrow doesn't work in Ghostty)

tmux's built-in resize shortcuts are `prefix + Ctrl-arrow` (by 1) and
`prefix + Alt-arrow` (by 5). On macOS with **Ghostty**, these often do nothing:
Ghostty strips the modifier and sends a *bare* arrow key, so tmux only sees plain
`Left`/`Right` (bound to pane selection), never `C-Left`/`M-Left`.

Diagnose what your terminal actually sends — run `sed -n l`, press `Ctrl-Left`, Enter,
then `Ctrl-C`:
- `^[[1;5D` → modifier is sent correctly (resize will work in a multi-pane window)
- `^[[D` → bare arrow, modifier stripped — this is the Ghostty default

Fix: bind resize to plain letters, which always pass through cleanly (already in the
`~/.tmux.conf` above):

```bash
bind -r H resize-pane -L 5
bind -r J resize-pane -D 5
bind -r K resize-pane -U 5
bind -r L resize-pane -R 5
```

Usage: `prefix`, then tap uppercase `H`/`J`/`K`/`L`. The `-r` flag makes them repeatable
(keep tapping without re-pressing prefix). **Note:** you can only resize in a window with
2+ panes — a single-pane window has nothing to resize against.

Alternative (fix at the Ghostty level so the *built-in* Ctrl-arrow shortcuts work) — add
to `~/.config/ghostty/config`:

```ini
keybind = ctrl+left=csi:1;5D
keybind = ctrl+right=csi:1;5C
keybind = ctrl+up=csi:1;5A
keybind = ctrl+down=csi:1;5B
```

### GitHub CLI

Authenticate:

```bash
gh auth login
```

### fzf key bindings

```bash
$(brew --prefix)/opt/fzf/install
```

### Aider (AI Coding CLI)

```bash
pip3 install aider-chat
```

Add Python bin to PATH in `~/.zshrc`:

```bash
export PATH="$HOME/Library/Python/3.9/bin:$PATH"
```

Use with local Ollama model:

```bash
aider --model ollama/qwen3:32b
```

#### Fix: Aider crashes with "Unable to parse ollama chunk" (thinking mode)

Ollama models with thinking mode (e.g., Qwen 3.6) send a `"thinking"` field in streaming responses that litellm doesn't recognize. Patch the parser:

Edit `~/Library/Python/3.9/lib/python/site-packages/litellm/llms/ollama/completion/transformation.py`

Find (~line 431):

```python
            elif chunk["response"]:
                text = chunk["response"]
                return GenericStreamingChunk(
                    text=text,
                    is_finished=is_finished,
                    finish_reason="stop",
                    usage=None,
                )
            else:
```

Replace with:

```python
            elif chunk["response"]:
                text = chunk["response"]
                return GenericStreamingChunk(
                    text=text,
                    is_finished=is_finished,
                    finish_reason="stop",
                    usage=None,
                )
            elif chunk.get("thinking"):
                text = chunk["thinking"]
                return GenericStreamingChunk(
                    text=text,
                    is_finished=is_finished,
                    finish_reason="stop",
                    usage=None,
                )
            else:
```

**Note:** This patch is overwritten on `pip3 install --upgrade aider-chat`. Re-apply after upgrades until litellm adds native support.

### Prevent Sleep (Caffeine / KeepingYouAwake / caffeinate)

**Caffeine** — Menu bar app, click the coffee cup icon to toggle sleep prevention. `brew install --cask caffeine`

**KeepingYouAwake** — Similar menu bar app (alternative). Already installed via `brew install --cask keepingyouawake`.

**Built-in `caffeinate` command:**

```bash
# Prevent sleep until Ctrl+C
caffeinate

# Prevent sleep for 1 hour
caffeinate -t 3600

# Prevent sleep while a command runs
caffeinate -i aws s3 sync ./dist/ s3://<your-bucket>/ --profile <your-profile>
```

### RubyMine CLI (`mine .`)

Add to `~/.zshrc`:

```bash
export PATH="/Applications/RubyMine.app/Contents/MacOS:$PATH"
alias mine="rubymine"
```

Then open projects from the terminal with:

```bash
mine .
```

### SSH Config (`~/.ssh/config`)

```
Host <your-host-alias>
    HostName <xxx.xxx.xxx.xxx>
    User <your-username>
```

```bash
chmod 600 ~/.ssh/config
```

Then connect with: `ssh <your-host-alias>`

## Config Files (Current Local Setup)

These are the actual working configs from this machine — copy them verbatim.

### `~/.tmux.conf`

```bash
# Vim-style copy mode and scrolling
setw -g mode-keys vi
bind -T copy-mode-vi v send -X begin-selection
bind -T copy-mode-vi C-u send -X halfpage-up
bind -T copy-mode-vi C-d send -X halfpage-down

# Clipboard sharing with macOS
set -g set-clipboard on
bind -T copy-mode-vi y send -X copy-pipe-and-cancel "pbcopy"
bind -T copy-mode-vi MouseDragEnd1Pane send -X copy-pipe-and-cancel "pbcopy"

# Pane resizing — prefix + H/J/K/L (repeatable: tap prefix once, then H H H…)
# Ghostty strips the modifier from Ctrl/Alt-arrow, so plain letters are used instead.
bind -r H resize-pane -L 5
bind -r J resize-pane -D 5
bind -r K resize-pane -U 5
bind -r L resize-pane -R 5

# Base status bar = default (neutral), so session list and window list can differ
set -g status-style "default"

# --- SESSION LIST (left): GREEN background; current session = orange ---
set -g status-left "#{S:#{?#{==:#{session_name},#{client_session}},#[bg=colour208#,fg=black#,bold] #{session_name} #[default],#[bg=green#,fg=black] #{session_name} #[default]} }"
set -g status-left-length 200

# --- WINDOW LIST (right of sessions): BLUE background; current window brighter ---
set -g window-status-style "bg=blue,fg=black"
set -g window-status-current-style "bg=colour33,fg=black,bold"
set -g window-status-format " #I:#W "
set -g window-status-current-format " #I:#W "
set -g window-status-separator ""

# List of plugins
set -g @plugin 'tmux-plugins/tpm'
set -g @plugin 'tmux-plugins/tmux-resurrect'
set -g @plugin 'tmux-plugins/tmux-continuum'
set -g @plugin 'omerxx/tmux-sessionx'

# Auto-save and restore sessions
set -g @continuum-restore 'on'

# tmux-sessionx: bind to prefix + o (default is prefix + O)
set -g @sessionx-bind 'o'

# Initialize TPM (keep at bottom)
run '~/.tmux/plugins/tpm/tpm'
```

### `~/.vimrc`

```vim
set number
set relativenumber
set rtp+=/opt/homebrew/opt/fzf

call plug#begin('~/.vim/plugged')

Plug 'preservim/nerdtree'
Plug 'junegunn/fzf', { 'do': { -> fzf#install() } }
Plug 'junegunn/fzf.vim'

call plug#end()

set clipboard=unnamed
```

## One-Liner (All Installs)

```bash
brew install git vim fzf ripgrep tmux zoxide bat eza fd lazygit starship zsh-autosuggestions zsh-syntax-highlighting mactop gh heroku rbenv ruby-build docker-compose mas && \
brew install --cask android-platform-tools temurin@8 firefox ghostty font-meslo-lg-nerd-font tailscale-app keepingyouawake caffeine sourcetree rubymine intellij-idea android-studio datagrip slack docker-desktop postman ollama-app
```
