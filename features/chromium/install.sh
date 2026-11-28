# Chromium. Run by install.sh, from this folder.
niri_add_config niri.kdl
sudo mkdir -p /etc/chromium/policies/recommended
sudo ln -sf ~/.local/share/npndz_dotfiles/features/chromium/search.json /etc/chromium/policies/recommended/npndz_search.json
noctalia_add_template community chromium-based
sudo dnf install -y chromium
mkdir -p ~/.local/bin
ln -sf /usr/bin/chromium-browser ~/.local/bin/chromium
grep -qx "once    chromium  default_browser" ~/.local/state/npndz_dotfiles/record || { xdg-settings set default-web-browser chromium-browser.desktop; echo "once    chromium  default_browser" >> ~/.local/state/npndz_dotfiles/record; }
tell_user "Chromium: approve Noctalia's one-time password prompt, which lets it write the colour policy."
