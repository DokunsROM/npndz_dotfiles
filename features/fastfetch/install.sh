# fastfetch greeting. Run by install.sh, from this folder.
bash_add_config
noctalia_add_theme_template community fastfetch
sudo dnf install -y fastfetch

# If fastfetch has no config file, have it write its default one.
# In a terminal that command opens a settings screen and waits; with nothing
# to read from (</dev/null) it writes the default and returns.
[ -e ~/.config/fastfetch/config.jsonc ] || fastfetch --gen-config </dev/null
