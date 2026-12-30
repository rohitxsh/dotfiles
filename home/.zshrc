# Commands (zsh -ic '...') and AI agents get a stock zsh, plus the machine's own settings.
if ! source ~/.config/shell/person.sh; then
  [[ ! -f ~/.zshrc.local ]] || source ~/.zshrc.local
  return 0
fi

# Powerlevel10k instant prompt: keep this block at the top. Anything that may ask for input goes above it.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="powerlevel10k/powerlevel10k"
plugins=(
  zsh-autosuggestions
  zsh-syntax-highlighting   # must stay last
)
# Oh My Zsh and the plugins are pinned by install.sh; re-run it to update them instead of the built-in updater.
zstyle ':omz:update' mode disabled
source "$ZSH/oh-my-zsh.sh"
alias grep='grep --color=auto'   # Oh My Zsh's own alias silently skips .git, .idea, .venv and venv

# Prompt layout; run `p10k configure` to redo it.
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

# eza, bat, rg, fd, micro and zoxide aliases (shared with bash)
[[ ! -f ~/.config/shell/aliases.sh ]] || source ~/.config/shell/aliases.sh

# Machine-specific additions (nvm, project aliases, ...) live here, outside the managed files.
[[ ! -f ~/.zshrc.local ]] || source ~/.zshrc.local
