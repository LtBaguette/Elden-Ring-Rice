#
# ~/.bashrc - Elden Ring rice (read by every interactive bash, e.g. each kitty window)
#

# If not running interactively, don't do anything
[[ $- != *i* ]] && return

alias ls='ls --color=auto'
alias grep='grep --color=auto'

# our own scripts (elden-theme, elden-lock, ...)
export PATH="$HOME/.local/bin:$PATH"

# Prompt:  ◆ folder ›
# Colours are terminal colour numbers (33 = yellow = gold, 90 = dim grey), so they follow
# the active elden-theme. \[ \] tell bash the codes take no space (keeps line editing right).
PS1='\[\e[33m\]◆\[\e[0m\] \[\e[1;33m\]\W\[\e[0m\] \[\e[90m\]›\[\e[0m\] '

# System info + rune when a kitty window opens. Only in kitty (the rune is drawn with
# kitty's image protocol) and only in the window's first shell, not in nested ones.
if [[ -n "$KITTY_WINDOW_ID" && "$SHLVL" -le 1 ]] && command -v fastfetch >/dev/null; then
    fastfetch
fi
