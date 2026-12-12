.PHONY: check fmt rebuild build build-wsl hardware update clean dotfile setup

FLAKE ?= .
SOURCE_FLAKE ?= path:$(abspath $(FLAKE))
HOST ?= loqe

check:
	@nix flake check --no-build "$(SOURCE_FLAKE)"
	@nix fmt -- --ci --excludes 'hosts/*/hardware-configuration.nix'

fmt:
	@nix fmt -- --excludes 'hosts/*/hardware-configuration.nix'

rebuild:
	@sudo nixos-rebuild switch --flake "$(SOURCE_FLAKE)#$(HOST)"

build:
	@nix build "$(SOURCE_FLAKE)#nixosConfigurations.$(HOST).config.system.build.toplevel" --extra-experimental-features nix-command --extra-experimental-features flakes

build-wsl:
	@nix build "$(SOURCE_FLAKE)#nixosConfigurations.wsl.config.system.build.toplevel"

hardware:
	@test ! -L "hosts/$(HOST)/hardware-configuration.nix" || { echo "Refusing to replace a symlinked hardware configuration."; exit 1; }
	@tmp=$$(mktemp "hosts/$(HOST)/.hardware-configuration.XXXXXX") || exit 1; \
	trap 'rm -f "$$tmp"' EXIT; \
	sudo nixos-generate-config --show-hardware-config > "$$tmp" && \
	chmod 644 "$$tmp" && \
	mv "$$tmp" "hosts/$(HOST)/hardware-configuration.nix"
	@echo "Regenerated hosts/$(HOST)/hardware-configuration.nix for THIS machine."

# Nix asks GitHub's API for each input's latest commit; unauthenticated that's
# 60 requests/hour per IP, which one update of ~30 inputs can exhaust. Use the
# gh login's token for this command only (passed via NIX_CONFIG, never stored).
update:
	@token=$$(gh auth token 2>/dev/null || true); \
	NIX_CONFIG="$${token:+access-tokens = github.com=$$token}" nix flake update --flake "$(FLAKE)"

clean:
	@nix-collect-garbage -d
	@sudo nix-collect-garbage --delete-older-than 1d
	@sudo nix-collect-garbage -d

dotfile:
	@cp -r ./dotfiles/i3 ./dotfiles/i3status ./dotfiles/rofi $$HOME/.config/

setup: hardware rebuild dotfile
