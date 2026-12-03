kitty_add_config
kitty_add_import
niri_add_config
noctalia_add_theme_template builtin kitty
sudo dnf install -y kitty xdg-terminal-exec

# An app that asks to run in a terminal leaves the choice of terminal to the
# desktop, which asks xdg-terminal-exec. Its list goes where a system's default
# goes, so a list of the user's own under ~/.config is read instead.
sudo ln -sf "$PWD/xdg_terminals.list" /etc/xdg/xdg-terminals.list
