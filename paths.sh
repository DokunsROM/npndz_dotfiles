# Where things live. Every path the installer and the helpers use is named
# here, once. manifest says what gets installed; this says where.
#
# Two things are not here, because they are needed before this file can be
# read: the repo's address and where it is fetched to. Those are at the top of
# install.sh. REPO below has to say the same as the one there.

# The repo. An install never writes into it.
REPO=~/.local/share/npndz_dotfiles

# What the installer and our scripts write.
STATE=~/.local/state/npndz_dotfiles

# What the installer has done to files it does not own.
RECORD=$STATE/record

# Commands waiting for the first login.
FIRST_LOGIN=$STATE/first_login

# Steps left for the user, and the lines of the feature scripts that failed.
# Both are shown when the install ends, and again in a terminal at the first
# login; the last file is what that terminal last showed.
NEXT_STEPS=$STATE/next_steps
FAILED=$STATE/failed
SHOWN_AT_LOGIN=$STATE/shown_at_login

# One pair per program that can import:
#   _CONFIG  the file we write, which brings in the features' files
#   _USER    the user's own config, which gets the one line that imports it
NIRI_CONFIG=$STATE/niri/config.kdl
NIRI_USER=~/.config/niri/config.kdl

NOCTALIA_CONFIG=$STATE/noctalia/config.toml
NOCTALIA_USER=~/.config/noctalia/config.toml

KITTY_CONFIG=$STATE/kitty/config.conf
KITTY_USER=~/.config/kitty/kitty.conf

BASH_CONFIG=$STATE/bash/config.sh
BASH_USER=~/.bashrc

NVIM_CONFIG=$STATE/nvim/config.lua
NVIM_USER=~/.config/nvim/init.lua

# The login screen cannot import. Its settings are joined into one file of
# ours, and that file is copied to where the login screen reads it at the end.
GREETER_CONFIG=$STATE/greeter/config.toml
GREETER_SYSTEM=/var/lib/noctalia-greeter/greeter.toml

# The browsers read their policies from files under /etc. Each browser's
# entries are built in a file of ours and put into the system's at the end.
FIREFOX_CONFIG=$STATE/firefox/policy.json
FIREFOX_SYSTEM=/etc/firefox/policies/policies.json

CHROMIUM_CONFIG=$STATE/chromium/policy.json
CHROMIUM_SYSTEM=/etc/chromium/policies/managed/npndz.json

# The files named _CONFIG above. Every install rebuilds each of them from empty,
# beside the one in use, and swaps it in at the end: see utils/configs.sh.
CONFIGS=("$NIRI_CONFIG" "$NOCTALIA_CONFIG" "$KITTY_CONFIG" "$BASH_CONFIG" "$NVIM_CONFIG" "$GREETER_CONFIG" "$FIREFOX_CONFIG" "$CHROMIUM_CONFIG")

# Programs that cannot import: single values are set in the program's own file.
QT6CT_USER=~/.config/qt6ct/qt6ct.conf
