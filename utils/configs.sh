# The programs' config files, $CONFIGS, over the course of one install.
#
# An install rebuilds each of them from nothing, which is how a feature that
# was removed disappears. But the desktop may be running while it does: niri
# and Noctalia watch their file and reload on every change, and would spend the
# install on a config that is only partly there. So each file is built beside
# the real one, under another name, and takes its place only when every
# feature has run. The helpers write to the new file.

# new_config <config file>
# Prints the name a config file is built under: config.kdl -> config.new.kdl.
# The ending is kept at the end because Neovim, which is started from its new
# file during the install, only reads a file as Lua if its name ends in .lua.
new_config() {
    echo "${1%.*}.new.${1##*.}"
}

# start_configs: starts each program's new config file from empty.
start_configs() {
    local config

    for config in "${CONFIGS[@]}"; do
        mkdir -p "${config%/*}"
        : > "$(new_config "$config")"
    done
}

# finish_configs: puts each new config file in place of the one in use.
finish_configs() {
    local config

    for config in "${CONFIGS[@]}"; do
        mv "$(new_config "$config")" "$config"
    done
}
