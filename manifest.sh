# What the setup installs. Each name is a folder in features/.

# Every machine gets these, in this order.
BASE=(
    terra_repo
    font
    niri
    noctalia
    theme
    login_screen
    displays
    screenshots
    default_apps
    screen_recorder
    keybind_cheatsheet
    colour_picker
    gtk_apps
    qt_apps
    kitty
    shell
    fastfetch
    btop
    node
    neovim
    lazygit
    firefox
    amd_video
    update_downloads
    keyring_unlock
)

# Offered in a checklist: "folder|label|what the checklist says about it".
EXTRAS=(
    "chromium|Chromium|Installs it and makes it the default browser"
    "bitwarden|Bitwarden|Password manager in the launcher and the browser"
    "protonvpn|Proton VPN|Proton's command-line client and a VPN panel"
    "tailscale|Tailscale|Tailscale and a panel for peers and exit nodes"
    "claude_code|Claude Code|Anthropic's coding agent, themed, with a Neovim split"
)
