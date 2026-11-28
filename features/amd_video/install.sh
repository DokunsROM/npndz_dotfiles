# Hardware video decode. Run by install.sh, from this folder.
grep -qx 0x1002 /sys/class/drm/card*/device/vendor || exit 0
sudo dnf install -y "https://download1.rpmfusion.org/free/fedora/rpmfusion-free-release-$(rpm -E %fedora).noarch.rpm"
sudo dnf install -y mesa-va-drivers-freeworld
rpm -q mesa-vulkan-drivers-freeworld >/dev/null || sudo dnf swap -y mesa-vulkan-drivers mesa-vulkan-drivers-freeworld
