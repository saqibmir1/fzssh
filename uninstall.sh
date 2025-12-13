#!/bin/bash

# fzssh uninstaller script

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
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

echo -e "${YELLOW}🗑️  Uninstalling fzssh...${NC}"

# Confirm uninstallation
read -p "Are you sure you want to uninstall fzssh? (y/N): " confirm
if [[ ! "$confirm" =~ ^[Yy]$ ]]; then
    echo -e "${GREEN}✅ Uninstallation cancelled${NC}"
    exit 0
fi

# Remove installed files
echo "Removing installed files..."

if [ -f "$BINDIR/fzssh" ]; then
    if [ -w "$BINDIR/fzssh" ]; then
        rm -f "$BINDIR/fzssh"
    else
        sudo rm -f "$BINDIR/fzssh"
    fi
    echo -e "${GREEN}✅ Removed $BINDIR/fzssh${NC}"
else
    echo -e "${YELLOW}⚠️  $BINDIR/fzssh not found${NC}"
fi

if [ -f "$MANDIR/fzssh.1" ]; then
    if [ -w "$MANDIR/fzssh.1" ]; then
        rm -f "$MANDIR/fzssh.1"
    else
        sudo rm -f "$MANDIR/fzssh.1"
    fi
    echo -e "${GREEN}✅ Removed $MANDIR/fzssh.1${NC}"
else
    echo -e "${YELLOW}⚠️  $MANDIR/fzssh.1 not found${NC}"
fi

if [ -f "$COMPLETIONDIR/fzssh" ]; then
    if [ -w "$COMPLETIONDIR/fzssh" ]; then
        rm -f "$COMPLETIONDIR/fzssh"
    else
        sudo rm -f "$COMPLETIONDIR/fzssh"
    fi
    echo -e "${GREEN}✅ Removed $COMPLETIONDIR/fzssh${NC}"
else
    echo -e "${YELLOW}⚠️  $COMPLETIONDIR/fzssh not found${NC}"
fi

# Update man db
if [ "$OS_TYPE" = "Darwin" ]; then
    # macOS doesn't use mandb
    :
else
    # Linux - update man database
    if command -v mandb &> /dev/null; then
        sudo mandb 2>/dev/null || true
    fi
fi

# Ask about config removal
read -p "Do you want to remove the configuration file at ~/.config/fzssh/config? (y/N): " remove_config
if [[ "$remove_config" =~ ^[Yy]$ ]]; then
    if [ -f "$HOME/.config/fzssh/config" ]; then
        rm -f "$HOME/.config/fzssh/config"
        echo -e "${GREEN}✅ Removed config file${NC}"
        
        # Remove directory if empty
        if [ -z "$(ls -A "$HOME/.config/fzssh")" ]; then
            rmdir "$HOME/.config/fzssh"
        fi
    else
        echo -e "${YELLOW}⚠️  Config file not found${NC}"
    fi
fi

echo -e "${GREEN}✅ fzssh has been uninstalled successfully${NC}"
