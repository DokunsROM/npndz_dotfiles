# niri refuses a config that includes a missing file, so the file is put in
# place, empty, before the include that loads it.
touch "$STATE/niri/background.kdl"
niri_add_config
niri_add_config niri_background.kdl
niri_add_import
noctalia_add_theme_template builtin niri
noctalia_add_custom_theme_template niri_background_template.kdl "$STATE/niri/background.kdl"
sudo dnf install -y --setopt=install_weak_deps=False niri
sudo dnf install -y playerctl
