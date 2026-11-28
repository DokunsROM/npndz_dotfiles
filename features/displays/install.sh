# niri refuses a config that includes a missing file, so the file is put in
# place, empty, before the include that loads it. A saved one is left as it is.
touch "$STATE/niri/displays.kdl"
noctalia_add_plugin raycursive/niri-displays
niri_add_config
