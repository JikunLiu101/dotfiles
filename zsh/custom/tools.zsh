# Tool setup oh-my-zsh doesn't cover, or covers more slowly.

# Lazy jenv: java works through the shims; the full init runs on the first `jenv` call.
# (The oh-my-zsh jenv plugin runs `jenv init` at every start.)
if (( $+commands[jenv] )); then
  export PATH="$HOME/.jenv/shims:$PATH"
  jenv() {
    unfunction jenv
    eval "$(command jenv init -)"
    jenv "$@"
  }
fi

# iTerm2 shell integration, only inside iTerm2
if [[ "$TERM_PROGRAM" == "iTerm.app" && -r ~/.iterm2_shell_integration.zsh ]]; then
  source ~/.iterm2_shell_integration.zsh
fi

_zsh_as="$HOMEBREW_PREFIX/share/zsh-autosuggestions/zsh-autosuggestions.zsh"
[[ -r $_zsh_as ]] && source "$_zsh_as"
unset _zsh_as

# Autosuggestions in dim grey, so they don't look like typed text
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=8'

# Colored output: eza for listings, bat for files and man pages
if (( $+commands[eza] )); then
alias ll='eza -la --git --group-directories-first --icons=never'
alias la='eza -a --group-directories-first'
alias lt='eza --tree --level=2 --git-ignore'
fi
if (( $+commands[bat] )); then
# cat uses bat, but falls back to real cat when given flags (bat doesn't take -v, -e, ...)
cat() {
  if [[ " $* " == *" -"* ]]; then command cat "$@"
  else bat --paging=never --style=plain "$@"; fi
}
export BAT_THEME='TwoDark'
export MANPAGER="sh -c 'col -bx | bat -l man -p'"
export MANROFFOPT='-c'
fi
