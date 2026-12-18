#!/usr/bin/env bash

HERE=$(dirname $(realpath $0))

function check_command() {
  if ! command -v "$1" &> /dev/null; then
      echo "$1 is not installed. Please install it first."
      exit 1
  fi
}

check_command stow
check_command git

# build starship toml
for theme in "latte" "frappe" "macchiato" "mocha"; do
  echo "palette = 'catppuccin_$theme'" >./starship/.config/starship/starship.$theme.toml
  cat ./starship/.config/starship/starship.toml >>./starship/.config/starship/starship.$theme.toml
done

stow -R -v -d ${HERE} -t $HOME \
  aerospace  \
  bat        \
  borders    \
  git        \
  ghostty    \
  nvim       \
  rex        \
  sketchybar \
  snippets   \
  starship   \
  tmux       \
  yazi       \
  zsh

function is_gitconfig_included() {
  git config --global --get-all include.path | grep -q "$1"
}

git_config_extensions=(
  "~/.config/git/delta.gitconfig"
)

for extension in "${git_config_extensions[@]}"; do
  if ! is_gitconfig_included "$extension"; then
    git config --global --add include.path "$extension"
  fi
done

if [ ! -d ~/.config/delta/themes ]; then
  git clone https://github.com/catppuccin/delta.git ~/.config/delta/themes
else
  pushd ~/.config/delta/themes
  git pull --all -p
  popd
fi

# Lean 4: elan (brew "elan-init") があれば、既定ツールチェーンを用意する
# プロジェクトごとのバージョンは各リポジトリの lean-toolchain で elan が自動解決する
if command -v elan &> /dev/null; then
  if ! elan toolchain list | grep -q 'leanprover/lean4'; then
    elan default leanprover/lean4:stable
  fi
else
  echo "elan is not installed. Run 'brew install elan-init' to use Lean 4."
fi

# NOTE: lua 5.5 が必要
(git clone https://github.com/FelixKratz/SbarLua.git /tmp/SbarLua && cd /tmp/SbarLua/ && make install && rm -rf /tmp/SbarLua/)
