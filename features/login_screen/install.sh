noctalia_add_config
sudo dnf install -y noctalia-greeter

# The login screen runs as a system user that cannot see the home folder, so
# this one config is copied to where it can read it.
sudo install -o greetd -g greetd -m 644 greeter.toml /var/lib/noctalia-greeter/greeter.toml

# What greetd starts: the Noctalia greeter, with niri as the session.
sudo sed -i 's|^command = .*|command = "/usr/bin/noctalia-greeter-session -- --session Niri"|' /etc/greetd/config.toml
./sync_palette
sudo noctalia-greeter passwordless-sync enable "$USER"
sudo systemctl disable gdm.service
sudo systemctl enable greetd.service
at_first_login "noctalia msg greeter-sync"
