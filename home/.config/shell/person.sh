# shellcheck shell=sh
# Succeeds only when a person is typing at this prompt. ~/.bashrc and ~/.zshrc ask it before they load anything.
# It fails, so the shell stays stock, when the shell isn't interactive, when it was given a command (bash -lic '...',
# zsh -ic '...'), and inside Hermes Agent, Claude Code and Codex, which mark the shells they start.
case $- in *i*) ;; *) return 1 ;; esac
[ -z "${BASH_EXECUTION_STRING:-}${ZSH_EXECUTION_STRING:-}" ] &&
  [ -z "${HERMES_SESSION_ID:-}${HERMES_HOME:-}${CLAUDECODE:-}${CODEX_THREAD_ID:-}${CODEX_CI:-}" ]
