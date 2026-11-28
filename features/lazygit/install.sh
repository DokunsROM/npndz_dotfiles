# lazygit. Run by install.sh, from this folder.
mkdir -p ~/.config/lazygit
touch ~/.config/lazygit/config.yml
lazygit_add_config lazygit.yml
sudo dnf install -y lazygit git-delta
