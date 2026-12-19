PACKAGE := bash "$(DOTFILES_DIR)/makefiles/packages.sh"
PACKAGE_TARGETS := mise-sync mise-sync-only-software clean-mise-installs mise-packages mise-install \
                   arch-packages vicinae-package winget-packages
LANGUAGE_TARGETS := node-packages rust-packages ruby-packages go-packages uv-packages

.PHONY: $(PACKAGE_TARGETS) $(LANGUAGE_TARGETS) $(addprefix clean-,$(LANGUAGE_TARGETS)) brew-packages

$(PACKAGE_TARGETS):
	$(PACKAGE) $@

$(LANGUAGE_TARGETS) $(addprefix clean-,$(LANGUAGE_TARGETS)):
	mise exec -- $(PACKAGE) $@

brew-packages:
	brew bundle --file="$(DOTFILES_DIR)/install/Brewfile"
