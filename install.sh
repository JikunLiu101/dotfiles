#!/usr/bin/env bash
# Set up this machine from the repo.
#   ./install.sh           show what would change
#   ./install.sh --apply   do it
# Clones oh-my-zsh if missing, links ~/.zshrc to zsh/zshrc (backing up a
# real file first), creates ~/.zshrc.local from the example if missing,
# installs the Brewfile, and sets git to show diffs with delta.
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

if (( ! APPLY )); then echo; echo "Nothing changed. Run with --apply to do it."; fi
