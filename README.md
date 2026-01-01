# Dotfiles

Personal configuration files for WezTerm, shell, and development tools.

## Contents

- `wezterm/` - WezTerm terminal emulator configuration
- `shell/` - Shell configurations (starship prompt, etc.)

## WezTerm Setup

### Windows Installation
1. Copy `wezterm/wezterm.lua` to `C:\Users\<username>\.wezterm.lua`
2. Install [JetBrainsMono Nerd Font](https://www.nerdfonts.com/font-downloads)
3. Restart WezTerm

### Features
- WSL Ubuntu-24.04 as default domain
- 4 project tabs with color coding (Contractor, Workshop, Blog, Worklog)
- Plugins: tabline, resurrect (session persistence), workspace switcher
- Leader key: `Ctrl+Space` for tmux-style commands
- Vim-style copy mode and quick select

### Key Bindings

| Shortcut | Action |
|----------|--------|
| `Alt+1-9` | Switch to tab |
| `Alt+Arrow` or `Alt+hjkl` | Navigate panes |
| `Ctrl+Space, s` | Save session |
| `Ctrl+Space, r` | Restore session |
| `Ctrl+Space, w` | Switch workspace |
| `Ctrl+Space, [` | Enter copy mode |
| `Ctrl+Space, f` | Quick select |
| `Ctrl+Space, z` | Toggle pane zoom |

## Shell Setup (WSL/Linux)

### Dependencies
```bash
sudo apt install zoxide fzf
curl -sS https://starship.rs/install.sh | sh
```

### Configuration
- Copy `shell/starship.toml` to `~/.config/starship.toml`
- Add to `~/.bashrc`:
```bash
eval "$(zoxide init bash)"
alias cd='z'
[ -f /usr/share/doc/fzf/examples/key-bindings.bash ] && source /usr/share/doc/fzf/examples/key-bindings.bash
eval "$(starship init bash)"
```

### Shell Features
- **zoxide**: Smarter `cd` that learns your habits
- **fzf**: Fuzzy finder (`Ctrl+R` for history, `Ctrl+T` for files)
- **starship**: Fast, customizable prompt with git info
