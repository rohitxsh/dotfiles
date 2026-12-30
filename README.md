# dotfiles

[![test](https://github.com/rohitxsh/dotfiles/actions/workflows/test.yml/badge.svg)](https://github.com/rohitxsh/dotfiles/actions/workflows/test.yml)
[![license: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

My terminal setup for Linux, macOS and Windows, with the same look and the same commands on each:

- a clean prompt with git status, autosuggestions and syntax highlighting: zsh with [Oh My Zsh](https://github.com/ohmyzsh/ohmyzsh) and [Powerlevel10k](https://github.com/romkatv/powerlevel10k) on Linux and macOS, PowerShell 7 with [Oh My Posh](https://github.com/JanDeDobbeleer/oh-my-posh) on Windows;
- modern command-line tools behind the everyday commands;
- micro as the editor.

**It is safe for machines that also run AI agents.** The setup is for a person typing at a prompt. Scripts and the commands
that AI agents such as Hermes Agent, Claude Code and Codex run keep the standard shell and tools.

## Install

**Linux**

```bash
git clone https://github.com/rohitxsh/dotfiles && cd dotfiles && ./install.sh
```

**macOS:** follow the steps in [macos/](macos/README.md). Homebrew installs the tools, and the same `install.sh` does the rest.

**Windows:** follow the steps in [windows/](windows/README.md). It has its own PowerShell 7 profile and prompt theme.

Open a new terminal or SSH session afterwards.

Prompt icons need a [Nerd Font](https://www.nerdfonts.com/) on the computer whose terminal you use, also when you connect
over SSH. Any of these works:

- **MesloLGS NF**, the one [Powerlevel10k recommends](https://github.com/romkatv/powerlevel10k#meslo-nerd-font-patched-for-powerlevel10k);
- **Cascadia Code NF**, from the [cascadia-code releases](https://github.com/microsoft/cascadia-code/releases);
- **JetBrainsMono** or **GeistMono**, from the [Nerd Fonts downloads](https://www.nerdfonts.com/font-downloads).

## What you get

On Windows, `cat` and the other built-in commands stay standard, and `EDITOR` isn't set. The rest of the table works there too.

| Command | Runs | Notes |
|---|---|---|
| `ll` | `eza -la --icons --group-directories-first` | `lt` for a two-level tree; `ls` stays the stock `ls`, so its flags (`ls -ltr`) keep working |
| `cat` | `bat` | syntax highlighting; plain output when piped, and the stock `cat` when you give an option (`cat -v`) |
| `fd` | `fdfind` | only on a Linux that names it `fdfind` |
| `Ctrl-R`, `Ctrl-T`, `Alt-C` | fzf | fuzzy history search, insert a file path, jump into a folder |
| `nano` | `micro` | `EDITOR` and `VISUAL` are set to micro too |
| `z <dir>` | `zoxide`, then `ll` | jumps to a folder you've visited, then lists it |
| `fzm` | `fd` + `fzf` + `micro` | pick a file and open it |

Also installed: ripgrep (`rg`; `grep` stays the stock `grep`, with colours) and, on Linux and macOS, htop, ncdu, tmux and jq. On those two, micro copies through the terminal (OSC 52), so `Ctrl-C` in micro lands on your own machine's clipboard even over SSH, if your terminal app supports that; `cat` (bat) prints the whole file without a pager or line numbers, so you can select it in the terminal; and `Alt-/` or `Ctrl-_` comments lines.

## How it stays out of the way of scripts and AI agents

On Linux and macOS:

- **Only for people.** One small file decides, `~/.config/shell/person.sh`. These keep the stock shell and tools:
  - scripts, cron jobs and `ssh host command`;
  - any shell that is given a command, interactive ones too (`bash -lic '...'`, `zsh -ic '...'`);
  - shells started by [Hermes Agent](https://github.com/NousResearch/hermes-agent), Claude Code and Codex, recognised by
    the variables they set. For another agent, add its variable to `person.sh`.
- **No silent surprises.** `grep` searches every folder (Oh My Zsh's own alias skips `.git`, `.venv` and others), and Oh
  My Zsh's git plugin is left out, because some of its shortcuts discard work.
- **Login shell unchanged.** On Linux, the account's login shell stays as it is. A block in `~/.bashrc` switches a person's
  SSH login to zsh. Set `DOTFILES_NO_ZSH=1` to stay in bash for one session, or install with
  `--no-zsh-switch`.
- **Safe to re-run.**
  - The installer runs again without changing anything twice.
  - It backs up every file of yours that it replaces as `<file>.bak-dotfiles-<date>`.
  - It pins Oh My Zsh, the theme and the plugins to tested commits (the `PINS` list in `install.sh`).
- **Your PATH stays the same in zsh.** `~/.zprofile` loads `~/.profile`, so `~/.local/bin`, `~/bin` and the exports there
  apply in zsh too.
- **Room for your own settings.** Machine-specific lines go in `~/.zshrc.local`, which is never overwritten. If you edit
  a managed file instead, the next install warns you and keeps your version as a backup.

On Windows, a PowerShell that is started to run a command or a script skips the profile's setup, and no built-in command is
replaced.

## Installer options (Linux and macOS)

On macOS, always use `--no-packages --no-zsh-switch`, as in its steps.

```
./install.sh                  packages (sudo, or as root), pinned Oh My Zsh + theme + plugins, dotfiles
./install.sh --no-packages    skip apt; tools you lack simply get no alias
./install.sh --no-zsh-switch  keep bash for SSH logins; the aliases still load in bash
./install.sh --uninstall      remove the ~/.bashrc block
./install.sh --uninstall --restore   also put back your files from their newest backup
```

Run it as the user you want to set up; root works too (no sudo needed then). It installs packages with `apt`; on a Linux
without `apt`, install the tools yourself and use `--no-packages`. A tool your system doesn't package is skipped, and its
alias with it (without eza, there is no `lt`, and `ll` is whatever your system or Oh My Zsh makes it). Every change is tested on four Linux releases.

## Files

- `home/.zshrc`, `home/.zprofile`, `home/.p10k.zsh`: zsh, its login setup and the prompt (run `p10k configure` to redesign it).
- `home/.config/shell/person.sh`: the check that keeps scripts and agents on the stock tools.
- `home/.config/shell/aliases.sh`: the aliases, shared by zsh and bash.
- `home/.config/micro/`: micro settings and key bindings.
- `macos/`: the Homebrew packages, the PATH line and the steps for a Mac.
- `windows/`: the PowerShell 7 profile, the prompt theme and the steps for Windows.

The macOS and Windows folders can't affect a Linux install: `install.sh` never reads them, and changes for those two systems
never go into `install.sh` or `home/`.

## License

MIT. Oh My Zsh, Oh My Posh, Powerlevel10k and the plugins are fetched from their own repositories under their own licenses.
