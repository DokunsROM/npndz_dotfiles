# niri. Run by install.sh, from this folder.

# Created empty if it is not there; touch leaves an existing file as it is.
touch ~/.local/state/npndz_dotfiles/niri/background.kdl
niri_add_config
niri_add_config niri_background.kdl
niri_add_import
noctalia_add_theme_template builtin niri
noctalia_add_custom_theme_template niri_background_template.kdl ~/.local/state/npndz_dotfiles/niri/background.kdl
sudo dnf install -y --setopt=install_weak_deps=False niri
sudo dnf install -y playerctl
