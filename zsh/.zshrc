export ZSH="$HOME/.oh-my-zsh"

ZSH_THEME="robbyrussell"

HIST_STAMPS="dd.mm.yyyy"

plugins=(
    git
    vi-mode
    zsh-autosuggestions
)

source $ZSH/oh-my-zsh.sh
source ~/.zsh_profile

# fnm
FNM_PATH="/home/michael/.local/share/fnm"
if [ -d "$FNM_PATH" ]; then
  export PATH="$FNM_PATH:$PATH"
  eval "$(fnm env --shell zsh)"
fi
