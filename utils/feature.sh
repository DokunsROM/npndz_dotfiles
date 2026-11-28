# What every feature script can rely on: it runs from its own folder, so a
# file of its own is named plainly, and the helpers work out the rest.

# home_as <text> <path>
# Prints a path with the home folder at its start written as <text>. A config
# file must not hold "/home/neil", and each program has its own way to write
# "the home folder":
#   home_as '~' /home/neil/.config/niri/config.kdl   ->  ~/.config/niri/config.kdl
#   home_as '$HOME' /home/neil/.bashrc               ->  $HOME/.bashrc
home_as() {
    echo "${2/#$HOME/$1}"
}

# feature_file <file> [home text]
# Prints the full path of one of the calling feature's files, as it goes into
# a config file: with ~ for the home folder, or with the given text instead.
# Called from features/kitty/ with "niri.kdl":
#   ~/.local/share/npndz_dotfiles/features/kitty/niri.kdl
# Fails if the feature has no such file.
feature_file() {
    # The feature's name is the last part of the folder its script runs from.
    local feature=${PWD##*/}

    if [ ! -e "$1" ]; then
        echo "    $feature has no file named $1" >&2
        return 1
    fi

    home_as "${2:-~}" "$REPO/features/$feature/$1"
}
