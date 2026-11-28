# Login screen. Run by install.sh, from this folder.
noctalia_add_config
sudo dnf install -y noctalia-greeter

# Copy greeter.toml to where the login screen reads it, owned by its system user
# (-o, -g) and readable by all (-m 644).
sudo install -o greetd -g greetd -m 644 greeter.toml /var/lib/noctalia-greeter/greeter.toml

# Change the one line in greetd's config that names what it starts.
# sed's s|old|new| replaces text; "^command = .*" is the whole line starting with "command = ".
sudo sed -i 's|^command = .*|command = "/usr/bin/noctalia-greeter-session -- --session Niri"|' /etc/greetd/config.toml
./sync_palette
sudo noctalia-greeter passwordless-sync enable "$USER"
sudo systemctl disable gdm.service
sudo systemctl enable greetd.service
at_first_login "noctalia msg greeter-sync"
