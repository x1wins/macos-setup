# If you come from bash you might have to change your $PATH.
export PATH="$HOME/bin:$HOME/.local/bin:/usr/local/bin:/opt/homebrew/bin:/opt/homebrew/opt/python@3.12/bin:$HOME/Library/Python/3.9/bin:$PATH"

# Path to your Oh My Zsh installation.
export ZSH="$HOME/.oh-my-zsh"

# Report foreground command boundaries to tmux.
if [[ -n $TMUX_PANE ]]; then
  autoload -Uz add-zsh-hook
  typeset -g _tmux_job_osc
  _tmux_job_osc=$(tmux display-message -p -t "$TMUX_PANE" '#{pane_command_running}' 2>/dev/null)

  _tmux_job_start() {
    typeset -g _tmux_job_started=1
    if [[ -n $_tmux_job_osc ]]; then
      printf '\e]133;C\a'
    else
      tmux set-option -p -t "$TMUX_PANE" @shell-job-running 1 2>/dev/null || true
    fi
  }

  _tmux_job_prompt() {
    local exit_status=$?
    if [[ -n ${_tmux_job_started-} ]]; then
      if [[ -n $_tmux_job_osc ]]; then
        printf '\e]133;D;%s\a' "$exit_status"
      else
        tmux set-option -p -t "$TMUX_PANE" @shell-job-running 0 \; \
          set-option -p -t "$TMUX_PANE" @shell-job-status "$exit_status" \; \
          set-option -w -t "$TMUX_PANE" @window-job-status "$exit_status" 2>/dev/null || true
      fi
      unset _tmux_job_started
    fi
    if [[ -n $_tmux_job_osc ]]; then
      printf '\e]133;A\a'
    fi
  }

  add-zsh-hook preexec _tmux_job_start
  add-zsh-hook precmd _tmux_job_prompt

  # Enable title-spinner tracking when launching Codex in this pane.
  codex() {
    local exit_status
    tmux set-option -p -t "$TMUX_PANE" @codex-title-tracking 1 2>/dev/null || true
    {
      command codex "$@"
      exit_status=$?
    } always {
      tmux set-option -pu -t "$TMUX_PANE" @codex-title-tracking 2>/dev/null || true
      tmux set-option -pu -t "$TMUX_PANE" @codex-turn-running 2>/dev/null || true
    }
    return "$exit_status"
  }
fi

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

if (( $+commands[fzf] )); then
  source <(fzf --zsh)
fi

# zsh-syntax-highlighting — MUST be sourced last
source /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
