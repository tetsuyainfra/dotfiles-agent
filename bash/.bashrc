# ~/.bashrc: executed by bash(1) for non-login shells.
# see /usr/share/doc/bash/examples/startup-files (in the package bash-doc)
# for examples

# If not running interactively, don't do anything
case $- in
    *i*) ;;
      *) return;;
esac

# システム共通設定の読み込み（Fedora 等の /etc/bashrc）
if [ -f /etc/bashrc ]; then
  # shellcheck source=/dev/null
  . /etc/bashrc
fi

# don't put duplicate lines or lines starting with space in the history.
# See bash(1) for more options
HISTCONTROL=ignoreboth

# append to the history file, don't overwrite it
shopt -s histappend

# for setting history length see HISTSIZE and HISTFILESIZE in bash(1)
HISTSIZE=1000
HISTFILESIZE=2000

# check the window size after each command and, if necessary,
# update the values of LINES and COLUMNS.
shopt -s checkwinsize

# If set, the pattern "**" used in a pathname expansion context will
# match all files and zero or more directories and subdirectories.
#shopt -s globstar

# make less more friendly for non-text input files, see lesspipe(1)
#[ -x /usr/bin/lesspipe ] && eval "$(SHELL=/bin/sh lesspipe)"

# set variable identifying the chroot you work in (used in the prompt below)
if [ -z "${debian_chroot:-}" ] && [ -r /etc/debian_chroot ]; then
    debian_chroot=$(cat /etc/debian_chroot)
fi

# Load Git's prompt helper when available.
if command -v git >/dev/null 2>&1; then
    _git_prompt_script="$(git --exec-path)/git-sh-prompt"
    if [ -r "$_git_prompt_script" ]; then
        . "$_git_prompt_script"
    elif [ -r /etc/bash_completion.d/git-prompt ]; then
        . /etc/bash_completion.d/git-prompt
    elif [ -r /usr/share/git-core/contrib/completion/git-prompt.sh ]; then
        . /usr/share/git-core/contrib/completion/git-prompt.sh
    fi
    unset _git_prompt_script
fi

# set a fancy prompt (non-color, unless we know we "want" color)
case "$TERM" in
    xterm-color|*-256color) color_prompt=yes;;
esac

# uncomment for a colored prompt, if the terminal has the capability; turned
# off by default to not distract the user: the focus in a terminal window
# should be on the output of commands, not on the prompt
#force_color_prompt=yes

if [ -n "$force_color_prompt" ]; then
    if [ -x /usr/bin/tput ] && tput setaf 1 >&/dev/null; then
	# We have color support; assume it's compliant with Ecma-48
	# (ISO/IEC-6429). (Lack of such support is extremely rare, and such
	# a case would tend to support setf rather than setaf.)
	color_prompt=yes
    else
	color_prompt=
    fi
fi

if [ "$color_prompt" = yes ]; then
   #PS1='${debian_chroot:+($debian_chroot)}\[\033[01;32m\]\u@\h(A-Deb)\[\033[00m\]:\[\033[01;34m\]\w\[\033[00m\]\$ '
   PS1='${debian_chroot:+($debian_chroot)}\[\033[01;32m\]\u@Anti-Deb\[\033[00m\]:\[\033[01;34m\]\w'
   if declare -F __git_ps1 >/dev/null; then
       PS1+='$( __git_ps1 " (%s)" )'
   fi
   PS1+='\[\033[00m\]\$ '
else
   #S1='${debian_chroot:+($debian_chroot)}\u@\h:\w\$ '
   S1='${debian_chroot:+($debian_chroot)}\u@Anti-Deb:\w\$ '
fi
unset color_prompt force_color_prompt

# If this is an xterm set the title to user@host:dir
case "$TERM" in
xterm*|rxvt*)
    PS1="\[\e]0;${debian_chroot:+($debian_chroot)}\u@\h: \w\a\]$PS1"
    ;;
*)
    ;;
esac

# enable color support of ls and also add handy aliases
if [ -x /usr/bin/dircolors ]; then
    test -r ~/.dircolors && eval "$(dircolors -b ~/.dircolors)" || eval "$(dircolors -b)"
    alias ls='ls --color=auto'
    #alias dir='dir --color=auto'
    #alias vdir='vdir --color=auto'

    #alias grep='grep --color=auto'
    #alias fgrep='fgrep --color=auto'
    #alias egrep='egrep --color=auto'
fi

# colored GCC warnings and errors
#export GCC_COLORS='error=01;31:warning=01;35:note=01;36:caret=01;32:locus=01:quote=01'

# some more ls aliases
alias ll='ls -l'
alias la='ls -A'
alias lla='ls -lA'
alias l='ls -CF'

# Alias definitions.
# You may want to put all your additions into a separate file like
# ~/.bash_aliases, instead of adding them here directly.
# See /usr/share/doc/bash-doc/examples in the bash-doc package.

if [ -f ~/.bash_aliases ]; then
    . ~/.bash_aliases
fi

# enable programmable completion features (you don't need to enable
# this, if it's already enabled in /etc/bash.bashrc and /etc/profile
# sources /etc/bash.bashrc).
if ! shopt -oq posix; then
  if [ -f /usr/share/bash-completion/bash_completion ]; then
    . /usr/share/bash-completion/bash_completion
  elif [ -f /etc/bash_completion ]; then
    . /etc/bash_completion
  fi
fi

# ~/.local/bin を PATH に追加（未設定の場合のみ）
if [ -d "$HOME/.local/bin" ]; then
  case ":$PATH:" in
    *":$HOME/.local/bin:"*) ;;
    *) export PATH="$HOME/.local/bin:$PATH" ;;
  esac
fi

# mise の有効化
if [ -x "$HOME/.local/bin/mise" ]; then
  eval "$("$HOME/.local/bin/mise" activate bash)"
elif command -v mise >/dev/null 2>&1; then
  eval "$(mise activate bash)"
fi


# WSL 環境専用設定
if [ -n "${WSL_DISTRO_NAME:-}" ] || grep -qiE 'microsoft|wsl' /proc/version 2>/dev/null; then
  # WSLg
  export GALLIUM_DRIVER=d3d12
  export MESA_D3D12_DEFAULT_ADAPTER_NAME=NVIDIA
  export LIBGL_ALWAYS_SOFTWARE=false

  # fcitx4/5
  export GTK_IM_MODULE=fcitx
  export QT_IM_MODULE=fcitx
  export XMODIFIERS=@im=fcitx
  if command -v fcitx5 >/dev/null 2>&1 && ! pgrep -x fcitx5 >/dev/null 2>&1 && [ "$SHLVL" = 1 ]; then
    # WSLg + Debian13ではwaylandは現状使えない@2016-12-27
    (fcitx5 -d --disable=wayland > /dev/null 2>&1 &)
  fi

  # gnome-keyring-daemon (secrets)
  if [ -z "${DBUS_SESSION_BUS_ADDRESS:-}" ] && [ -S "/run/user/$(id -u)/bus" ]; then
    export DBUS_SESSION_BUS_ADDRESS="unix:path=/run/user/$(id -u)/bus"
  fi
  # プロセス名 15 文字制限により comm は gnome-keyring-d になる
  if command -v gnome-keyring-daemon >/dev/null 2>&1 && ! pgrep -u "$(id -u)" -x gnome-keyring-d >/dev/null 2>&1; then
    _gkr_env="$(gnome-keyring-daemon --start --components=secrets 2>/dev/null)"
    if [ -n "$_gkr_env" ]; then
      while IFS='=' read -r _k _v; do
        case "$_k" in
          GNOME_KEYRING_*|SSH_AUTH_SOCK) export "$_k=$_v" ;;
        esac
      done <<< "$_gkr_env"
    fi
    unset _gkr_env _k _v
  fi

  # Windows ドライブがマウントされていない場合, WSL内でVSCodeを実行するとみなす
  if ! grep -qE ' (drvfs |9p [^ ]*aname=drvfs)' /proc/mounts 2>/dev/null; then
    export DONT_PROMPT_WSL_INSTALL=1
  fi
fi
