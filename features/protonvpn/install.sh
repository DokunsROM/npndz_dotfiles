noctalia_add_plugin riversyx/noctaproton-vpn
folder="https://repo.protonvpn.com/fedora-$(rpm -E %fedora)-stable/protonvpn-stable-release"

# Proton gives no fixed address for its repository package, so read the
# folder's listing and take the highest version.
package=$(curl -fsSL "$folder/" | grep -o 'protonvpn-stable-release-[0-9][0-9.-]*\.noarch\.rpm' | sort -V | tail -1)
sudo dnf install -y "$folder/$package"
sudo dnf install -y proton-vpn-cli
tell_user "Proton VPN: sign in from its panel (/p proton)."
