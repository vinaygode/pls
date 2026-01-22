#!/bin/bash

# pls setup script
# Adds shell integration to .zshrc or .bashrc

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}╔══════════════════════════════════════╗${NC}"
echo -e "${BLUE}║         pls Setup Script             ║${NC}"
echo -e "${BLUE}╚══════════════════════════════════════╝${NC}"
echo

# Detect shell
detect_shell() {
    if [[ -n "$ZSH_VERSION" ]] || [[ "$SHELL" == *"zsh"* ]]; then
        echo "zsh"
    elif [[ -n "$BASH_VERSION" ]] || [[ "$SHELL" == *"bash"* ]]; then
        echo "bash"
    else
        echo "unknown"
    fi
}

DETECTED_SHELL=$(detect_shell)

echo -e "${YELLOW}Detected shell:${NC} $DETECTED_SHELL"
echo

# Prompt for shell if detection is uncertain
if [[ "$DETECTED_SHELL" == "unknown" ]]; then
    echo -e "${YELLOW}Could not detect your shell automatically.${NC}"
    echo "Which shell do you use?"
    echo "  1) zsh"
    echo "  2) bash"
    read -p "Enter choice [1-2]: " shell_choice
    case $shell_choice in
        1) DETECTED_SHELL="zsh" ;;
        2) DETECTED_SHELL="bash" ;;
        *) echo -e "${RED}Invalid choice. Exiting.${NC}"; exit 1 ;;
    esac
fi

# Set config file based on shell
if [[ "$DETECTED_SHELL" == "zsh" ]]; then
    CONFIG_FILE="$HOME/.zshrc"
elif [[ "$DETECTED_SHELL" == "bash" ]]; then
    # Use .bashrc for Linux, .bash_profile for macOS
    if [[ "$(uname)" == "Darwin" ]]; then
        CONFIG_FILE="$HOME/.bash_profile"
        # Also check if .bashrc exists and is sourced
        if [[ -f "$HOME/.bashrc" ]]; then
            CONFIG_FILE="$HOME/.bashrc"
        fi
    else
        CONFIG_FILE="$HOME/.bashrc"
    fi
fi

echo -e "${YELLOW}Config file:${NC} $CONFIG_FILE"
echo

# Check if pls binary is installed
if ! command -v pls &> /dev/null; then
    echo -e "${YELLOW}Warning:${NC} 'pls' binary not found in PATH."
    echo "Make sure to run 'cargo install --path .' first."
    echo
fi

# Check for existing configuration
check_existing_config() {
    if grep -q "# pls shell integration" "$CONFIG_FILE" 2>/dev/null; then
        return 0  # Found
    fi
    return 1  # Not found
}

if check_existing_config; then
    echo -e "${YELLOW}pls configuration already exists in $CONFIG_FILE${NC}"
    read -p "Do you want to replace it? [y/N]: " replace_choice
    if [[ ! "$replace_choice" =~ ^[Yy]$ ]]; then
        echo -e "${GREEN}Setup cancelled. Existing configuration preserved.${NC}"
        exit 0
    fi
    # Remove existing pls configuration
    # Create a temp file without the pls block
    sed '/# pls shell integration/,/# end pls/d' "$CONFIG_FILE" > "$CONFIG_FILE.tmp"
    mv "$CONFIG_FILE.tmp" "$CONFIG_FILE"
    echo -e "${YELLOW}Removed existing pls configuration.${NC}"
fi

# Prompt for API key
echo -e "${BLUE}Groq API Key Setup${NC}"
echo "Get your free API key at: https://console.groq.com/keys"
echo

# Check if GROQ_API_KEY is already set
if [[ -n "$GROQ_API_KEY" ]]; then
    echo -e "${GREEN}GROQ_API_KEY is already set in your environment.${NC}"
    read -p "Do you want to use a different key? [y/N]: " change_key
    if [[ "$change_key" =~ ^[Yy]$ ]]; then
        read -p "Enter your Groq API key: " API_KEY
    else
        API_KEY="$GROQ_API_KEY"
    fi
else
    read -p "Enter your Groq API key (or press Enter to skip): " API_KEY
fi

# Generate shell configuration
generate_zsh_config() {
    local api_key="$1"
    cat << 'ZSHEOF'

# pls shell integration
ZSHEOF
    if [[ -n "$api_key" ]]; then
        echo "export GROQ_API_KEY=\"$api_key\""
    else
        echo "# export GROQ_API_KEY=\"your_key_here\"  # Uncomment and add your key"
    fi
    cat << 'ZSHEOF'

pls() {
    local cmd
    cmd=$(command pls "$@" 2>/dev/null)
    if [[ -n "$cmd" ]]; then
        print -z "$cmd"
    fi
}
# end pls
ZSHEOF
}

generate_bash_config() {
    local api_key="$1"
    cat << 'BASHEOF'

# pls shell integration
BASHEOF
    if [[ -n "$api_key" ]]; then
        echo "export GROQ_API_KEY=\"$api_key\""
    else
        echo "# export GROQ_API_KEY=\"your_key_here\"  # Uncomment and add your key"
    fi
    cat << 'BASHEOF'

pls() {
    local cmd
    cmd=$(command pls "$@" 2>/dev/null)
    if [[ -n "$cmd" ]]; then
        # Add command to history and display it
        history -s "$cmd"
        echo -e "\033[32m$cmd\033[0m"
        echo -e "\033[90m(Press ↑ to load into command line, then Enter to run)\033[0m" >&2
    fi
}

# Optional: Bind Ctrl+G to translate the current line (alternative workflow)
_pls_readline() {
    local cmd
    cmd=$(command pls "$READLINE_LINE" 2>/dev/null)
    if [[ -n "$cmd" ]]; then
        READLINE_LINE="$cmd"
        READLINE_POINT=${#cmd}
    fi
}
bind -x '"\C-g": _pls_readline'
# end pls
BASHEOF
}

# Create config file if it doesn't exist
if [[ ! -f "$CONFIG_FILE" ]]; then
    touch "$CONFIG_FILE"
    echo -e "${YELLOW}Created $CONFIG_FILE${NC}"
fi

# Append configuration to shell config
echo
echo -e "${BLUE}Adding pls configuration to $CONFIG_FILE...${NC}"

if [[ "$DETECTED_SHELL" == "zsh" ]]; then
    generate_zsh_config "$API_KEY" >> "$CONFIG_FILE"
elif [[ "$DETECTED_SHELL" == "bash" ]]; then
    generate_bash_config "$API_KEY" >> "$CONFIG_FILE"
fi

echo
echo -e "${GREEN}╔══════════════════════════════════════╗${NC}"
echo -e "${GREEN}║       Setup Complete!                ║${NC}"
echo -e "${GREEN}╚══════════════════════════════════════╝${NC}"
echo
echo -e "${YELLOW}Next steps:${NC}"
echo
echo "  1. Reload your shell configuration:"
echo -e "     ${BLUE}source $CONFIG_FILE${NC}"
echo
if [[ -z "$API_KEY" ]]; then
    echo "  2. Add your Groq API key to $CONFIG_FILE:"
    echo -e "     ${BLUE}export GROQ_API_KEY=\"your_key_here\"${NC}"
    echo
fi
echo "  3. Try it out:"
echo -e "     ${BLUE}pls list all files${NC}"
echo
echo -e "${GREEN}Enjoy using pls!${NC}"
