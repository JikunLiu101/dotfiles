# Aliases oh-my-zsh doesn't have. Git and kubectl aliases come from its plugins.

alias python=python3
alias pip=pip3

alias c="clear"
alias ll="ls -lah"
alias lh="ls -a | egrep '^\.'"
alias copy="cp"
alias f='find . | grep'

# kubectl top; the oh-my-zsh kubectl plugin has none
alias ktp='kubectl top pods'
alias ktn='kubectl top nodes'

# quickly edit and reload .zshrc (omz reload restarts zsh; re-sourcing would duplicate hooks)
alias vz="vi ~/.zshrc"
alias sz="omz reload"

# Pretty print the PATH
alias path='echo; tr ":" "\n" <<< "$PATH"; echo;'
