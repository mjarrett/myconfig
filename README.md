# myconfig

Dotfiles and bootstrap script for new servers.

## Usage

```bash
git clone https://github.com/mjarrett/myconfig ~/myconfig
cd ~/myconfig
./install.sh
```

Re-running is safe — all steps are idempotent. Dotfiles are linked first, so they're in place even if a tool installation fails.

## What gets installed

| Tool | macOS | Debian |
|------|-------|--------|
| git | brew | apt |
| emacs | brew | apt |
| uv | installer | installer |
| claude code | installer | installer |
| duckdb | brew | GitHub release |
| tmux | brew | apt |
| jq | brew | apt |
| ripgrep | brew | apt |
| htop | brew | apt |
| oh-my-zsh | installer | installer |
| git-prompt.sh | curl | curl |

## Dotfiles

| File | Purpose |
|------|---------|
| `.bashrc` | Bash config — prompt, history, completions |
| `.bash_aliases` | Aliases for git, emacs, uv, etc. |
| `.bash_functions` | Shell functions (mkcd, extract, etc.) |
| `.zshrc` | Zsh config via oh-my-zsh |
| `.gitconfig` | Git settings, aliases, emacs as editor |

Dotfiles are symlinked from this repo into `~`. Any existing files are backed up as `<file>.bak.<timestamp>`.

## Updating

```bash
cd ~/myconfig && git pull && ./install.sh
```
