# Windows (PowerShell 7)

The same prompt, suggestions and commands for PowerShell 7 on Windows. It is separate from the Linux setup: `install.sh`
never reads this folder, and nothing here changes a Linux machine.

From the root of the repository, in PowerShell 7:

```powershell
# tools
'JanDeDobbeleer.OhMyPosh', 'ajeetdsouza.zoxide', 'junegunn.fzf', 'sharkdp.fd', 'sharkdp.bat', 'eza-community.eza',
'BurntSushi.ripgrep.MSVC', 'zyedidia.micro' | ForEach-Object { winget install --id $_ -e --source winget }
Install-PSResource PSFzf, Microsoft.WinGet.CommandNotFound

# keep the files you have, then copy the new ones
$stamp = Get-Date -Format yyyyMMdd-HHmmss
$PROFILE, "$HOME\.config\oh-my-posh\p10k-lean.omp.json", "$HOME\.config\micro\bindings.json" |
  Where-Object { Test-Path $_ } | ForEach-Object { Copy-Item $_ "$_.bak-dotfiles-$stamp" }
New-Item -ItemType Directory -Force (Split-Path $PROFILE), "$HOME\.config\oh-my-posh", "$HOME\.config\micro" | Out-Null
Copy-Item windows\Microsoft.PowerShell_profile.ps1 $PROFILE
Copy-Item windows\p10k-lean.omp.json "$HOME\.config\oh-my-posh\"
Copy-Item home\.config\micro\bindings.json "$HOME\.config\micro\"
```

Open a new terminal tab afterwards, with a Nerd Font such as Cascadia Code NF.

What differs from Linux:

- `cat` and every other built-in command stay stock, because PowerShell functions, unlike aliases in zsh, also reach the
  scripts you run. Use `bat` by name.
- `EDITOR` isn't set. `nano` opens micro.
- micro uses the Windows clipboard directly.
- The prompt is [Oh My Posh](https://github.com/JanDeDobbeleer/oh-my-posh), because Powerlevel10k is for zsh only.
