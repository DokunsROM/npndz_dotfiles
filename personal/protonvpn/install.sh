noctalia_add_plugin riversyx/noctaproton-vpn
folder="https://repo.protonvpn.com/fedora-$(rpm -E %fedora)-stable/protonvpn-stable-release"

# Proton gives no fixed address for its repository package, so read the
# folder's listing and take the highest version.
package=$(curl -fsSL "$folder/" | grep -o 'protonvpn-stable-release-[0-9][0-9.-]*\.noarch\.rpm' | sort -V | tail -1)
sudo dnf install -y "$folder/$package"

# Proton's package starts its service a moment too early on a first install and
# dnf reports that as a failure, although the package is in. So what counts is
# whether the package is installed afterwards.
sudo dnf install -y proton-vpn-cli || rpm -q proton-vpn-cli >/dev/null
tell_user "Proton VPN: sign in from its panel (/p proton)."
