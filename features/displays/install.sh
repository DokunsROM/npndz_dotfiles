# Displays. Run by install.sh, from this folder.

# Created empty if it is not there; touch leaves an existing file as it is.
touch ~/.local/state/npndz_dotfiles/niri/displays.kdl
noctalia_add_plugin raycursive/niri-displays
niri_add_config
