# What cannot be done during the install: commands that need the desktop
# running, and steps only the user can do.

# at_first_login <command>
# Queues a command for the first login. Noctalia is not running during the
# install; its "started" hook runs the list once, through
# features/noctalia/first_login, which then removes the list and the hook.
at_first_login() {
    echo "$1" >> ~/.local/state/npndz_dotfiles/first_login

    # The first command queued also adds the hook that runs the list. If the
    # [hooks] table is already in Noctalia's config, that has been done.
    if ! grep -q '^\[hooks\]$' "$NOCTALIA_CONFIG"; then
        noctalia_list_add hooks started '~/.local/share/npndz_dotfiles/features/noctalia/first_login'
    fi
}

# tell_user <text>: adds a line to the list of steps shown when the install ends.
tell_user() {
    echo "- $1" >> ~/.local/state/npndz_dotfiles/next_steps
}
