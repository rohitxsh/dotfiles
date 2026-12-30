#!/usr/bin/env bash
# Terminal setup for Linux: zsh with Oh My Zsh and Powerlevel10k, modern command-line tools (eza, bat, ripgrep, fd,
# fzf, zoxide, micro) and their aliases, for the user who runs it (root works too). Packages come from apt.
#
#   ./install.sh                  packages (via sudo or as root), pinned Oh My Zsh + theme + plugins, dotfiles
#   ./install.sh --no-packages    skip apt (tools you lack simply get no alias)
#   ./install.sh --no-zsh-switch  keep bash for SSH logins; the aliases still load in bash
#   ./install.sh --uninstall      remove the .bashrc block
#   ./install.sh --uninstall --restore   also put back the newest backup of each file it replaced
#
# Safe to re-run. A file of yours that it replaces is kept as <file>.bak-dotfiles-<date>, with a warning when you had
# edited it since the last install (keep personal changes in ~/.zshrc.local instead). Nothing changes for scripts, cron jobs or
# AI agents: everything loads only when a person is typing at a prompt (home/.config/shell/person.sh), and a person's
# SSH login switches to zsh from ~/.bashrc instead of changing the account's login shell.
set -euo pipefail

DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
STAMP=$(date +%Y%m%d-%H%M%S)
PACKAGES=(zsh git curl ca-certificates eza bat micro fzf ripgrep fd-find zoxide htop ncdu tmux jq)
# name  url  commit (the versions this setup was tested with; bump them deliberately)
PINS=(
  "ohmyzsh https://github.com/ohmyzsh/ohmyzsh.git f8277e5043302a15094bedffcaca48e497fbcbac"
  "powerlevel10k https://github.com/romkatv/powerlevel10k.git 8ed1f58e082e1cce85e1d69235d1a906cf3c643e"
  "zsh-autosuggestions https://github.com/zsh-users/zsh-autosuggestions.git 85919cd1ffa7d2d5412f6d3fe437ebdbeeec4fc5"
  "zsh-syntax-highlighting https://github.com/zsh-users/zsh-syntax-highlighting.git 1d85c692615a25fe2293bdd44b34c217d5d2bf04"
)
FILES=(.zshrc .zprofile .p10k.zsh .config/shell/person.sh .config/shell/aliases.sh .config/micro/settings.json .config/micro/bindings.json)
STATE="${XDG_STATE_HOME:-$HOME/.local/state}/dotfiles/installed.sha256"   # what this installer last wrote
BEGIN="# >>> dotfiles >>>"
END="# <<< dotfiles <<<"

packages=1 zsh_switch=1 uninstall=0 restore=0
for a in "$@"; do
  case "$a" in
    --no-packages) packages=0 ;;
    --no-zsh-switch) zsh_switch=0 ;;
    --uninstall) uninstall=1 ;;
    --restore) restore=1 ;;
    -h|--help) sed -n '2,14p' "$0"; exit 0 ;;
    *) echo "unknown option: $a" >&2; exit 2 ;;
  esac
done

say() { printf '== %s\n' "$*"; }

# Remove the managed block from a file (no-op when absent). Without its end line, there is no telling where it stops.
strip_block() {
  [ -f "$1" ] || return 0
  if [ "$(grep -cxF "$BEGIN" "$1")" != "$(grep -cxF "$END" "$1")" ]; then
    echo "$1 has a dotfiles block without its start or end line; delete what is left of the block, then run this again" >&2
    exit 1
  fi
  awk -v b="$BEGIN" -v e="$END" '$0 == b {skip=1; next} $0 == e {skip=0; next} !skip' "$1" > "$1.tmp-dotfiles"
  cat "$1.tmp-dotfiles" > "$1"; rm -f "$1.tmp-dotfiles"
}

if [ "$restore" = 1 ] && [ "$uninstall" = 0 ]; then echo "--restore goes with --uninstall" >&2; exit 2; fi
if [ "$uninstall" = 1 ]; then
  strip_block "$HOME/.bashrc"
  say "removed the dotfiles block from ~/.bashrc"
  if [ "$restore" = 1 ]; then
    for f in "${FILES[@]}"; do
      newest=$(ls -1 "$HOME/$f".bak-dotfiles-* 2>/dev/null | sort | tail -n 1 || true)
      if [ -n "$newest" ]; then cp -p "$newest" "$HOME/$f"; echo "   restored ~/$f from ${newest##*/}"; fi
    done
    rm -f "$STATE"
  else
    say "the replaced files keep their .bak-dotfiles-* backups (--uninstall --restore puts them back)"
  fi
  exit 0
fi

# The checksum this installer recorded for a file the last time it wrote it (empty when unknown).
last_written() { [ -f "$STATE" ] && awk -v f="$1" '$2 == f {print $1}' "$STATE" || true; }

# Install a file from home/ unless it is already identical. Back up what it replaces, unless that is this installer's
# own earlier version (a restore must find your file), and warn when you had edited that version.
put() {
  local src="$DIR/home/$1" dst="$HOME/$1" was now
  mkdir -p "$(dirname "$dst")" "$(dirname "$STATE")"
  now=$(sha256sum "$src" | cut -d' ' -f1)
  if ! { [ -f "$dst" ] && cmp -s "$src" "$dst"; }; then
    if [ -e "$dst" ]; then
      was=$(last_written "$1")
      if [ "$(sha256sum "$dst" | cut -d' ' -f1)" != "$was" ]; then
        cp -p "$dst" "$dst.bak-dotfiles-$STAMP"
        [ -z "$was" ] || echo "   warning: you had edited ~/$1; your version is kept as ~/$1.bak-dotfiles-$STAMP (personal changes belong in ~/.zshrc.local)"
      fi
    fi
    cp "$src" "$dst"
    echo "   $1"
  fi
  { grep -v "  $1\$" "$STATE" 2>/dev/null || true; echo "$now  $1"; } > "$STATE.tmp" && mv "$STATE.tmp" "$STATE"
}

# Clone or move a repository to its pinned commit.
pin() {
  local dir=$1 url=$2 sha=$3
  if [ -d "$dir/.git" ] && [ "$(git -C "$dir" rev-parse HEAD)" = "$sha" ]; then return 0; fi
  if [ ! -d "$dir/.git" ]; then
    git clone --quiet --filter=blob:none "$url" "$dir"
  else
    git -C "$dir" fetch --quiet origin
  fi
  git -C "$dir" -c advice.detachedHead=false checkout --quiet "$sha"
  echo "   $(basename "$dir") @ ${sha:0:7}"
}

if [ "$packages" = 1 ]; then
  say "packages"
  if [ "$(id -u)" = 0 ]; then SUDO=(); else SUDO=(sudo); fi
  "${SUDO[@]}" apt-get update -qq
  available=()
  for p in "${PACKAGES[@]}"; do
    if apt-cache show "$p" >/dev/null 2>&1; then available+=("$p"); else echo "   $p is not packaged here: skipped"; fi
  done
  DEBIAN_FRONTEND=noninteractive "${SUDO[@]}" apt-get install -y -qq --no-install-recommends "${available[@]}" >/dev/null
  echo "   ${available[*]}"
fi

command -v git >/dev/null || { echo "git is required (install it, or drop --no-packages)" >&2; exit 1; }

say "Oh My Zsh, Powerlevel10k and plugins (pinned)"
ZSH_DIR="$HOME/.oh-my-zsh"
for entry in "${PINS[@]}"; do
  read -r name url sha <<< "$entry"
  case "$name" in
    ohmyzsh) pin "$ZSH_DIR" "$url" "$sha" ;;
    powerlevel10k) pin "$ZSH_DIR/custom/themes/$name" "$url" "$sha" ;;
    *) pin "$ZSH_DIR/custom/plugins/$name" "$url" "$sha" ;;
  esac
done

say "dotfiles"
for f in "${FILES[@]}"; do put "$f"; done

say ".bashrc block"
touch "$HOME/.bashrc"
strip_block "$HOME/.bashrc"
{
  echo "$BEGIN"
  echo "# Managed by dotfiles/install.sh; edit outside this block. Loads only for a person at a prompt, never for commands or agents."
  echo 'if [ -f ~/.config/shell/person.sh ] && . ~/.config/shell/person.sh; then'
  if [ "$zsh_switch" = 1 ]; then
    echo '  # A person'"'"'s SSH login continues in zsh. Set DOTFILES_NO_ZSH=1 to stay in bash for one session.'
    echo '  if shopt -q login_shell && [ -n "${SSH_TTY:-}" ] && [ -t 0 ] && [ -z "${DOTFILES_NO_ZSH:-}" ] && command -v zsh >/dev/null; then'
    echo '    exec zsh -l'
    echo '  fi'
  fi
  echo '  [ -f ~/.config/shell/aliases.sh ] && . ~/.config/shell/aliases.sh'
  echo 'fi'
  echo "$END"
} >> "$HOME/.bashrc"
echo "   added"

say "done: open a new SSH session. Icons need a Nerd Font in your terminal (for example Cascadia Code NF)."
