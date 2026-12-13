# Install the theme as a local Typst package by symlinking this checkout.

VERSION  := $(shell sed -n 's/^version = "\(.*\)"/\1/p' typst.toml)
PACKAGES ?= $(or $(XDG_DATA_HOME),$(HOME)/.local/share)/typst/packages/local
TARGET   := $(PACKAGES)/moles/$(VERSION)

.PHONY: install uninstall

install:
	mkdir -p "$(dir $(TARGET))"
	ln -sfn "$(CURDIR)" "$(TARGET)"
	@echo 'Installed: #import "@local/moles:$(VERSION)": *'

uninstall:
	rm -f "$(TARGET)"
