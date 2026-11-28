# Proton VPN. Run by install.sh, from this folder.
noctalia_add_plugin riversyx/noctaproton-vpn

# The folder on Proton's server that holds its repository package for this
# Fedora. $(rpm -E %fedora) is this Fedora's version number.
folder="https://repo.protonvpn.com/fedora-$(rpm -E %fedora)-stable/protonvpn-stable-release"

# Proton gives no fixed address for the package itself. So: read the folder's
# listing (curl), pick out the package names in it (grep -o), sort them by
# version (sort -V), and keep the last, which is the newest (tail -1).
package=$(curl -fsSL "$folder/" | grep -o 'protonvpn-stable-release-[0-9][0-9.-]*\.noarch\.rpm' | sort -V | tail -1)
sudo dnf install -y "$folder/$package"
sudo dnf install -y proton-vpn-cli
tell_user "Proton VPN: sign in from its panel (/p proton)."
