# Chromium. Run by install.sh, from this folder.
niri_add_config
sudo mkdir -p /etc/chromium/policies/recommended
sudo ln -sf ~/.local/share/npndz_dotfiles/features/chromium/search.json /etc/chromium/policies/recommended/npndz_search.json
noctalia_add_theme_template community chromium-based
sudo dnf install -y chromium
mkdir -p ~/.local/bin

# Noctalia's template looks for a command named "chromium"; Fedora only has "chromium-browser".
ln -sf /usr/bin/chromium-browser ~/.local/bin/chromium

# Make Chromium the default browser, the first time only, so a later choice of
# the user's stays. The record tells whether it was done.
if ! grep -qx "once    chromium  default_browser" ~/.local/state/npndz_dotfiles/record; then
    xdg-settings set default-web-browser chromium-browser.desktop

    # Noted only if it took, so a failure is tried again at the next install.
    [ "$(xdg-settings get default-web-browser)" = chromium-browser.desktop ] && echo "once    chromium  default_browser" >> ~/.local/state/npndz_dotfiles/record
fi
tell_user "Chromium: approve Noctalia's one-time password prompt, which lets it write the colour policy."
