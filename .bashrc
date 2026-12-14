# __________                 .__                                                               
# \______   \_____     ______|  |__ _______   ____                                             
#  |    |  _/\__  \   /  ___/|  |  \\_  __ \_/ ___\                                            
#  |    |   \ / __ \_ \___ \ |   Y  \|  | \/\  \___                                            
#  |______  /(____  //____  >|___|  /|__|    \___  >                                           
#         \/      \/      \/      \/             \/                                            

# Source global definitions
if [ -f /etc/bashrc ]; then
	. /etc/bashrc
fi

# Omarchy environment (OMARCHY_PATH + PATH), needed even for non-interactive shells
[[ -r /usr/share/omarchy/default/bash/env-bootstrap ]] && source /usr/share/omarchy/default/bash/env-bootstrap

# If not running interactively, don't do anything else (leave this above the rc source)
[[ $- != *i* ]] && return

# All the default Omarchy aliases and functions
# (don't mess with these directly, just overwrite them here!)
source "$OMARCHY_PATH/default/bash/rc"

# Add your own exports, aliases, and functions here.
#
# Make an alias for invoking commands you use constantly
# alias p='python'

# Are we interactive? Non-interactive shells (scp, rsync, ssh <cmd>) must produce
# ZERO stdout output or the transfer protocol breaks:
#   scp: Received message too long 538976288   <- that's 0x20202020, four spaces
# PATH exports below stay unguarded so remote commands can still find tools.
# Anything that PRINTS or is interactive-only must be wrapped in `if $IS_INTERACTIVE`.
case $- in
    *i*) IS_INTERACTIVE=true ;;
      *) IS_INTERACTIVE=false ;;
esac

# User specific environment
if ! [[ "$PATH" =~ "$HOME/.local/bin:$HOME/bin:" ]]
then
    PATH="$HOME/.local/bin:$HOME/bin:$PATH"
fi
export PATH
export PATH="$HOME/.emacs.d/bin:$PATH"
export PATH="$HOME/.local/share/nvim/lsp_servers/gopls:$PATH"
export PATH="$HOME/.local/share/nvim/lsp_servers/bashls:$PATH"

# Only needed for work machines
export PATH="/opt/mssql/bin:$PATH"
export PATH="/usr/share/dotnet:$PATH"
export PATH="$PATH:/home/austin/.dotnet/tools"

export PATH="$PATH:/home/austin/.BrowserDrivers/"

# User specific aliases and functions
# LS overwrite using lsd, a much better file display tool
alias nuget="mono /usr/local/bin/nuget.exe"
alias ls='eza'
alias lsa='eza -all'

alias dsc='disconnected'

alias mv='mv -i'

alias python=python3

alias vim='nvim'
alias v='nvim'

alias gs='git status'
alias glog='git log --oneline --graph'
alias glo='git log --oneline'

alias randombg='feh --randomize --bg-scale ~/Pictures/*'
alias showrouters='nmcli device wifi list'
alias updatestarship='sh -c "$(curl -fsSL https://starship.rs/install.sh)"'
alias startDefaultNetwork='sudo virsh net-start default'
alias mountFilesDrive='udisksctl mount -b /dev/sda1'
  export DENO_INSTALL="/home/austin/.deno"
  export PATH="$DENO_INSTALL/bin:$PATH"
alias gcane='git commit --amend --no-edit'
alias startJellyfinFiles='podman run --detach --label "io.containers.autoupdate=registry" --name jellyfinssd --publish 8096:8096/tcp --rm --user $(id -u):$(id -g) --userns keep-id --volume jellyfin-cache:/cache:Z --volume jellyfin-config:/config:Z --mount type=bind,source=/home/austin/Files/Jellyfin,destination=/Jellyfin,ro=true docker.io/jellyfin/jellyfin:latest'
alias startCalibreWeb='podman run -d   --name=calibre-web   -e PUID=1000   -e PGID=100999   -e TZ=Etc/UTC   -e DOCKER_MODS=linuxserver/mods:universal-calibre `#optional`   -e OAUTHLIB_RELAX_TOKEN_SCOPE=1 `#optional`   -p 8083:8083   -v /home/austin/Software/calibreweb/data:/config   -v /home/austin/Software/calibreweb/library:/books   --restart unless-stopped   lscr.io/linuxserver/calibre-web:latest'

if $IS_INTERACTIVE; then fastfetch; fi

export VISUAL=nvim
export EDITOR="$VISUAL"

export PATH="$HOME/.yarn/bin:$HOME/.config/yarn/global/node_modules/.bin:$PATH"
. "$HOME/.cargo/env"

# export NVM_DIR="$HOME/.nvm"
# [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
# [ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion

export PATH=$PATH:/usr/local/go/bin
export PATH=$PATH:/home/austin/WebDrivers
export GOPATH=$HOME/go
export PATH=$PATH:$GOROOT/bin:$GOPATH/bin

# Android Studio/React Native Dev Setup
export ANDROID_HOME=/home/austin/Android/Sdk/
export PATH=$PATH:$ANDROID_HOME/emulator
export PATH=$PATH:$ANDROID_HOME/platform-tools

# Add custom path to Omnisharp
export PATH=$PATH:/home/austin/Software/omnisharp
export PATH=$PATH:/home/austin/.local/bin/netcoredbg/
export PATH=$PATH:/home/austin/.config/emacs/bin


if $IS_INTERACTIVE; then set -o vi; fi


DOTNET_CLI_TELEMETRY_OPTOUT=1

if $IS_INTERACTIVE; then eval "$(starship init bash)"; fi

# pnpm
export PNPM_HOME="$HOME/.local/share/pnpm"
case ":$PATH:" in
  *":$PNPM_HOME:"*) ;;
  *) export PATH="$PNPM_HOME:$PATH" ;;
esac
# pnpm end
export PATH="$PATH:$HOME/.deno/bin"

# bun
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"

if $IS_INTERACTIVE && command -v wt >/dev/null 2>&1; then eval "$(command wt config shell init bash)"; fi
alias wtc='wt switch --create --no-cd'

if $IS_INTERACTIVE && command -v arbinger >/dev/null 2>&1; then
  source <(arbinger completions bash)
fi

. "$HOME/.local/share/../bin/env"
alias hx="helix"
# >>> trunkline shell integration >>>
tl() {
  local cd_file
  cd_file="$(mktemp)"
  command tl --cd-file "$cd_file" "$@"
  local rc=$?
  if [ -s "$cd_file" ]; then
    cd "$(cat "$cd_file")" || true
  fi
  rm -f "$cd_file"
  return $rc
}
# <<< trunkline shell integration <<<
# >>> trunkline completions >>>
_tl_complete() {
  local words=("${COMP_WORDS[@]:1}")
  local IFS=$'\n'
  local candidates
  candidates=$(command tl __complete "${words[@]}" 2>/dev/null)
  COMPREPLY=( $(compgen -W "${candidates}" -- "${COMP_WORDS[COMP_CWORD]}") )
}
complete -o default -F _tl_complete tl
# <<< trunkline completions <<<

eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
