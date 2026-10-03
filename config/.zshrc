# If you come from bash you might have to change your $PATH.
export PATH="$HOME/bin:$HOME/.local/bin:/usr/local/bin:/opt/homebrew/bin:/opt/homebrew/opt/python@3.12/bin:$HOME/Library/Python/3.9/bin:$PATH"

# Path to your Oh My Zsh installation.
export ZSH="$HOME/.oh-my-zsh"

# Oh My Zsh theme (overridden by Starship below — kept for fallback).
ZSH_THEME="robbyrussell"

# Which plugins would you like to load?
# Standard plugins can be found in $ZSH/plugins/
plugins=(git)

source $ZSH/oh-my-zsh.sh

# ── User configuration ───────────────────────────────────────────────

# Python user bin
export PATH="$HOME/Library/Python/3.9/bin:$PATH"

# Ollama API base for aider
export OLLAMA_API_BASE="http://localhost:11434"

# Use python3.12 (e.g. for ComfyUI); alias py -> python3.12
alias py="python3.12"

# Go bin
export PATH=$PATH:$(go env GOPATH)/bin

# RubyMine CLI — `mine .`
export PATH="/Applications/RubyMine.app/Contents/MacOS:$PATH"
alias mine="rubymine"

# MySQL client (Homebrew)
export PATH="/opt/homebrew/opt/mysql-client/bin:$PATH"

# rbenv (Ruby version manager)
eval "$(rbenv init - zsh)"

# Java 8 (Temurin) — set JAVA_HOME to JDK 1.8
export JAVA_HOME="$(/usr/libexec/java_home -v 1.8 2>/dev/null)"
export PATH="$JAVA_HOME/bin:$PATH"

# Android SDK (installed by Android Studio setup wizard)
export ANDROID_HOME="$HOME/Library/Android/sdk"
export PATH="$ANDROID_HOME/emulator:$ANDROID_HOME/platform-tools:$ANDROID_HOME/cmdline-tools/latest/bin:$PATH"

# Android Studio CLI launcher — `studio .` or `studio /path/to/project`
studio() {
  open -na "Android Studio" --args "$@"
}

# zoxide (used by tmux-sessionx directory mode)
eval "$(zoxide init zsh)"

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
