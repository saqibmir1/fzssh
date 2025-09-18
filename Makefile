PREFIX ?= /usr/local
BINDIR ?= $(PREFIX)/bin
MANDIR ?= $(PREFIX)/share/man/man1
COMPLETIONDIR ?= /etc/bash_completion.d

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