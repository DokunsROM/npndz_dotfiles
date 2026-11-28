# Terra's own install command. The repository is not set up yet, so dnf is given
# its address directly and installs the packages that set it up.
sudo dnf install -y --nogpgcheck --repofrompath "terra,https://repos.fyralabs.com/terra$(rpm -E %fedora)" terra-release terra-gpg-keys
