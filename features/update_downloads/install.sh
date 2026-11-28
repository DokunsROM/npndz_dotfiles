# Update downloads. Run by install.sh, from this folder.
sudo dnf install -y dnf5-plugin-automatic
sudo systemctl enable --now dnf5-automatic.timer
