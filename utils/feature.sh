# What every feature script can rely on: it runs from its own folder, so a
# file of its own is named plainly, and the helpers work out the rest.

# home_as <text> <path>
# Prints a path with the home folder at its start written as <text>. Config
# files must not hold "/home/neil": each program has its own way to write
# "the home folder", and this puts that in. For example:
#   home_as '~' /home/neil/.config/niri/config.kdl       ->  ~/.config/niri/config.kdl
#   home_as '$HOME' /home/neil/.bashrc                   ->  $HOME/.bashrc
home_as() {
    # ${2/#$HOME/$1}: the second argument, with $HOME at its start (#)
    # replaced by the first.
    echo "${2/#$HOME/$1}"
}

# feature_file <file> [home text]
# Prints the full path of one of the calling feature's files, as it goes into
# a config file: with ~ for the home folder, or with the given text instead.
# For example, called from features/kitty/ with "niri.kdl":
#   ~/.local/share/npndz_dotfiles/features/kitty/niri.kdl
# Fails if the feature has no such file.
feature_file() {
    # $PWD is the folder the script runs from; ${PWD##*/} is its last part,
    # which is the feature's name.
    local feature=${PWD##*/}

    if [ ! -e "$1" ]; then
        echo "    $feature has no file named $1" >&2
        return 1
    fi

    # ${2:-~}: the second argument, or ~ if there is none.
    home_as "${2:-~}" "$REPO/features/$feature/$1"
}
