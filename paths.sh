# Where things live. Every path the installer and the helpers use is named
# here, once. manifest.sh says what gets installed; this says where.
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

# The extras ticked at the last install.
EXTRAS_PICKED=$STATE/extras

# Commands waiting for the first login.
FIRST_LOGIN=$STATE/first_login

# Steps left for the user, shown when the install ends.
NEXT_STEPS=$STATE/next_steps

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

# The files in _CONFIG above. Every install rebuilds each of them from empty,
# beside the one in use, and swaps it in at the end: see utils/configs.sh.
CONFIGS=("$NIRI_CONFIG" "$NOCTALIA_CONFIG" "$KITTY_CONFIG" "$BASH_CONFIG" "$NVIM_CONFIG")

# Programs that cannot import: single values are set in the program's own file.
QT6CT_USER=~/.config/qt6ct/qt6ct.conf
CLAUDE_USER=~/.claude/settings.json
