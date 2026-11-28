# kitty. Run by install.sh, from this folder.
kitty_add_config kitty.conf
kitty_add_import
niri_add_config niri.kdl
noctalia_add_template builtin kitty
sudo dnf install -y kitty
