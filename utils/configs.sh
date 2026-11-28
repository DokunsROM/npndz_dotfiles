# The programs' config files, $CONFIGS, over the course of one install.
#
# An install rebuilds each of them from nothing, which is how a feature that
# was removed disappears. But the desktop may be running while it does: niri
# and Noctalia watch their file and reload on every change, and would spend the
# install on a config that is only partly there. So each file is built beside
# the real one, under another name, and takes its place only when every
# feature has run. The helpers write to the new file.
#
# On a first install there is no "one in use" yet, but a feature may point a
# program at it before the install ends: the shell feature adds its import to
# ~/.bashrc, and every terminal opened from then on reads it. A file is in
# place before anything is told to load it, so the real one is created, empty,
# when the install starts. An empty file is valid for every program here.

# new_config <config file>
# Prints the name a config file is built under: config.kdl -> config.new.kdl.
# The ending is kept at the end because Neovim, which is started from its new
# file during the install, only reads a file as Lua if its name ends in .lua.
new_config() {
    echo "${1%.*}.new.${1##*.}"
}

# start_configs: starts each program's new config file from empty, and puts an
# empty one in place where there is none in use yet.
start_configs() {
    local config

    for config in "${CONFIGS[@]}"; do
        mkdir -p "${config%/*}"
        : > "$(new_config "$config")"

        if [ ! -e "$config" ]; then
            : > "$config"
        fi
    done
}

# finish_configs: puts each new config file in place of the one in use.
finish_configs() {
    local config

    for config in "${CONFIGS[@]}"; do
        mv "$(new_config "$config")" "$config"
    done
}
