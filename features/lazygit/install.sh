# lazygit. Run by install.sh, from this folder.

# The file delta reads its colours from. Created empty if it is not there;
# Noctalia fills it in at first login, from the template declared below.
mkdir -p ~/.local/state/npndz_dotfiles/lazygit
touch ~/.local/state/npndz_dotfiles/lazygit/delta_colors.gitconfig
mkdir -p ~/.config/lazygit

# lazygit will not start if a config file it is told to read is missing,
# so the user's own file is created, empty, if it is not there.
touch ~/.config/lazygit/config.yml
lazygit_add_config
noctalia_add_custom_theme_template delta_colors_template.gitconfig ~/.local/state/npndz_dotfiles/lazygit/delta_colors.gitconfig
sudo dnf install -y lazygit git-delta
