# Proton VPN. Run by install.sh, from this folder.
noctalia_add_plugin riversyx/noctaproton-vpn

# Proton gives no fixed address for its repository package. So: read the folder's
# listing (curl), pick out the package names in it (grep -o), sort them by
# version (sort -V), and keep the last, which is the newest (tail -1).
rpm="$(curl -fsSL https://repo.protonvpn.com/fedora-$(rpm -E %fedora)-stable/protonvpn-stable-release/ | grep -o 'protonvpn-stable-release-[0-9][0-9.-]*\.noarch\.rpm' | sort -V | tail -1)"
sudo dnf install -y "https://repo.protonvpn.com/fedora-$(rpm -E %fedora)-stable/protonvpn-stable-release/$rpm"
sudo dnf install -y proton-vpn-cli
tell_user "Proton VPN: sign in from its panel (/p proton)."
