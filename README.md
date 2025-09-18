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

### Quick Install

```bash
git clone https://github.com/yourusername/fzssh.git
cd fzssh
sudo ./install.sh
```

### Manual Installation
```bash
git clone https://github.com/yourusername/fzssh.git
cd fzssh
sudo make install
```

## Uninstallation
```bash
# From the repository directory
sudo ./uninstall.sh

# Or using make
sudo make uninstall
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
- fzf
- jq
