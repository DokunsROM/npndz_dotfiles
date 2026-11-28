# What cannot be done during the install: commands that need the desktop
# running, and steps only the user can do.

# at_first_login <command>
# Queues a command for the first login. Noctalia is not running during the
# install; its "started" hook runs the list once, through
# features/noctalia/first_login, which then removes the list and the hook.
at_first_login() {
    # ($# is how many arguments the helper was given. A command with spaces
    # has to be in quotes, to arrive as one.)
    if [ $# -ne 1 ] || [ -z "$1" ]; then
        echo "    usage: at_first_login \"<command>\"" >&2
        return 1
    fi

    echo "$1" >> "$FIRST_LOGIN"

    # The first command queued also adds the hook that runs the list. If the
    # [hooks] table is already in Noctalia's config, that has been done.
    if ! grep -q '^\[hooks\]$' "$NOCTALIA_CONFIG"; then
        noctalia_list_add hooks started "$(home_as '~' "$REPO")/features/noctalia/first_login"
    fi
}

# tell_user <text>: adds a line to the list of steps shown when the install ends.
tell_user() {
    if [ $# -ne 1 ] || [ -z "$1" ]; then
        echo "    usage: tell_user \"<text>\"" >&2
        return 1
    fi

    echo "- $1" >> "$NEXT_STEPS"
}
