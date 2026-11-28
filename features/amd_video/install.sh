# Stop here unless this machine has an AMD graphics card. Each card's maker is
# a number in /sys/class/drm/card*/device/vendor, and 0x1002 is AMD's.
grep -qx 0x1002 /sys/class/drm/card*/device/vendor || exit 0
sudo dnf install -y "https://download1.rpmfusion.org/free/fedora/rpmfusion-free-release-$(rpm -E %fedora).noarch.rpm"
sudo dnf install -y mesa-va-drivers-freeworld
rpm -q mesa-vulkan-drivers-freeworld >/dev/null || sudo dnf swap -y mesa-vulkan-drivers mesa-vulkan-drivers-freeworld
