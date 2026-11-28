# What every feature script can rely on: it runs from its own folder, so a
# file of its own is named plainly, and the helpers work out the rest.

# home_as <text> <path>
# Prints a path with the home folder at its start written as <text>. A config
# file must not hold "/home/sam", and each program has its own way to write
# "the home folder":
#   home_as '~' /home/sam/.config/niri/config.kdl   ->  ~/.config/niri/config.kdl
#   home_as '$HOME' /home/sam/.bashrc               ->  $HOME/.bashrc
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
    # The feature's folder as the manifest names it, "features/kitty". It is
    # worked out from where the script runs, so a folder can be anywhere in
    # the repo.
    local folder

    if [ "${PWD#"$REPO"/}" != "$PWD" ]; then
        # Run by the installer, the script is in a folder below $REPO, and
        # what follows $REPO in its path is the answer.
        folder=${PWD#"$REPO"/}
    else
        # Anywhere else (a test in a working copy that $REPO is only a link
        # to), compare the two places with their links followed.
        folder=$(realpath --relative-to="$(readlink -f "$REPO")" "$PWD") || return
    fi

    if [ ! -e "$1" ]; then
        echo "    $folder has no file named $1" >&2
        return 1
    fi

    home_as "${2:-~}" "$REPO/$folder/$1"
}
