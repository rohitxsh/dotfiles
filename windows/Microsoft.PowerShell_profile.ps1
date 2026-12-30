# PowerShell version of the Linux setup in this repository. Scripts and agents get stock PowerShell: this returns
# at once when there is no real console, or when pwsh was started to run one command or script (no -NoExit).
if ([Console]::IsOutputRedirected -or [Console]::IsInputRedirected) { return }
$startArgs = [Environment]::GetCommandLineArgs()
if (-not ($startArgs -match '^(--?|/)noe') -and ($startArgs -match '^(--?|/)(c|com\w*|cwa|f|fi\w*|e|ec|en\w*|noni\w*)$|\.ps1$')) { return }

# Without this, text captured from bat, git and other tools is decoded as cp437 and non-English characters break
[Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)

# Prompt: the Powerlevel10k "lean" layout from .p10k.zsh
oh-my-posh init pwsh --config "$HOME\.config\oh-my-posh\p10k-lean.omp.json" | Invoke-Expression

# Grey inline suggestion, Right arrow accepts it (zsh-autosuggestions); F2 switches to a list
Set-PSReadLineOption -PredictionSource HistoryAndPlugin -PredictionViewStyle InlineView -HistoryNoDuplicates -HistorySearchCursorMovesToEnd
Set-PSReadLineKeyHandler -Key UpArrow -Function HistorySearchBackward
Set-PSReadLineKeyHandler -Key DownArrow -Function HistorySearchForward
Set-PSReadLineKeyHandler -Key Tab -Function MenuComplete

# Built-in commands (ls, cat, cd, ...) all stay stock so agents typing here get what they expect
function ll { eza -la --icons --group-directories-first @args }
function lt { eza --tree --level=2 --icons @args }
Set-Alias nano micro
function fzm { $file = fd --type f | fzf; if ($file) { micro $file } }

# shortcut: init script is cached to save ~130 ms per shell, delete the file after a zoxide update to refresh it
$zoxideInit = "$env:LOCALAPPDATA\zoxide-init.ps1"
if (-not (Test-Path $zoxideInit) -and (Get-Command zoxide -ErrorAction Ignore)) { zoxide init powershell | Set-Content $zoxideInit }
if (Test-Path $zoxideInit) {
    . $zoxideInit   # after the prompt, which it wraps. cd stays stock: a jumping cd lands in the wrong folder instead of failing
    Remove-Alias z -Force -ErrorAction Ignore   # zoxide's own z alias would win over this function
    function z { $from = "$PWD"; __zoxide_z @args; if ("$PWD" -ne $from) { ll } }
}

#f45873b3-b655-43a6-b217-97c00aa0db58 PowerToys CommandNotFound module
# Slow imports wait until the prompt is idle. PSFzf: Ctrl+R history, Ctrl+T insert a file path, Alt+C jump into a folder
$null = Register-EngineEvent PowerShell.OnIdle -MaxTriggerCount 1 -Action {
    Import-Module PSFzf -Global
    Set-PsFzfOption -PSReadlineChordReverseHistory 'Ctrl+r' -PSReadlineChordProvider 'Ctrl+t' -PSReadlineChordSetLocation 'Alt+c'
    Import-Module Microsoft.WinGet.CommandNotFound -Global
}
#f45873b3-b655-43a6-b217-97c00aa0db58
