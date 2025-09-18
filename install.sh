#!/bin/bash

# fzssh installer script

set -e

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m'

# Default installation paths
PREFIX="${PREFIX:-/usr/local}"
BINDIR="${BINDIR:-$PREFIX/bin}"
MANDIR="${MANDIR:-$PREFIX/share/man/man1}"
COMPLETIONDIR="${COMPLETIONDIR:-/etc/bash_completion.d}"

echo -e "${BLUE}🚀 Installing fzssh...${NC}"
echo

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
    
    if ! command -v "$dep" &> /dev/null; then
        echo "Installing $dep..."
        eval "$install_cmd"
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

# Check and install fzf
if command -v apt &> /dev/null; then
    check_and_install_dep "fzf" "sudo apt update && sudo apt install -y fzf"
    check_and_install_dep "jq" "sudo apt update && sudo apt install -y jq"
elif command -v brew &> /dev/null; then
    check_and_install_dep "fzf" "brew install fzf"
    check_and_install_dep "jq" "brew install jq"
elif command -v yum &> /dev/null; then
    check_and_install_dep "fzf" "sudo yum install -y fzf"
    check_and_install_dep "jq" "sudo yum install -y jq"
elif command -v dnf &> /dev/null; then
    check_and_install_dep "fzf" "sudo dnf install -y fzf"
    check_and_install_dep "jq" "sudo dnf install -y jq"
elif command -v pacman &> /dev/null; then
    check_and_install_dep "fzf" "sudo pacman -S --noconfirm fzf"
    check_and_install_dep "jq" "sudo pacman -S --noconfirm jq"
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
sudo mkdir -p "$BINDIR"
sudo mkdir -p "$MANDIR"
sudo mkdir -p "$COMPLETIONDIR"

# Install main script
sudo install -m 755 ./src/fzssh "$BINDIR/fzssh"

# Install man page
sudo install -m 644 ./man/fzssh.1 "$MANDIR/fzssh.1"

# Install bash completion
sudo install -m 644 ./etc/bash_completion.d/fzssh "$COMPLETIONDIR/fzssh"

# Create config directory
mkdir -p "$HOME/.config/fzssh"
if [ ! -f "$HOME/.config/fzssh/config" ]; then
    echo "[]" > "$HOME/.config/fzssh/config"
    echo -e "${GREEN}✅ Created config file: $HOME/.config/fzssh/config${NC}"
else
    echo -e "${GREEN}✅ Config file already exists: $HOME/.config/fzssh/config${NC}"
fi

# Update man database
if command -v mandb &> /dev/null; then
    sudo mandb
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