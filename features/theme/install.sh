# Palette. Run by install.sh, from this folder.
mkdir -p ~/.config/noctalia/palettes

# Link, not copy: Noctalia reads the palette straight from the repo.
ln -sf ~/.local/share/npndz_dotfiles/features/theme/Ayu_Mirage.json ~/.config/noctalia/palettes/
noctalia_add_config
at_first_login "noctalia msg templates-apply"
