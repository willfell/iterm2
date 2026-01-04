#!/bin/bash
#
# iTerm2 Tab Auto-Naming and Coloring - Install Script
# Configures iTerm2 tabs to show git repo name (or directory) with consistent colors
#

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "Installing iTerm2 tab configuration..."

# Check for oh-my-zsh
if [[ ! -d "$HOME/.oh-my-zsh" ]]; then
    echo "Error: oh-my-zsh not found at ~/.oh-my-zsh"
    echo "Please install oh-my-zsh first: https://ohmyz.sh/"
    exit 1
fi

# Check for iTerm2
if [[ ! -d "/Applications/iTerm.app" ]]; then
    echo "Warning: iTerm2 not found in /Applications"
    echo "This configuration only works with iTerm2"
fi

# Create custom directory if it doesn't exist
mkdir -p "$HOME/.oh-my-zsh/custom"

# Copy the tab configuration
echo "Copying iterm2-tabs.zsh..."
cp "$SCRIPT_DIR/iterm2-tabs.zsh" "$HOME/.oh-my-zsh/custom/iterm2-tabs.zsh"

# Check if iterm2 plugin is already in .zshrc
if grep -q "plugins=.*iterm2" "$HOME/.zshrc" 2>/dev/null; then
    echo "iterm2 plugin already enabled in .zshrc"
else
    echo "Adding iterm2 plugin to .zshrc..."
    # Add iterm2 to plugins list
    if grep -q "^plugins=(" "$HOME/.zshrc"; then
        # Insert iterm2 before the closing parenthesis
        sed -i.bak 's/^plugins=(\(.*\))/plugins=(\1 iterm2)/' "$HOME/.zshrc"
        # Clean up double spaces if any
        sed -i '' 's/  / /g' "$HOME/.zshrc"
        rm -f "$HOME/.zshrc.bak"
    else
        echo "Warning: Could not find plugins=() in .zshrc. Please add 'iterm2' to your plugins manually."
    fi
fi

# Check if zstyle for shell integration exists
if grep -q "zstyle.*:omz:plugins:iterm2.*shell-integration" "$HOME/.zshrc" 2>/dev/null; then
    echo "iTerm2 shell integration already configured"
else
    echo "Adding iTerm2 shell integration to .zshrc..."
    # Find the line with source $ZSH/oh-my-zsh.sh and add zstyle before it
    if grep -q 'source.*oh-my-zsh.sh' "$HOME/.zshrc"; then
        sed -i.bak '/source.*oh-my-zsh.sh/i\
# Enable iTerm2 shell integration\
zstyle '"'"':omz:plugins:iterm2'"'"' shell-integration '"'"'yes'"'"'\
' "$HOME/.zshrc"
        rm -f "$HOME/.zshrc.bak"
    else
        echo "Warning: Could not find 'source \$ZSH/oh-my-zsh.sh' in .zshrc"
        echo "Please add this line manually before sourcing oh-my-zsh:"
        echo "  zstyle ':omz:plugins:iterm2' shell-integration 'yes'"
    fi
fi

echo ""
echo "Installation complete!"
echo ""
echo "To activate, either:"
echo "  1. Open a new iTerm2 tab, or"
echo "  2. Run: source ~/.zshrc"
echo ""
echo "Commands available:"
echo "  tab_name \"Name\"  - Set manual tab name"
echo "  tab_reset        - Return to auto-naming"
echo ""
echo "Note: In iTerm2 Settings > Profiles > General, ensure:"
echo "  - 'Applications in terminal may change the title' is checked"
