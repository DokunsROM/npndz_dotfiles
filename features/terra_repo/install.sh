# Terra repository. Run by install.sh, from this folder.

# Terra's own install command. The repository is not set up yet, so dnf is given
# its address directly (--repofrompath) and installs the packages that set it up.
# $(rpm -E %fedora) is this Fedora's version number.
sudo dnf install -y --nogpgcheck --repofrompath "terra,https://repos.fyralabs.com/terra$(rpm -E %fedora)" terra-release terra-gpg-keys
