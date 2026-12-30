# macOS

The Linux setup, on a Mac. The packages come from [Homebrew](https://brew.sh) instead of apt, and `install.sh` does the
rest with `--no-packages --no-zsh-switch`. Nothing here changes a Linux machine.

```bash
git clone https://github.com/rohitxsh/dotfiles && cd dotfiles
brew bundle --file macos/Brewfile
grep -qs shellenv ~/.profile || cat macos/profile >> ~/.profile
./install.sh --no-packages --no-zsh-switch
```

Then pick Cascadia Code NF in Terminal → Settings → Profiles → Text → Font, and open a new window. To update later, run
`git pull` and the last three lines again.

What differs from Linux:

- `install.sh` replaces `~/.zprofile` (keeping a backup), so move any lines you had there first: PATH and exports to
  `~/.profile`, everything else (nvm, for example) to `~/.zshrc.local`.
- `~/.zprofile` loads `~/.profile`, and the `macos/profile` line there puts Homebrew on PATH.
- zsh is already the login shell on macOS, so there is no switch from bash. The block in `~/.bashrc` only loads the
  aliases when you start bash yourself.
