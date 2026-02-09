# fzssh - Fuzzy SSH Connection Manager

fzssh is a command-line tool for managing SSH connections using a fuzzy finder (fzf). It allows you to add, remove, edit, and quickly connect to SSH servers with an intuitive interface.

## Features

- Interactive server selection with fzf
- Add, remove, and edit server configurations
- Test SSH connections
- Backup and restore configurations
- Bash completion support
- Manual page documentation

## Installation

### Prerequisites

Before installing fzssh, ensure you have the following dependencies:

**On macOS:**
```bash
brew install fzf jq
```

**On Linux (Debian/Ubuntu):**
```bash
sudo apt update && sudo apt install fzf jq
```

**On Linux (Fedora):**
```bash
sudo dnf install fzf jq
```

**On Linux (Arch):**
```bash
sudo pacman -S fzf jq
```

### Quick Install

**On macOS:**
```bash
# Install dependencies first (if not already installed)
brew install fzf jq

# Clone and install (DO NOT use sudo)
git clone https://github.com/yourusername/fzssh.git
cd fzssh
./install.sh
```

**On Linux:**
```bash
git clone https://github.com/yourusername/fzssh.git
cd fzssh
./install.sh
```

**Important for macOS users:** Do NOT use `sudo` when running the installer. Homebrew does not support running as root. The script will ask for sudo only when needed for system paths.

### Manual Installation
```bash
git clone https://github.com/yourusername/fzssh.git
cd fzssh
make install
```

## Uninstallation
```bash
# From the repository directory
./uninstall.sh

# Or using make
make uninstall
```


### Usage

- **Add a server**
```bash
fzssh --add   # or: fzssh -a
```

- **List all servers**
```bash
fzssh --list  # or: fzssh -l
```

- **Remove a server**
```bash
fzssh --remove  # or: fzssh -r
```

- **Test connection**
```bash
fzssh --test  # or: fzssh -t
```

- **Interactive mode (no arguments)**
```bash
fzssh
```

- **View help**
```bash
fzssh --help  # or: fzssh -h
```

- **View manual**
```bash
man fzssh
```

## Configuration
The configuration file is located at ~/.config/fzssh/config and uses JSON format:
```json
[
  {
    "name": "My Server",
    "tag": "prod",
    "description": "Production server",
    "user": "username",
    "host": "example.com:22"
  }
]
```

## Dependencies
- fzf (fuzzy finder)
- jq (JSON processor)
- bash (shell)

## Platform Support
- ✅ Linux (all major distributions)
- ✅ macOS (with Homebrew recommended)

## Notes for macOS Users
- The installer automatically detects macOS and uses appropriate paths
- Homebrew paths are preferred if Homebrew is installed
- Bash completion is installed to `$(brew --prefix)/etc/bash_completion.d/`
- Man pages work automatically without needing to run `mandb`
