noctalia_add_config
sudo dnf install -y noctalia-greeter

# Stop here if the greeter is not installed. The lines below take GDM out, and
# without the greeter that would leave the machine with no login screen. The
# install that failed is already reported.
rpm -q noctalia-greeter >/dev/null || exit 0
greeter_add_config

# What greetd starts: the Noctalia greeter, with niri as the session.
sudo sed -i 's|^command = .*|command = "/usr/bin/noctalia-greeter-session -- --session Niri"|' /etc/greetd/config.toml
./sync_palette
sudo noctalia-greeter passwordless-sync enable "$USER"
sudo systemctl disable gdm.service
sudo systemctl enable greetd.service
at_first_login "noctalia msg greeter-sync"
