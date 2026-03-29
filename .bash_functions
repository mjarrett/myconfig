# ~/.bash_functions

# mkdir + cd in one step
mkcd() {
    mkdir -p "$1" && cd "$1"
}

# Extract any archive
extract() {
    if [ -z "$1" ]; then
        echo "Usage: extract <file>"
        return 1
    fi
    if [ ! -f "$1" ]; then
        echo "'$1' is not a file"
        return 1
    fi
    case "$1" in
        *.tar.bz2)  tar xjf "$1"    ;;
        *.tar.gz)   tar xzf "$1"    ;;
        *.tar.xz)   tar xJf "$1"    ;;
        *.tar)      tar xf  "$1"    ;;
        *.bz2)      bunzip2 "$1"    ;;
        *.gz)       gunzip  "$1"    ;;
        *.zip)      unzip   "$1"    ;;
        *.7z)       7z x    "$1"    ;;
        *)          echo "Unknown archive format: '$1'" ;;
    esac
}

# Show top N memory-consuming processes (default 10)
topmem() {
    if [ "$(uname -s)" = "Darwin" ]; then
        ps aux -m | head -"${1:-11}"
    else
        ps aux --sort=-%mem | head -"${1:-11}"
    fi
}

# Quickly search command history
hgrep() {
    history | grep "$@"
}

# Create a temp directory and cd into it
tmpdir() {
    local dir
    dir="$(mktemp -d)"
    echo "Created $dir"
    cd "$dir"
}
