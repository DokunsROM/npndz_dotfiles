# fastfetch greeting. Run by install.sh, from this folder.
bash_add_config bash.sh
noctalia_add_template community fastfetch
sudo dnf install -y fastfetch
[ -e ~/.config/fastfetch/config.jsonc ] || fastfetch --gen-config </dev/null
