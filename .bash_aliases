# ~/.bash_aliases

# Navigation
alias ..='cd ..'
alias ...='cd ../..'

# Git shortcuts
alias g='git'
alias gs='git status'
alias ga='git add'
alias gc='git commit'
alias gco='git checkout'
alias gd='git diff'
alias gl='git log --oneline --graph --decorate -20'
alias gp='git push'
alias gpl='git pull'

# Emacs
alias e='emacs -nw'          # terminal mode
alias eg='emacs &'           # GUI (when available)

# Python / uv
alias py='uv run python'
alias uvs='uv sync'
alias uvr='uv run'

# Misc
alias cls='clear'
alias h='history'
alias j='jobs -l'
if [ "$(uname -s)" = "Darwin" ]; then
    alias ports='netstat -an | grep LISTEN'
else
    alias ports='ss -tulanp 2>/dev/null || netstat -tulanp'
fi
alias myip='curl -fsSL https://ifconfig.me'
