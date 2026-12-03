noctalia_add_config
noctalia_add_plugin noctalia/bitwarden
niri_add_config
curl -fsSL -o /tmp/bw.zip "https://bitwarden.com/download/?app=cli&platform=linux"
unzip -q -o /tmp/bw.zip bw -d ~/.local/bin
chmod +x ~/.local/bin/bw

# The extension goes to Chromium if it is installed, to Firefox otherwise.
if command -v chromium-browser >/dev/null; then
    chromium_add_policy chromium_policy.json
else
    firefox_add_policy firefox_policy.json
fi
tell_user "Bitwarden: set the server address if self-hosted, log in to the plugin (/bw), log in to the extension."
