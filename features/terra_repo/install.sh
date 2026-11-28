# Terra repository. Run by install.sh, from this folder.
sudo dnf install -y --nogpgcheck --repofrompath "terra,https://repos.fyralabs.com/terra$(rpm -E %fedora)" terra-release terra-gpg-keys
