# shellcheck shell=bash
# Aliases and helpers for a person's interactive shell (zsh or bash). ~/.bashrc and ~/.zshrc load this file only when
# person.sh says so; scripts, cron and AI agents keep the stock tools. Each alias is set only when its tool is installed.

_dotfiles_has() { command -v "$1" >/dev/null 2>&1; }

alias sudo='sudo '                       # aliases also work after sudo
_dotfiles_bat=bat
_dotfiles_has batcat && _dotfiles_bat=batcat && alias bat='batcat'   # Debian/Ubuntu name the binary batcat
if _dotfiles_has bat || _dotfiles_has batcat; then
  # Whole file, no pager or line numbers: copyable from the terminal. With an option (cat -v), it is the stock cat.
  cat() {
    local a
    for a in "$@"; do case $a in -?*) command cat "$@"; return ;; esac; done
    command "$_dotfiles_bat" --paging=never --style=plain "$@"
  }
fi
_dotfiles_has fdfind && ! _dotfiles_has fd && alias fd='fdfind'
# ls stays the stock ls (its flags, e.g. ls -ltr, keep working); eza is on ll and lt
if _dotfiles_has eza; then
  alias ll='eza -la --icons --group-directories-first'   # everything, hidden files included, folders first
  alias lt='eza --tree --level=2 --icons'                # a folder tree two levels deep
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

# z <dir>: jump with zoxide, then list the folder (eza when installed)
if _dotfiles_has zoxide; then
  if [ -n "${ZSH_VERSION:-}" ]; then eval "$(zoxide init zsh)"; else eval "$(zoxide init bash)"; fi
  z() { __zoxide_z "$@" || return; if command -v eza >/dev/null 2>&1; then eza -la --icons --group-directories-first; else ls -la; fi; }
fi

# fzf key bindings: Ctrl-R fuzzy history, Ctrl-T insert a file path, Alt-C jump into a folder
if _dotfiles_has fzf; then
  if [ -n "${ZSH_VERSION:-}" ]; then _dotfiles_sh=zsh; else _dotfiles_sh=bash; fi
  if fzf --"$_dotfiles_sh" >/dev/null 2>&1; then
    eval "$(fzf --"$_dotfiles_sh")"                            # fzf 0.48 and newer
  elif [ -f "/usr/share/doc/fzf/examples/key-bindings.$_dotfiles_sh" ]; then
    # shellcheck disable=SC1090  # the zsh or bash variant of the packaged file
    . "/usr/share/doc/fzf/examples/key-bindings.$_dotfiles_sh"  # older Debian/Ubuntu packages
  fi
  unset _dotfiles_sh
fi

unset -f _dotfiles_has
