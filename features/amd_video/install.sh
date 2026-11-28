# Hardware video decode. Run by install.sh, from this folder.

# Stop here unless this machine has an AMD graphics card. Each card's maker is
# a number in /sys/class/drm/card*/device/vendor, and 0x1002 is AMD's.
# (-x: the whole line has to match. "|| exit 0": if grep finds none, end this script.)
grep -qx 0x1002 /sys/class/drm/card*/device/vendor || exit 0

# $(rpm -E %fedora) is this Fedora's version number.
sudo dnf install -y "https://download1.rpmfusion.org/free/fedora/rpmfusion-free-release-$(rpm -E %fedora).noarch.rpm"
sudo dnf install -y mesa-va-drivers-freeworld

# Swap Fedora's Vulkan driver for RPM Fusion's, unless that is done already.
# (rpm -q succeeds when the package is installed; "||" runs the swap only if it fails.)
rpm -q mesa-vulkan-drivers-freeworld >/dev/null || sudo dnf swap -y mesa-vulkan-drivers mesa-vulkan-drivers-freeworld
