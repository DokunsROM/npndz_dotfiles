# Where things live. Every path the installer and the helpers use is named
# here, once. manifest.sh says what gets installed; this says where.
#
# Two things are not here, because they are needed before this file can be
# read: the repo's address and where it is fetched to. Those are at the top of
# install.sh. REPO below has to say the same as the one there.

REPO=~/.local/share/npndz_dotfiles       # the repo; an install never writes into it
STATE=~/.local/state/npndz_dotfiles      # what the installer and our scripts write

# The installer's own files.
RECORD=$STATE/record                     # what it has done to files it does not own
EXTRAS_PICKED=$STATE/extras              # the extras ticked at the last install
FIRST_LOGIN=$STATE/first_login           # commands waiting for the first login
NEXT_STEPS=$STATE/next_steps             # steps left for the user, shown at the end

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

# The files in _CONFIG above. Each is started from empty on every install.
CONFIGS=("$NIRI_CONFIG" "$NOCTALIA_CONFIG" "$KITTY_CONFIG" "$BASH_CONFIG" "$NVIM_CONFIG")

# Programs that cannot import: single values are set in the program's own file.
QT6CT_USER=~/.config/qt6ct/qt6ct.conf
CLAUDE_USER=~/.claude/settings.json
