# Install the theme as a local Typst package by symlinking this checkout, and
# build the demos in examples/ (which import the installed package).

VERSION  := $(shell sed -n 's/^version = "\(.*\)"/\1/p' typst.toml)
PACKAGES ?= $(or $(XDG_DATA_HOME),$(HOME)/.local/share)/typst/packages/local
TARGET   := $(PACKAGES)/moles/$(VERSION)

EXAMPLES := $(patsubst %.typ,%.pdf,$(wildcard examples/*.typ))
SOURCES  := $(wildcard *.typ themes/*.tmTheme)

.PHONY: install uninstall examples clean

install:
	mkdir -p "$(dir $(TARGET))"
	ln -sfn "$(CURDIR)" "$(TARGET)"
	@echo 'Installed: #import "@local/moles:$(VERSION)": *'

uninstall:
	rm -f "$(TARGET)"

examples: $(EXAMPLES)

examples/%.pdf: examples/%.typ $(SOURCES)
	typst compile --input build-time=$(shell date +%Y%m%d%H%M%S) $< $@

clean:
	rm -f $(EXAMPLES)
