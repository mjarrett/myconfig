#!/usr/bin/env bash
set -uo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# ── Helpers ──────────────────────────────────────────────────────────────────

log()  { echo "==> $*"; }
ok()   { echo "    [ok] $*"; }
skip() { echo "    [skip] $*"; }
warn() { echo "    [warn] $*"; }

try() {
    local name="$1"; shift
    "$@" || warn "$name failed, continuing"
}

detect_os() {
    case "$(uname -s)" in
        Darwin) echo "macos" ;;
        Linux)
            if [ -f /etc/debian_version ]; then
                echo "debian"
            else
                echo "linux-unknown"
            fi
            ;;
        *) echo "unknown" ;;
    esac
}

command_exists() { command -v "$1" &>/dev/null; }

# ── Package manager bootstrap ────────────────────────────────────────────────

ensure_homebrew() {
    if command_exists brew; then
        skip "Homebrew already installed"
        return
    fi
    log "Installing Homebrew..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    # Add brew to PATH for the rest of this script
    if [ -f /opt/homebrew/bin/brew ]; then
        eval "$(/opt/homebrew/bin/brew shellenv)"
    fi
}

apt_install() {
    sudo apt-get install -y "$@"
}

apt_update() {
    if [ "${_apt_updated:-}" != "1" ]; then
        log "Updating apt package lists..."
        sudo apt-get update -qq
        _apt_updated=1
    fi
}

# ── Tool installers ──────────────────────────────────────────────────────────

install_emacs() {
    if command_exists emacs; then
        skip "emacs already installed ($(emacs --version 2>&1 | head -1))"
        return
    fi
    log "Installing emacs..."
    case "$OS" in
        macos)  brew install emacs ;;
        debian) apt_update && apt_install emacs ;;
        *)      echo "    [warn] Unsupported OS for emacs install, skipping" ;;
    esac
    ok "emacs installed"
}

install_claude_code() {
    if command_exists claude; then
        skip "claude code already installed ($(claude --version 2>&1 | head -1))"
        return
    fi
    log "Installing claude code..."
    curl -fsSL https://claude.ai/install.sh | bash
    ok "claude code installed"
}

install_uv() {
    if command_exists uv; then
        skip "uv already installed ($(uv --version))"
        return
    fi
    log "Installing uv..."
    curl -LsSf https://astral.sh/uv/install.sh | sh
    # Make uv available in current shell
    export PATH="$HOME/.local/bin:$PATH"
    ok "uv installed"
}

install_ohmyzsh() {
    if [ -d "$HOME/.oh-my-zsh" ]; then
        skip "oh-my-zsh already installed"
        return
    fi
    if ! command_exists zsh; then
        log "Installing zsh..."
        case "$OS" in
            macos)  brew install zsh ;;
            debian) apt_update && apt_install zsh ;;
        esac
    fi
    log "Installing oh-my-zsh..."
    # Unattended install — don't switch shell or start new shell
    RUNZSH=no CHSH=no sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
    ok "oh-my-zsh installed"
}

install_duckdb() {
    if command_exists duckdb; then
        skip "duckdb already installed ($(duckdb --version))"
        return
    fi
    log "Installing duckdb CLI..."
    case "$OS" in
        macos)
            brew install duckdb
            ;;
        debian)
            apt_update && apt_install unzip
            local tmp
            tmp="$(mktemp -d)"
            local arch
            arch="$(uname -m)"
            case "$arch" in
                x86_64)  arch="amd64" ;;
                aarch64) arch="aarch64" ;;
                *)        echo "    [warn] Unsupported arch $arch for duckdb, skipping"; return ;;
            esac
            local version
            version="$(curl -fsSL https://api.github.com/repos/duckdb/duckdb/releases/latest | grep '"tag_name"' | cut -d'"' -f4)"
            curl -fsSL "https://github.com/duckdb/duckdb/releases/download/${version}/duckdb_cli-linux-${arch}.zip" \
                -o "$tmp/duckdb.zip"
            unzip -q "$tmp/duckdb.zip" -d "$tmp"
            mkdir -p "$HOME/.local/bin"
            mv "$tmp/duckdb" "$HOME/.local/bin/duckdb"
            chmod +x "$HOME/.local/bin/duckdb"
            rm -rf "$tmp"
            ;;
        *)
            echo "    [warn] Unsupported OS for duckdb install, skipping"
            return
            ;;
    esac
    ok "duckdb installed"
}

install_git() {
    if command_exists git; then
        skip "git already installed ($(git --version))"
        return
    fi
    log "Installing git..."
    case "$OS" in
        macos)  brew install git ;;
        debian) apt_update && apt_install git ;;
        *)      echo "    [warn] Unsupported OS for git install, skipping" ;;
    esac
    ok "git installed"
}

install_tmux() {
    if command_exists tmux; then
        skip "tmux already installed ($(tmux -V))"
        return
    fi
    log "Installing tmux..."
    case "$OS" in
        macos)  brew install tmux ;;
        debian) apt_update && apt_install tmux ;;
        *)      echo "    [warn] Unsupported OS for tmux install, skipping" ;;
    esac
    ok "tmux installed"
}

install_jq() {
    if command_exists jq; then
        skip "jq already installed ($(jq --version))"
        return
    fi
    log "Installing jq..."
    case "$OS" in
        macos)  brew install jq ;;
        debian) apt_update && apt_install jq ;;
        *)      echo "    [warn] Unsupported OS for jq install, skipping" ;;
    esac
    ok "jq installed"
}

install_ripgrep() {
    if command_exists rg; then
        skip "ripgrep already installed ($(rg --version | head -1))"
        return
    fi
    log "Installing ripgrep..."
    case "$OS" in
        macos)  brew install ripgrep ;;
        debian) apt_update && apt_install ripgrep ;;
        *)      echo "    [warn] Unsupported OS for ripgrep install, skipping" ;;
    esac
    ok "ripgrep installed"
}

install_htop() {
    if command_exists htop; then
        skip "htop already installed"
        return
    fi
    log "Installing htop..."
    case "$OS" in
        macos)  brew install htop ;;
        debian) apt_update && apt_install htop ;;
        *)      echo "    [warn] Unsupported OS for htop install, skipping" ;;
    esac
    ok "htop installed"
}

configure_git_identity() {
    if ! command_exists git; then
        skip "git not installed, skipping identity config"
        return
    fi
    local local_cfg="$HOME/.gitconfig.local"
    local current_name current_email
    current_name="$(git config --file "$local_cfg" user.name 2>/dev/null || true)"
    current_email="$(git config --file "$local_cfg" user.email 2>/dev/null || true)"

    if [ -n "$current_name" ] && [ -n "$current_email" ]; then
        skip "git identity already set ($current_name <$current_email>)"
        return
    fi

    log "Configuring git identity (writing to ~/.gitconfig.local)..."
    if [ -z "$current_name" ]; then
        read -rp "    Git name:  " git_name
        git config --file "$local_cfg" user.name "$git_name"
    fi
    if [ -z "$current_email" ]; then
        read -rp "    Git email: " git_email
        git config --file "$local_cfg" user.email "$git_email"
    fi
    ok "git identity configured"
}

install_git_prompt() {
    if [ -f "$HOME/.git-prompt.sh" ]; then
        skip "git-prompt.sh already present"
        return
    fi
    log "Downloading git-prompt.sh..."
    curl -fsSL \
        https://raw.githubusercontent.com/git/git/master/contrib/completion/git-prompt.sh \
        -o "$HOME/.git-prompt.sh"
    ok "git-prompt.sh installed"
}

# ── Dotfile linking ───────────────────────────────────────────────────────────

link_dotfile() {
    local src="$REPO_DIR/$1"
    local dst="$HOME/$1"

    if [ ! -f "$src" ]; then
        echo "    [warn] $src not found, skipping"
        return
    fi

    if [ -L "$dst" ] && [ "$(readlink "$dst")" = "$src" ]; then
        skip "$1 already symlinked"
        return
    fi

    if [ -f "$dst" ] && [ ! -L "$dst" ]; then
        local backup="${dst}.bak.$(date +%Y%m%d%H%M%S)"
        echo "    [backup] $dst -> $backup"
        mv "$dst" "$backup"
    fi

    ln -sf "$src" "$dst"
    ok "linked $1"
}

# ── Main ─────────────────────────────────────────────────────────────────────

OS="$(detect_os)"
log "Detected OS: $OS"

log "Linking dotfiles..."
link_dotfile .bashrc
link_dotfile .zshrc
link_dotfile .gitconfig
link_dotfile .bash_aliases
link_dotfile .bash_functions

configure_git_identity

if [ "$OS" = "macos" ]; then
    ensure_homebrew
fi

try git          install_git
try emacs        install_emacs
try uv           install_uv
try claude-code  install_claude_code
try duckdb     install_duckdb
try tmux       install_tmux
try jq         install_jq
try ripgrep    install_ripgrep
try htop       install_htop
try oh-my-zsh  install_ohmyzsh
try git-prompt install_git_prompt

log "Done. Open a new shell to pick up the changes."
