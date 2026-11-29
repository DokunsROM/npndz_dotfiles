# Terra's own install command. The repository is not set up yet, so dnf is given
# its address directly and installs the packages that set it up. Once it is set
# up, dnf refuses the same address a second time, so a repeat run skips this.
rpm -q terra-release >/dev/null || sudo dnf install -y --nogpgcheck --repofrompath "terra,https://repos.fyralabs.com/terra$(rpm -E %fedora)" terra-release terra-gpg-keys
