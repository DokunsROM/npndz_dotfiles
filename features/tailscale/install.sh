# Tailscale. Run by install.sh, from this folder.
noctalia_add_plugin davemhammer/tailscale
sudo dnf install -y tailscale
sudo systemctl enable --now tailscaled
tell_user "Tailscale: sudo tailscale up --operator=$USER"
