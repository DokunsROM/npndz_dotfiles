# Qt apps. Run by install.sh, from this folder.
niri_add_config niri.kdl
noctalia_add_template builtin qt
sudo dnf install -y qt6ct
set_value qt6ct Appearance/color_scheme_path "$HOME/.config/qt6ct/colors/noctalia.conf"
set_value qt6ct Appearance/custom_palette true
