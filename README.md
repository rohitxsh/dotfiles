# dotfiles

[![test](https://github.com/rohitxsh/dotfiles/actions/workflows/test.yml/badge.svg)](https://github.com/rohitxsh/dotfiles/actions/workflows/test.yml)
[![license: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

My terminal setup for Debian and Ubuntu servers (Proxmox VE included), in one idempotent installer:
- zsh with [Oh My Zsh](https://github.com/ohmyzsh/ohmyzsh) and the [Powerlevel10k](https://github.com/romkatv/powerlevel10k) prompt, plus autosuggestions and syntax highlighting;
- modern replacements for everyday commands;
- micro as the editor.

It is built for machines that also run scripts or AI agents, so it changes nothing for them. Everything loads only in a person's interactive shell, and the account's login shell is left alone.

```bash
git clone https://github.com/rohitxsh/dotfiles && cd dotfiles && ./install.sh
```

Open a new SSH session afterwards. Prompt icons need a [Nerd Font](https://www.nerdfonts.com/) in your terminal, for
example Cascadia Code NF (Microsoft's, in the [cascadia-code releases](https://github.com/microsoft/cascadia-code/releases)) or
MesloLGS NF.

## What you get

| Command | Runs | Notes |
|---|---|---|
| `ls` | `eza -la --icons --group-directories-first` | `ll` without hidden files, `lt` for a two-level tree |
| `cat` | `bat` | syntax highlighting; plain output when piped |
| `grep` | `rg` (ripgrep) | |
| `fd` | `fdfind` | Debian and Ubuntu name the binary `fdfind` |
| `nano` | `micro` | `EDITOR` and `VISUAL` are set to micro too |
| `z <dir>` | `zoxide`, then `ls` | jumps to a folder you've visited, then lists it |
| `fzm` | `fd` + `fzf` + `micro` | pick a file and open it |

Also installed: fzf, htop, ncdu, tmux, jq. micro copies through the terminal (OSC 52), so `Ctrl-C` in micro lands on your own machine's clipboard even over SSH; `cat` (bat) prints the whole file without a pager or line numbers, so you can select it in the terminal; and `Alt-/` or `Ctrl-_` comments lines.

## How it stays out of the way

- **Aliases only for people.** They load only in interactive shells. Scripts, cron jobs and `bash -c` commands keep the
  stock tools, and so do [Hermes Agent](https://github.com/NousResearch/hermes-agent) sessions (`HERMES_SESSION_ID` or
  `HERMES_HOME` set).
- **Login shell unchanged.** The account's login shell stays bash. A block in `~/.bashrc` switches a person's
  interactive SSH login to zsh. Set `DOTFILES_NO_ZSH=1` to stay in bash for one session, or install with
  `--no-zsh-switch`.
- **Safe to re-run.**
  - The installer runs again without changing anything twice.
  - It backs up every file it replaces as `<file>.bak-dotfiles-<date>`.
  - It pins Oh My Zsh, the theme and the plugins to tested commits (the `PINS` list in `install.sh`).
- **Room for your own settings.** Machine-specific lines go in `~/.zshrc.local`, which is never overwritten.

## Options

```
./install.sh                  packages (sudo, or as root), pinned Oh My Zsh + theme + plugins, dotfiles
./install.sh --no-packages    skip apt; tools you lack simply get no alias
./install.sh --no-zsh-switch  keep bash for SSH logins; the aliases still load in bash
./install.sh --uninstall      remove the ~/.bashrc block
```

Run it as the user you want to set up; root works too (no sudo needed then). Tested in CI on Debian 13, Ubuntu 24.04
and Ubuntu 26.04.

## Files

- `home/.zshrc`, `home/.p10k.zsh`: zsh and the prompt (run `p10k configure` to redesign it).
- `home/.config/shell/aliases.sh`: the aliases, shared by zsh and bash.
- `home/.config/micro/`: micro settings and key bindings.

## License

MIT. Oh My Zsh, Powerlevel10k and the plugins are fetched from their own repositories under their own licenses.
