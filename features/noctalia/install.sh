# Noctalia. Run by install.sh, from this folder.
noctalia_add_config
noctalia_add_import
niri_add_config
sudo dnf install -y noctalia
mkdir -p ~/.local/state/noctalia
touch ~/.local/state/noctalia/.setup-complete
