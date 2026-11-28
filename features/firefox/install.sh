# Firefox. Run by install.sh, from this folder.
niri_add_config niri.kdl
firefox_add_policy policy.json
noctalia_add_template community pywalfox
noctalia firefox-theme install
at_first_login "noctalia firefox-theme update"
