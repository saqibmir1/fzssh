PREFIX ?= /usr/local
BINDIR ?= $(PREFIX)/bin
MANDIR ?= $(PREFIX)/share/man/man1

# Detect OS and set completion directory
UNAME_S := $(shell uname -s)
ifeq ($(UNAME_S),Darwin)
    # macOS - use Homebrew path if available
    BREW_PREFIX := $(shell command -v brew >/dev/null 2>&1 && brew --prefix || echo /usr/local)
    COMPLETIONDIR ?= $(BREW_PREFIX)/etc/bash_completion.d
else
    # Linux
    COMPLETIONDIR ?= /etc/bash_completion.d
endif

all:
	@echo "fzssh is a shell script, no compilation needed"
	@echo "Run 'make install' to install"

install:
	@echo "Installing fzssh and dependencies..."
	bash ./install.sh
	@echo "Installation complete"

uninstall:
	@echo "Removing fzssh..."
	rm -f $(DESTDIR)$(BINDIR)/fzssh
	rm -f $(DESTDIR)$(MANDIR)/fzssh.1
	rm -f $(DESTDIR)$(COMPLETIONDIR)/fzssh
	@echo "fzssh has been removed"

.PHONY: all install uninstall