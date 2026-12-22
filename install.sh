#!/usr/bin/env bash
# Set up this machine from the repo.
#   ./install.sh           show what would change
#   ./install.sh --apply   do it
# Clones oh-my-zsh if missing, links ~/.zshrc to zsh/zshrc (backing up a
# real file first), creates ~/.zshrc.local from the example if missing,
# installs the Brewfile, sets git to show diffs with delta, and makes this
# repo use the personal GitHub account.
set -euo pipefail

REPO="$(cd "$(dirname "$0")" && pwd -P)"
APPLY=0
case ${1:-} in
  "") ;;
  --apply) APPLY=1 ;;
  *) echo "unknown argument: $1" >&2; exit 2 ;;
esac

run() {
  echo "+ $*"
  if (( APPLY )); then "$@"; fi
}

# oh-my-zsh first, so a failed clone stops before ~/.zshrc changes.
# Cloned directly: its installer would replace the ~/.zshrc symlink.
if [[ -d ~/.oh-my-zsh ]]; then
  echo "ok: ~/.oh-my-zsh exists"
else
  run git clone --depth 1 https://github.com/ohmyzsh/ohmyzsh.git ~/.oh-my-zsh
fi

if [[ -L ~/.zshrc && $(readlink ~/.zshrc) == "$REPO/zsh/zshrc" ]]; then
  echo "ok: ~/.zshrc already links to the repo"
else
  if [[ -e ~/.zshrc || -L ~/.zshrc ]]; then
    run mv ~/.zshrc ~/.zshrc.bak-"$(date +%Y%m%d%H%M%S)"
  fi
  run ln -s "$REPO/zsh/zshrc" ~/.zshrc
fi

if [[ -e ~/.zshrc.local ]]; then
  echo "ok: ~/.zshrc.local exists"
else
  run cp "$REPO/zsh/zshrc.local.example" ~/.zshrc.local
fi

if command -v brew >/dev/null; then
  run brew bundle --no-upgrade --file "$REPO/Brewfile"
else
  echo "skip: Homebrew not installed (https://brew.sh), then run this again"
fi

if (( APPLY )) && ! command -v delta >/dev/null; then
  echo "skip: delta not installed, git pager left unchanged"
else
  run git config --global core.pager delta
  run git config --global interactive.diffFilter 'delta --color-only'
  run git config --global delta.navigate true
  run git config --global delta.line-numbers true
  run git config --global delta.syntax-theme TwoDark
fi

# This repo pushes and pulls as the personal GitHub account, whichever gh account
# is active. Only this repo's .git/config changes. The helper asks gh for that
# account's token each time and answers only "get", so no token is stored.
# Needs a one-time `gh auth login` with that account.
GH_USER=JikunLiu101
HELPER='!f() { test "$1" = get || exit 0; echo username='"$GH_USER"'; echo "password=$(gh auth token --user '"$GH_USER"')"; }; f'
if [[ $(git -C "$REPO" config --local --get-all credential.https://github.com.helper 2>/dev/null) == $'\n'"$HELPER" ]]; then
  echo "ok: this repo uses the $GH_USER GitHub account"
else
  # An empty helper first clears the global ones (gh's active account) for this repo
  run git -C "$REPO" config --local --replace-all credential.https://github.com.helper ""
  run git -C "$REPO" config --local --add credential.https://github.com.helper "$HELPER"
fi

if (( ! APPLY )); then echo; echo "Nothing changed. Run with --apply to do it."; fi
