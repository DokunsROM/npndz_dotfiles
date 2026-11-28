# What every feature script can rely on: it runs from its own folder, so a
# file of its own is named plainly, and the helpers work out the rest.

# feature_file <file>
# Prints the full path of one of the calling feature's files, written with ~
# for the home folder, as it goes into a config file. For example, called from
# features/kitty/ with "niri.kdl":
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

    echo "~/.local/share/npndz_dotfiles/features/$feature/$1"
}
