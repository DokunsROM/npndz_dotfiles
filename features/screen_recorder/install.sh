# Screen recorder. Run by install.sh, from this folder.
noctalia_add_config noctalia.toml
noctalia_add_plugin noctalia/screen_recorder
niri_add_config niri.kdl
sudo dnf install -y gpu-screen-recorder
