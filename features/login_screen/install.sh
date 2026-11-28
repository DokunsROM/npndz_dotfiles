# Login screen. Run by install.sh, from this folder.
noctalia_add_config noctalia.toml
sudo dnf install -y noctalia-greeter
sudo install -o greetd -g greetd -m 644 greeter.toml /var/lib/noctalia-greeter/greeter.toml
sudo sed -i 's|^command = .*|command = "/usr/bin/noctalia-greeter-session -- --session Niri"|' /etc/greetd/config.toml
./sync_palette
sudo noctalia-greeter passwordless-sync enable "$USER"
sudo systemctl disable gdm.service
sudo systemctl enable greetd.service
at_first_login "noctalia msg greeter-sync"
