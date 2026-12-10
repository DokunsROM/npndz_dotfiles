noctalia_add_theme_template builtin gtk3
noctalia_add_theme_template builtin gtk4
sudo dnf install -y adw-gtk3-theme

# GNOME's clock setting, which GTK apps read, goes where a system's defaults
# go, so a choice the user makes in a settings app is read instead. A link,
# not a copy: it is read from the repo. dconf update rebuilds the database
# GNOME reads from the files in that folder.
sudo ln -sf "$PWD/clock.dconf" /etc/dconf/db/local.d/npndz_clock
sudo dconf update
