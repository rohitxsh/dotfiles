# shellcheck shell=bash
# Aliases and helpers for a person's interactive shell (zsh or bash). Scripts, cron and AI agents keep the stock
# tools: this file returns at once in a non-interactive shell or a Hermes Agent session. Each alias is set only when
# its tool is installed.
case $- in *i*) ;; *) return 0 ;; esac
[ -n "${HERMES_SESSION_ID:-}${HERMES_HOME:-}" ] && return 0

_dotfiles_has() { command -v "$1" >/dev/null 2>&1; }

alias sudo='sudo '                       # aliases also work after sudo
_dotfiles_has batcat && alias bat='batcat'   # Debian/Ubuntu name the binary batcat
if _dotfiles_has bat || _dotfiles_has batcat; then
  alias cat='bat --paging=never --style=plain'   # whole file, no pager or line numbers: copyable from the terminal
fi
_dotfiles_has rg && alias grep='rg'
_dotfiles_has fdfind && ! _dotfiles_has fd && alias fd='fdfind'
if _dotfiles_has eza; then
  alias ls='eza -la --icons --group-directories-first'
  alias ll='eza -l --icons --group-directories-first'
  alias lt='eza --tree --level=2 --icons'   # a folder tree two levels deep
fi
if _dotfiles_has micro; then
  alias nano='micro'
  export EDITOR=micro VISUAL=micro       # git, crontab -e and friends open micro too
fi

# fzm: pick a file with fzf and open it in micro
fzm() {
  local finder file
  finder=$(command -v fd || command -v fdfind) || return 1
  file=$("$finder" --type f | fzf) && micro "$file"
}

# z <dir>: jump with zoxide, then list the folder
if _dotfiles_has zoxide; then
  if [ -n "${ZSH_VERSION:-}" ]; then eval "$(zoxide init zsh)"; else eval "$(zoxide init bash)"; fi
  z() { __zoxide_z "$@" && ls; }
fi

unset -f _dotfiles_has
