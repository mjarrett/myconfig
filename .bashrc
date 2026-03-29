#!/bin/bash

# ~/.bashrc: executed by bash(1) for non-login shells.

# If not running interactively, don't do anything
case $- in
    *i*) ;;
      *) return;;
esac

# History settings
HISTCONTROL=ignoreboth
shopt -s histappend
HISTSIZE=10000
HISTFILESIZE=20000

# Check window size after each command
shopt -s checkwinsize

# Make less more friendly for non-text input files
[ -x /usr/bin/lesspipe ] && eval "$(SHELL=/bin/sh lesspipe)"

# Debian chroot identifier
if [ -z "${debian_chroot:-}" ] && [ -r /etc/debian_chroot ]; then
    debian_chroot=$(cat /etc/debian_chroot)
fi

# Prompt — robbyrussell-style: ➜  dir git:(branch) $
# Arrow turns red on non-zero exit code.

_ps1_status=0
_ps1_precmd() { _ps1_status=$?; }

_ps1_build() {
    local r='\[\e[0m\]'
    local bold_green='\[\e[1;32m\]'
    local bold_red='\[\e[1;31m\]'
    local cyan='\[\e[1;36m\]'
    local blue='\[\e[0;34m\]'
    local red='\[\e[0;31m\]'

    local arrow
    [ "$_ps1_status" -eq 0 ] && arrow="${bold_green}➜${r}" || arrow="${bold_red}➜${r}"

    local git_info=''
    if declare -f __git_ps1 &>/dev/null; then
        local branch
        branch="$(__git_ps1 '%s')"
        if [ -n "$branch" ]; then
            git_info=" ${blue}git:(${red}${branch}${blue})${r}"
        fi
    fi

    # Terminal title
    local title=''
    case "$TERM" in
        xterm*|rxvt*) title='\[\e]0;\u@\h: \w\a\]' ;;
    esac

    PS1="${title}${debian_chroot:+($debian_chroot)}${bold_green}\u@\h${r} ${arrow}  ${cyan}\W${r}${git_info} \$ "
}

if [ -f ~/.git-prompt.sh ]; then
    GIT_PS1_SHOWDIRTYSTATE=true
    GIT_PS1_SHOWUNTRACKEDFILES=true
    . ~/.git-prompt.sh
fi

case "$PROMPT_COMMAND" in
    *_ps1_precmd*) ;;
    *) PROMPT_COMMAND="_ps1_precmd; _ps1_build${PROMPT_COMMAND:+; $PROMPT_COMMAND}" ;;
esac

# Color support for ls/grep
if [ -x /usr/bin/dircolors ]; then
    test -r ~/.dircolors && eval "$(dircolors -b ~/.dircolors)" || eval "$(dircolors -b)"
    alias ls='ls --color=auto'
    alias grep='grep --color=auto'
    alias fgrep='fgrep --color=auto'
    alias egrep='egrep --color=auto'
elif [ "$(uname -s)" = "Darwin" ]; then
    alias ls='ls -G'
    alias grep='grep --color=auto'
fi

# Common aliases
alias ll='ls -alF'
alias la='ls -A'
alias l='ls -CF'

# Load extra config files if present
[ -f ~/.bash_aliases ]   && . ~/.bash_aliases
[ -f ~/.bash_functions ] && . ~/.bash_functions
[ -f ~/.bash_general ]   && . ~/.bash_general

# Bash completion
if ! shopt -oq posix; then
    if [ -f /usr/share/bash-completion/bash_completion ]; then
        . /usr/share/bash-completion/bash_completion
    elif [ -f /etc/bash_completion ]; then
        . /etc/bash_completion
    elif [ -f /opt/homebrew/etc/bash_completion ]; then
        . /opt/homebrew/etc/bash_completion
    fi
fi

# PATH
export PATH="$HOME/bin:$HOME/.local/bin:$PATH"

# uv environment
[ -f "$HOME/.local/bin/env" ] && . "$HOME/.local/bin/env"
