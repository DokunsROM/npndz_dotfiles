# The login screen. It reads one settings file, $GREETER_SYSTEM, and cannot
# load a second. So every feature's piece is joined into one file,
# $GREETER_CONFIG, built from empty on each install like every config. When
# every feature has run, finish_greeter copies it there. A copy and not a
# link: the login screen runs as a system user that cannot see the home folder.

# greeter_add_config [file...]
# Adds the feature's greeter.toml, or each file named instead, to the login
# screen's settings. The pieces are joined as they are, so two of them must
# not fill the same table; a joined file that no longer reads as TOML is
# refused.
greeter_add_config() {
    local name file
    local joined
    joined=$(new_config "$GREETER_CONFIG")

    # Tried out on a copy first, so a piece that is refused leaves no trace.
    cp "$joined" "$joined.try" || return

    for name in "${@:-greeter.toml}"; do
        if ! file=$(feature_file "$name"); then
            rm -f "$joined.try"
            return 1
        fi

        printf '# %s\n' "$file" >> "$joined.try"
        cat "$name" >> "$joined.try"
        echo >> "$joined.try"
    done

    if ! python3 -c 'import sys, tomllib; tomllib.load(open(sys.argv[1], "rb"))' "$joined.try" 2>/dev/null; then
        rm -f "$joined.try"
        echo "    $name does not fit the login screen's other settings: is a table filled twice?" >&2
        return 1
    fi

    mv "$joined.try" "$joined"
}

# finish_greeter: copies the joined settings to where the login screen reads
# them. Called once, after the last feature.
finish_greeter() {
    local joined
    joined=$(new_config "$GREETER_CONFIG")

    # No feature gave it settings: the login screen is not part of this
    # install, and its file is not ours to write.
    if [ ! -s "$joined" ]; then
        return 0
    fi

    sudo install -o greetd -g greetd -m 644 "$joined" "$GREETER_SYSTEM"
}
