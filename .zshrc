# Added by Kiro CLI
case ":$PATH:" in *":$HOME/.local/bin:"*) ;; *) export PATH="${PATH:+$PATH:}$HOME/.local/bin" ;; esac


###############################################################
### This is Sal's standard .zshrc; use as a starting point
### if just are getting started with zsh. You will have to
### customize the ENVIRONMENT VARIABLES.
###############################################################

autoload -Uz compinit && compinit -u

OS_ID=$(source /etc/os-release; echo $ID)
if [ $TERM != linux ] && toe -a | grep -qs $TERM-256color
then
   TERM=$TERM-256color
fi

function hostip() { echo localhost }

# OC:x13-cachy:sal:ses_df5cd72abffeHJOukTa4SjCStL Edited
# Only a pane on the desktop host should use that desktop's X server.
_herdr_local_pane=0
if [[ $HERDR_ENV = 1 ]]; then
  () {
    local pid=$PPID parent comm old=$DISPLAY desktop dpy auth line
    unset DISPLAY
    _x_status=red
    while (( pid > 1 )); do
      read -r parent comm < <(ps -p "$pid" -o ppid= -o comm=) || return
      case ${comm:t} in
        herdr) break ;;
        sshd|sshd-session|sshd-auth) return ;;
      esac
      pid=$parent
    done
    (( pid > 1 )) || return
    _herdr_local_pane=1

    desktop=$(systemctl --user show-environment 2>/dev/null)
    for line in "${(@f)desktop}"; do
      case $line in
        DISPLAY=*) dpy=${line#*=} ;;
        XAUTHORITY=*) auth=${line#*=} ;;
      esac
    done
    # Never try a forwarded display, even if the desktop environment has one.
    [[ $dpy =~ '^:[0-9]+(\.[0-9]+)?$' ]] || dpy=:0
    local number=${dpy#:}
    [[ -S /tmp/.X11-unix/X${number%%.*} ]] || return
    if DISPLAY=$dpy XAUTHORITY=${auth:-${XAUTHORITY:-$HOME/.Xauthority}} timeout 1s xset q >/dev/null 2>&1; then
      export DISPLAY=$dpy XAUTHORITY=${auth:-${XAUTHORITY:-$HOME/.Xauthority}}
      _x_status=green
      [[ $old = $dpy ]] || print -u2 -- "Local Herdr pane: using desktop DISPLAY=$dpy (was ${old:-unset})."
    else
      print -u2 -- "Local Herdr pane: could not open desktop display $dpy; leaving DISPLAY unset."
    fi
  }
elif [[ -n $SSH_CONNECTION || -n $SSH_CLIENT || -n $SSH_TTY ]]; then
  # Keep any explicitly forwarded DISPLAY available, but don't connect on startup.
  _x_status=yellow
else
if [[ ! -z $WSLENV ]]; then
   export DISPLAY=$(hostip):0
   timeout 1s xset q >/dev/null 2>&1 && _x_status=green || _x_status=red
   if [[ $_x_status = red ]]; then
     echo -e "\033[33mNo X11; falling back to WSLg\033[0m"
     DISPLAY=":0"
     timeout 1s xset q >/dev/null 2>&1 && _x_status=green || _x_status=red
   fi
fi

if [[ -n "$WAYLAND_DISPLAY" ]]; then # WAYLAND_DISPLAY can be a path or just a name like "wayland-0"
  local sock="${WAYLAND_DISPLAY}"
  [[ "${sock}" != /* ]] && sock="${XDG_RUNTIME_DIR}/${sock}"
  [[ -S "$sock" ]] && _x_status=green || _x_status=red
else
  timeout 1s xset q >/dev/null 2>&1 && _x_status=green || _x_status=red
fi
fi # non-Herdr, non-SSH shell

# [[ -z $PS18 ]] || print -P "Sourcing file %B%N%b
# SSH_CONNECTION=%B$SSH_CONNECTION%b
# HOST=%B$HOST%b
# OS_ID=%B$OS_ID%b
# USER=%B$USER%b
# TERM=%B$TERM%b
# tty=%B%y%b
# DISPLAY=%F{$_x_status}$DISPLAY%f"
#SSH_CONNECTION=%B$SSH_CONNECTION%b
[[ -z $PS1 ]] || print -P "Sourcing file %B%N%b
Logged in as %B$USER@$HOST%b
%B$TERM%b on %B%y%b
DISPLAY=%F{$_x_status}${DISPLAY//\%/%%}%f"

PS4='+%{%F{green}%}%N%{%}:%{%F{yellow}%}%i%{%f%}> '

# These need to be up here, for now; cygpath is in ~/bin
PATH=~/bin:~/.local/bin:$PATH

###############################################################
### SHELL SETTINGS
###############################################################

unset HISTFILE
histchars='!;#'

GLOBIGNORE=.:..
ESC=$'\e'
# for zsh builtin time command
TIMEFMT="${ESC}[1;33mElapsed: %*E${ESC}[0m"
# for /bin/time
export TIME="${ESC}[1;33mElapsed: %E${ESC}[0m"

# Format trace output with color
# +++file-or-func:11>
PS4="+%{%F{green}%}%N%{$reset_color%}:%{%F{yellow}%}%i%{%f%}> "

## load any secret keys
if [[ -f ~/.credentials ]]; then
  set -a
  . ~/.credentials
  set +a
fi

export LESSOPEN='|lesspipe.sh %s'
#export LESS=''

#export TOOLS_DIR=~/tools

###############################################################
### PATH CONSTRUCTION
###############################################################

PATH=$PATH:/snap/bin

###############################################################
### Stuff...
###############################################################

setopt HIST_IGNORE_SPACE
setopt extended_glob

# Set name of the theme to load.
# Look in ~/.oh-my-zsh/themes/
# Optionally, if you set this to "random", it'll load a random theme each
# time that oh-my-zsh is loaded.
#ZSH_THEME="robbyrussell"

# Example aliases
# alias zshconfig="mate ~/.zshrc"
# alias ohmyzsh="mate ~/.oh-my-zsh"

# Set to this to use case-sensitive completion
# CASE_SENSITIVE="true"

# Comment this out to disable bi-weekly auto-update checks
# DISABLE_AUTO_UPDATE="true"

# Uncomment to change how many often would you like to wait before auto-updates occur? (in days)
# export UPDATE_ZSH_DAYS=13

# Uncomment following line if you want to disable colors in ls
# DISABLE_LS_COLORS="true"

# Uncomment following line if you want to disable autosetting terminal title.
# DISABLE_AUTO_TITLE="true"

# Uncomment following line if you want red dots to be displayed while waiting for completion
COMPLETION_WAITING_DOTS="true"

# Which plugins would you like to load? (plugins can be found in ~/.oh-my-zsh/plugins/*)
# Custom plugins may be added to ~/.oh-my-zsh/custom/plugins/
# Example format: plugins=(rails git textmate ruby lighthouse)

zle -N cls
function cls() {
  #tput reset  (this doesn't work with PuTTY, at least not with TERM=xterm)
  echo -n -e "\ec\e[3J" ;# Clear the scrollback buffer
  zle clear-screen ;# redisplays the prompt and current command line
}


histchars='!;#'

ZSH_CUSTOM=$HOME/.oh-my-zsh-custom
ZSH=$HOME/.oh-my-zsh
if [[ -f $ZSH/oh-my-zsh.sh ]]
then
    plugins=(git pip dircycle encode64 urltools)
    # Path to your oh-my-zsh configuration.
    ZSH_THEME="sm"
    MYBG=024
    source $ZSH/oh-my-zsh.sh
else
    echo "*** Oh-my-zsh is not present"
fi

precmd_functions+=(set_newest)

set_newest() {
  newest=$(echo *(Nom[1]))
}

###############################################################
### LOAD ALL STANDARD ALIASES AND FUNCTIONS
###############################################################
[ -f ~/.aliases ] && . ~/.aliases

# This needs to be set after oh-my-zsh is loaded, or else
# it gets unset
bindkey '^L' cls ;# C-Shift-L

# Note: do not move this up near the other variables, e.g. near LESSOPEN;
# oh-my-zsh sets LESS, so our own setting has to be way down here
export LESS='-i -R -x4'
export LESSCHARSET=utf-8


# Strip out all references to "." in PATH, including :: and trailing : which
# apparently are interpreted as .
# . in PATH is a security threat, and also can cause unexpected behaviors.
# TODO: also remove relative paths, such as :bin:
PATH=${PATH/::/:}
PATH=${PATH/:.:/:}
PATH=${PATH/:.\/*:/:}
PATH=${PATH%:}

export LD_LIBRARY_PATH="$HOME/.local/lib:$LD_LIBRARY_PATH"

# deprecated variable, causes warnings to stdout
unset GREP_OPTIONS
unset GREP_COLOR

export NO_AT_BRIDGE=1 ; # https://unix.stackexchange.com/a/230442

export SUDO_EDITOR=vim


if [[ -d $HOME/.nvm ]]
then
  export NVM_DIR="$HOME/.nvm"
  [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
  [ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion

# place this after nvm initialization!
autoload -U add-zsh-hook
load-nvmrc() {
  command -v tr &>/dev/null || return
  local node_version="$(nvm version)"
  local nvmrc_path="$(nvm_find_nvmrc)"

  if [ -n "$nvmrc_path" ]; then
    local nvmrc_node_version=$(nvm version "$(cat "${nvmrc_path}")")

    if [ "$nvmrc_node_version" = "N/A" ]; then
      nvm install
    elif [ "$nvmrc_node_version" != "$node_version" ]; then
      nvm use
    fi
  elif [ "$node_version" != "$(nvm version default)" ]; then
    echo "Reverting to nvm default version"
    nvm use default
  fi
}
add-zsh-hook chpwd load-nvmrc
load-nvmrc
fi

export QUOTING_STYLE=escape
eval $(dircolors $HOME/bin/dircolors.txt)

command direnv > /dev/null 2>&1 && eval "$(direnv hook zsh)" || echo 'Please install direnv'

# Move direnv's chpwd hook to the end so it runs after rvm/nvm hooks
chpwd_functions=( ${chpwd_functions[@]:#_direnv_hook} _direnv_hook )

if [ $TILIX_ID ] || [ $VTE_VERSION ]; then
  #echo "vte init for tilix"
  source /etc/profile.d/vte.sh
fi

if [ -f $HOME/.custom.sh ]
then
  echo "Now sourcing $HOME/.custom.sh"
  source $HOME/.custom.sh
fi

#THIS MUST BE AT THE END OF THE FILE FOR SDKMAN TO WORK!!!
export SDKMAN_DIR="$HOME/.sdkman"
[[ -s "$HOME/.sdkman/bin/sdkman-init.sh" ]] && source "$HOME/.sdkman/bin/sdkman-init.sh"


# kiro-cli: translate English to shell command (Ctrl+K)
_kiro_translate() {
  local cmd
  cmd=$(echo "$BUFFER" | kiro-cli translate 2>/dev/null)
  if [[ -n "$cmd" ]]; then
    BUFFER="$cmd"
    CURSOR=${#BUFFER}
  fi
}
zle -N _kiro_translate
bindkey '^G' _kiro_translate

# bun completions
[ -s "$HOME/.bun/_bun" ] && source "$HOME/.bun/_bun"

# bun
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"


# NVM already loaded above (see "if [[ -d $HOME/.nvm ]]" block)

true

# opencode
export PATH=/home/sal/.opencode/bin:$PATH

# OC:CUDA-LINUX:sal:ses_ddab4eaacffeu0Y2VrgCIOXXpT
# Inherit the local user's Plasma bus, including in SSH/terminal-app shells.
plasma_dbus_env() {
  local pid entry address
  local -a addresses
  local -U addresses
  for pid in ${(f)"$(pgrep -u "$EUID" -x plasmashell)"}; do
    [[ -r /proc/$pid/environ ]] || continue
    while IFS= read -r -d $'\0' entry; do
      if [[ $entry == DBUS_SESSION_BUS_ADDRESS=* ]]; then
        address=${entry#*=}
        [[ -n $address ]] && addresses+=("$address")
        break
      fi
    done < /proc/$pid/environ
  done
  if (( ${#addresses} == 1 )); then
    export DBUS_SESSION_BUS_ADDRESS=${addresses[1]}
  elif (( ${#addresses} > 1 )); then
    print -u2 -- 'Multiple Plasma D-Bus addresses found; keeping the existing environment.'
    return 1
  fi
}
#plasma_dbus_env

if (( $+functions[kde6] )) && [[ -z $WSLENV && ( $HERDR_ENV != 1 || $_herdr_local_pane == 1 ) ]]; then
  kde6 || :
fi
