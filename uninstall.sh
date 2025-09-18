#!/bin/bash

# fzssh uninstaller script

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Default installation paths
PREFIX="${PREFIX:-/usr/local}"
BINDIR="${BINDIR:-$PREFIX/bin}"
MANDIR="${MANDIR:-$PREFIX/share/man/man1}"
COMPLETIONDIR="${COMPLETIONDIR:-/etc/bash_completion.d}"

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
    sudo rm -f "$BINDIR/fzssh"
    echo -e "${GREEN}✅ Removed $BINDIR/fzssh${NC}"
else
    echo -e "${YELLOW}⚠️  $BINDIR/fzssh not found${NC}"
fi

if [ -f "$MANDIR/fzssh.1" ]; then
    sudo rm -f "$MANDIR/fzssh.1"
    echo -e "${GREEN}✅ Removed $MANDIR/fzssh.1${NC}"
else
    echo -e "${YELLOW}⚠️  $MANDIR/fzssh.1 not found${NC}"
fi

if [ -f "$COMPLETIONDIR/fzssh" ]; then
    sudo rm -f "$COMPLETIONDIR/fzssh"
    echo -e "${GREEN}✅ Removed $COMPLETIONDIR/fzssh${NC}"
else
    echo -e "${YELLOW}⚠️  $COMPLETIONDIR/fzssh not found${NC}"
fi

# Update man database
if command -v mandb &> /dev/null; then
    sudo mandb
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