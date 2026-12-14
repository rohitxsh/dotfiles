# A login zsh (the SSH switch from ~/.bashrc runs `zsh -l`) loads ~/.profile like bash would, so PATH keeps
# ~/.local/bin and ~/bin and the exports there still apply. On Debian and Ubuntu, ~/.profile loads ~/.bashrc
# before it sets PATH, and the switch to zsh happens inside ~/.bashrc, so the rest of ~/.profile never ran.
# ~/.profile loads ~/.bashrc only under bash, so this doesn't loop.
[[ -f ~/.profile ]] && emulate sh -c '. ~/.profile'
