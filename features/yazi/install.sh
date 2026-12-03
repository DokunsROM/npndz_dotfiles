# yazi reads one config folder and cannot import a second, so ours is copied
# in only where there is none yet.
[ -d ~/.config/yazi ] || cp -r config ~/.config/yazi
bash_add_config
niri_add_config
firefox_add_policy
noctalia_add_theme_template community yazi

# The portal backend that opens yazi for "Open" and "Save" dialogs is not in
# Fedora or Terra. This is the repository its own README gives for Fedora.
sudo dnf copr enable -y mo-k12/personal
sudo dnf install -y yazi xdg-desktop-portal-termfilechooser

# The plugins named in ~/.config/yazi/package.toml, at the revisions noted there.
ya pkg install

# resvg draws yazi's previews of SVG files. Fedora has no package for it, so
# the project's own build goes into ~/.local/bin.
mkdir -p ~/.local/bin
curl -fsSL -o /tmp/resvg.tar.gz "https://github.com/linebender/resvg/releases/latest/download/resvg-linux-$(uname -m).tar.gz"
tar -xzf /tmp/resvg.tar.gz -C ~/.local/bin resvg

# Both files go where a system's defaults go, so a file of the user's own
# under ~/.config is read instead. Links, not copies: they are read from the repo.
sudo mkdir -p /etc/xdg-desktop-portal /etc/xdg/xdg-desktop-portal-termfilechooser
sudo ln -sf "$PWD/portals.conf" /etc/xdg-desktop-portal/niri-portals.conf
sudo ln -sf "$PWD/file_chooser.conf" /etc/xdg/xdg-desktop-portal-termfilechooser/config

# "Show in folder" asks whichever program is registered under this name, and a
# registration in the home folder is found before Nautilus's. The file has to
# hold the script's full path, so it is written here and not kept in the repo.
mkdir -p ~/.local/share/dbus-1/services
printf '[D-BUS Service]\nName=org.freedesktop.FileManager1\nExec=%s\n' "$PWD/file_manager_service" > ~/.local/share/dbus-1/services/org.freedesktop.FileManager1.service
set_value qt6ct Appearance/standard_dialogs xdgdesktopportal

# Our launcher for yazi, read instead of the package's: see the file.
mkdir -p ~/.local/share/applications
ln -sf "$PWD/yazi.desktop" ~/.local/share/applications/yazi.desktop

# Folders open in yazi. Set the first time only, so a later choice of the
# user's stays. The record tells whether it was done.
if ! recorded once yazi file_manager; then
    xdg-mime default yazi.desktop inode/directory

    # Noted only if it took, so a failure is tried again at the next install.
    [ "$(xdg-mime query default inode/directory)" = yazi.desktop ] && record_add once yazi file_manager
fi
