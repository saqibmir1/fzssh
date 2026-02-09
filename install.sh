#!/bin/bash

# fzssh installer script

set -e

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m'

# Detect OS
OS_TYPE="$(uname -s)"

# Default installation paths
PREFIX="${PREFIX:-/usr/local}"
BINDIR="${BINDIR:-$PREFIX/bin}"
MANDIR="${MANDIR:-$PREFIX/share/man/man1}"

# Set completion directory based on OS
if [ "$OS_TYPE" = "Darwin" ]; then
    # macOS - use Homebrew paths if available
    if command -v brew &> /dev/null; then
        BREW_PREFIX="$(brew --prefix)"
        COMPLETIONDIR="${COMPLETIONDIR:-$BREW_PREFIX/etc/bash_completion.d}"
    else
        COMPLETIONDIR="${COMPLETIONDIR:-/usr/local/etc/bash_completion.d}"
    fi
else
    # Linux
    COMPLETIONDIR="${COMPLETIONDIR:-/etc/bash_completion.d}"
fi

echo -e "${BLUE}🚀 Installing fzssh...${NC}"
echo

# Check if running as root on macOS with Homebrew
if [ "$OS_TYPE" = "Darwin" ] && [ "$EUID" -eq 0 ] && command -v brew &> /dev/null; then
    echo -e "${RED}❌ Error: Do not run this script with sudo on macOS${NC}"
    echo "Homebrew does not support running as root."
    echo "Please run without sudo: ./install.sh"
    echo "The script will ask for sudo only when needed."
    exit 1
fi

# Check if we're in the right directory
if [ ! -f "./src/fzssh" ]; then
    echo -e "${RED}❌ Error: fzssh script not found in src directory${NC}"
    echo "Please run this script from the fzssh repository directory"
    exit 1
fi

# Check dependencies
echo -e "${YELLOW}📦 Checking dependencies...${NC}"

check_and_install_dep() {
    local dep=$1
    local install_cmd=$2
    local use_sudo=$3
    
    if ! command -v "$dep" &> /dev/null; then
        echo "Installing $dep..."
        if [ "$use_sudo" = "true" ]; then
            eval "sudo $install_cmd"
        else
            eval "$install_cmd"
        fi
        if [ $? -eq 0 ]; then
            echo -e "${GREEN}✅ $dep installed${NC}"
        else
            echo -e "${RED}❌ Failed to install $dep. Please install it manually.${NC}"
            exit 1
        fi
    else
        echo -e "${GREEN}✅ $dep already installed${NC}"
    fi
}

# Check and install fzf and jq
if command -v brew &> /dev/null; then
    # macOS with Homebrew - NO sudo
    check_and_install_dep "fzf" "brew install fzf" "false"
    check_and_install_dep "jq" "brew install jq" "false"
elif command -v apt &> /dev/null; then
    # Debian/Ubuntu - needs sudo
    check_and_install_dep "fzf" "apt update && apt install -y fzf" "true"
    check_and_install_dep "jq" "apt update && apt install -y jq" "true"
elif command -v yum &> /dev/null; then
    # RHEL/CentOS - needs sudo
    check_and_install_dep "fzf" "yum install -y fzf" "true"
    check_and_install_dep "jq" "yum install -y jq" "true"
elif command -v dnf &> /dev/null; then
    # Fedora - needs sudo
    check_and_install_dep "fzf" "dnf install -y fzf" "true"
    check_and_install_dep "jq" "dnf install -y jq" "true"
elif command -v pacman &> /dev/null; then
    # Arch - needs sudo
    check_and_install_dep "fzf" "pacman -S --noconfirm fzf" "true"
    check_and_install_dep "jq" "pacman -S --noconfirm jq" "true"
else
    echo -e "${YELLOW}⚠️  Cannot automatically install dependencies.${NC}"
    echo "Please ensure fzf and jq are installed manually."
    
    if ! command -v fzf &> /dev/null; then
        echo -e "${RED}❌ fzf not found${NC}"
        exit 1
    fi
    
    if ! command -v jq &> /dev/null; then
        echo -e "${RED}❌ jq not found${NC}"
        exit 1
    fi
fi

# Install the script and documentation
echo -e "${YELLOW}📂 Installing fzssh...${NC}"

# Create directories if they don't exist
if [ "$OS_TYPE" = "Darwin" ]; then
    # macOS - don't use sudo for user-writable paths
    mkdir -p "$BINDIR" 2>/dev/null || sudo mkdir -p "$BINDIR"
    mkdir -p "$MANDIR" 2>/dev/null || sudo mkdir -p "$MANDIR"
    mkdir -p "$COMPLETIONDIR" 2>/dev/null || sudo mkdir -p "$COMPLETIONDIR"
else
    # Linux - use sudo
    sudo mkdir -p "$BINDIR"
    sudo mkdir -p "$MANDIR"
    sudo mkdir -p "$COMPLETIONDIR"
fi

# Install main script
if [ -w "$BINDIR" ]; then
    install -m 755 ./src/fzssh "$BINDIR/fzssh"
else
    sudo install -m 755 ./src/fzssh "$BINDIR/fzssh"
fi

# Install man page
if [ -w "$MANDIR" ]; then
    install -m 644 ./man/fzssh.1 "$MANDIR/fzssh.1"
else
    sudo install -m 644 ./man/fzssh.1 "$MANDIR/fzssh.1"
fi

# Install bash completion
if [ -w "$COMPLETIONDIR" ]; then
    install -m 644 ./etc/bash_completion.d/fzssh "$COMPLETIONDIR/fzssh"
else
    sudo install -m 644 ./etc/bash_completion.d/fzssh "$COMPLETIONDIR/fzssh"
fi

# Create config directory
mkdir -p "$HOME/.config/fzssh"
if [ ! -f "$HOME/.config/fzssh/config" ]; then
    echo "[]" > "$HOME/.config/fzssh/config"
    echo -e "${GREEN}✅ Created config file: $HOME/.config/fzssh/config${NC}"
else
    echo -e "${GREEN}✅ Config file already exists: $HOME/.config/fzssh/config${NC}"
fi

# Update man database
if [ "$OS_TYPE" = "Darwin" ]; then
    # macOS doesn't use mandb, man pages are indexed automatically
    echo -e "${GREEN}✅ Man page installed${NC}"
else
    # Linux - update man database
    if command -v mandb &> /dev/null; then
        sudo mandb 2>/dev/null || true
    fi
fi

# Source completion in current shell if possible
if [ -f "$COMPLETIONDIR/fzssh" ]; then
    source "$COMPLETIONDIR/fzssh" 2>/dev/null || true
fi

echo -e "${GREEN}✅ fzssh installed successfully${NC}"

# Verify installation
echo -e "${YELLOW}🔍 Verifying installation...${NC}"

if command -v fzssh &> /dev/null; then
    echo -e "${GREEN}✅ fzssh is ready to use!${NC}"
else
    echo -e "${RED}❌ fzssh not found in PATH${NC}"
    echo "You may need to add $BINDIR to your PATH or restart your terminal."
fi

echo
echo -e "${BLUE}🎉 Installation complete!${NC}"
echo
echo -e "${YELLOW}Quick start:${NC}"
echo "  fzssh --add     Add your first server"
echo "  fzssh --help    Show help"
echo "  fzssh           Start interactive mode"
echo "  man fzssh       View manual page"
echo
if [ "$OS_TYPE" = "Darwin" ]; then
    echo -e "${YELLOW}Note for macOS users:${NC}"
    echo "  Bash completion is installed at: $COMPLETIONDIR/fzssh"
    echo "  For bash: Add to ~/.bash_profile:"
    echo "    [ -f $COMPLETIONDIR/fzssh ] && source $COMPLETIONDIR/fzssh"
    echo "  For zsh: Completions work automatically if you have bash completion enabled"
    echo
fi