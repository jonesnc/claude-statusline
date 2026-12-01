#~ nj: Claude Statusline Build
#
# The statusline is the Odin build. `make` and `make install` build and
# install Odin. The C build (statusline.c) is LEGACY and DEPRECATED: it is
# no longer developed, lacks current features, and will be removed. Its
# targets carry a `-legacy` suffix on purpose so nobody installs it by
# mistake.

PREFIX   := $(HOME)/.claude
BIN      := statusline

# Odin version (the real one)
ODIN     := odin
OFLAGS   := -o:speed -no-bounds-check -disable-assert -microarch:native
# Distro packages (e.g. Fedora) install the std-lib collections under
# /usr/lib/odin but don't export ODIN_ROOT, so `odin build` can't find
# the 'base' collection. Ask the odin binary itself (`odin root` is
# authoritative); only fall back to probing common paths if that fails.
ODIN_ROOT ?= $(or $(shell $(ODIN) root 2>/dev/null),$(firstword $(wildcard /usr/lib/odin /usr/share/odin $(HOME)/Odin $(HOME)/odin)))
export ODIN_ROOT

# C version: LEGACY / DEPRECATED, will be removed
CC       := cc
CFLAGS   := -O3 -march=native -Wall -Wextra -Wno-unused-parameter -Wno-unused-result
C_BIN    := statusline_c

.PHONY: all clean install install-odin bench odin c-legacy install-c-legacy

all: odin

odin: statusline_odin

statusline_odin: statusline.odin
	$(ODIN) build . $(OFLAGS) -out:$@

# `install` is an alias for `install-odin`. Keep `install-odin`: the
# auto-updater in statusline.odin runs `make install-odin` by name.
install: install-odin

install-odin: statusline_odin
	-mv $(PREFIX)/$(BIN) $(PREFIX)/$(BIN).old
	cp statusline_odin $(PREFIX)/$(BIN)
	-rm -f $(PREFIX)/$(BIN).old
	@echo "$(CURDIR)" > $(PREFIX)/statusline-src
	@echo "Installed Odin version to $(PREFIX)/$(BIN)"

# ---- LEGACY / DEPRECATED: C build, will be removed ----

c-legacy: $(C_BIN)

$(C_BIN): statusline.c
	@echo "WARNING: statusline.c is DEPRECATED and will be removed. Use 'make install'." >&2
	$(CC) $(CFLAGS) -o $@ $<

install-c-legacy: $(C_BIN)
	@echo "WARNING: installing the DEPRECATED C statusline. It lacks current features." >&2
	-mv $(PREFIX)/$(BIN) $(PREFIX)/$(BIN).old
	cp $(C_BIN) $(PREFIX)/$(BIN)
	-rm -f $(PREFIX)/$(BIN).old
	@echo "Installed DEPRECATED C version to $(PREFIX)/$(BIN)"

clean:
	rm -f statusline_odin $(C_BIN) statusline

bench: statusline_odin $(C_BIN)
	@JSON='{"current_dir":"$(PWD)","display_name":"Opus 4.6","total_cost_usd":1.23,"total_lines_added":42,"total_lines_removed":7,"total_duration_ms":120000,"used_percentage":35,"context_window_size":200000}'; \
	echo "=== C (legacy) ==="; \
	echo "$$JSON" | ./$(C_BIN); echo ""; \
	echo "=== Odin ==="; \
	echo "$$JSON" | ./statusline_odin; echo ""
