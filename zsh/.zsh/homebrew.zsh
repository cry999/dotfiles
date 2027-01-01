HOMEBREW_PREFIX=/opt/homebrew
if [ $(uname) = "Linux" ]; then
  HOMEBREW_PREFIX=/home/linuxbrew/.linuxbrew
fi

export HOMEBREW_BUNDLE_FILE="$HOME/.config/Brewfile"
export PATH=$PATH:/usr/local/sbin
export PATH=$HOMEBREW_PREFIX/bin:$PATH
