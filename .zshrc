# ~/.zshrc

# Path to Oh My Zsh installation
export ZSH="$HOME/.oh-my-zsh"

ZSH_THEME="robbyrussell"

plugins=(git)

source $ZSH/oh-my-zsh.sh

# Use git-prompt.sh for consistent git indicators with bash (* + %)
if [ -f ~/.git-prompt.sh ]; then
    GIT_PS1_SHOWDIRTYSTATE=true
    GIT_PS1_SHOWUNTRACKEDFILES=true
    source ~/.git-prompt.sh
fi

_zsh_build_prompt() {
    local branch git_info=''
    if declare -f __git_ps1 &>/dev/null; then
        branch="$(__git_ps1 '%s')"
        if [ -n "$branch" ]; then
            git_info=" %{$fg[blue]%}git:(%{$fg[red]%}${branch}%{$fg[blue]%})%{$reset_color%}"
        fi
    fi
    PROMPT="%{$fg_bold[green]%}%n@%m%{$reset_color%} %(?:%{$fg_bold[green]%}➜%{$reset_color%} :%{$fg_bold[red]%}➜%{$reset_color%} )%{$fg[cyan]%}%c%{$reset_color%}${git_info} $ "
}

precmd_functions+=(_zsh_build_prompt)

# Shared config
[ -f ~/.bash_aliases ]   && source ~/.bash_aliases
[ -f ~/.bash_functions ] && source ~/.bash_functions

# PATH
export PATH="$HOME/bin:$HOME/.local/bin:$PATH"

# uv environment
[ -f "$HOME/.local/bin/env" ] && . "$HOME/.local/bin/env"
