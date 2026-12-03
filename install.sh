#!/bin/bash
# npndz_dotfiles: takes a stock Fedora Workstation to a niri + Noctalia desktop.
#
# The one command, on a fresh machine:
#   curl -fsSL https://raw.githubusercontent.com/DokunsROM/npndz_dotfiles/main/install.sh | bash
#
# It fetches the repo into ~/.local/share/npndz_dotfiles, shows what it is
# about to do, and waits for a yes. Then it runs the script in every folder
# the manifest lists. Running it again updates.
#
# Three places, each with one owner:
#   ~/.local/share/npndz_dotfiles/   the repo. An install never writes into it.
#   ~/.local/state/npndz_dotfiles/   what this installer and our scripts write.
#   ~/.config/<program>/             yours. Each gets one import line, no more.
#
# Little is decided in this file. What gets installed is listed in manifest,
# one folder per line, and each folder holds a script named install.sh. Where
# things live is in paths.sh.

# The two things needed before there is a repo to read anything from: where to
# fetch it from, and where to. (paths.sh names REPO too, for everything else;
# the two have to agree, and a test checks that they do.)
REPO_URL=https://github.com/DokunsROM/npndz_dotfiles.git
REPO=~/.local/share/npndz_dotfiles

# Everything runs inside main, called on the last line, so a download that is
# cut short cannot run half a script.
main() {

# ------------------------------------------------------------ before starting

if [ "$(id -u)" -eq 0 ]; then
    echo "Run this as your normal user, not root." >&2
    exit 1
fi

if [ "$(. /etc/os-release && echo "$ID")" != fedora ]; then
    echo "This setup is for Fedora only." >&2
    exit 1
fi

if [ ! -r /dev/tty ]; then
    echo "The installer asks questions and needs a terminal." >&2
    exit 1
fi

# ------------------------------------------------------------ fetch the repo

# Is this file the installed copy, $REPO/install.sh? Piped from curl it is not
# a file at all. Run from a working copy it is a file, but a different one. In
# both cases the repo is fetched and its own copy takes over.
this_file=$(readlink -f "${BASH_SOURCE[0]:-}")
installed_copy=$(readlink -f "$REPO/install.sh")

if [ "$this_file" != "$installed_copy" ]; then
    echo "Fetching npndz_dotfiles into $REPO"

    if [ -d "$REPO/.git" ]; then
        # --ff-only: a copy that was changed by hand stops here instead of
        # being merged into something neither side wrote.
        git -C "$REPO" pull --ff-only
    else
        git clone "$REPO_URL" "$REPO"
    fi

    if [ $? -ne 0 ]; then
        echo "Could not fetch the repo." >&2
        exit 1
    fi

    # Hand over to the copy in the repo, reading from the keyboard: this
    # script's own input may be the rest of the piped download.
    exec bash "$REPO/install.sh" </dev/tty
fi

# Same again if the installed copy was started with something other than a
# terminal as its input.
if [ ! -t 0 ]; then
    exec bash "$REPO/install.sh" </dev/tty
fi

cd "$REPO" || exit 1

source paths.sh
for helper_file in utils/*.sh; do
    source "$helper_file"
done

# The folders to install, in the manifest's order. Spaces around a line are
# dropped; empty lines and lines that start with # are left out, so a folder
# can be commented out there.
mapfile -t FEATURES < <(sed -E 's/^[[:space:]]+//; s/[[:space:]]+$//' manifest | grep -v -E '^(#|$)')

cat <<EOT

npndz_dotfiles
--------------
A niri + Noctalia desktop on Fedora.
EOT

printf '\n\033[1mAbout to do\033[0m\n'
echo "    Install packages, write the config files, and set up the login screen."
echo "    Your own config files get one import line each; nothing else in them changes."
echo "    Folders in the manifest: ${#FEATURES[@]}"
echo

# Nothing to read (Ctrl+D, or the terminal went away) is not a yes.
if ! read -r -p "    Proceed? [Y/n] " answer; then
    echo
    echo "    Nothing was changed."
    exit 0
fi

# Enter alone counts as yes.
case "${answer:-y}" in
    y|Y|yes|Yes) ;;
    *)
        echo "    Nothing was changed."
        exit 0
        ;;
esac

mkdir -p "$STATE"

# ------------------------------------------------------------- config files

# Each program's config file is rebuilt from empty, beside the one in use, and
# swapped in after the last feature: see utils/configs.sh.
start_configs

# These three are collected again as the features run.
rm -f "$FIRST_LOGIN" "$NEXT_STEPS" "$FAILED"

# The record is kept from install to install.
touch "$RECORD"

# ----------------------------------------------------------------- features

# The lines that fail are noted in $FAILED, for the summary at the end and for
# the first login. A file, not a variable: each feature runs in a shell of its
# own, which cannot change a variable here. There is no such file when nothing
# failed.

# run_feature <folder>
# Runs the script in one of the manifest's folders, from inside that folder,
# with the helpers loaded.
# A line that fails is reported and noted, and the script carries on: one
# failed download should not leave the rest undone.
run_feature() {
    printf '\n\033[1m==> %s\033[0m\n' "$1"

    # A shell of its own for this feature, so its "cd" and anything else it
    # sets end with it.
    (
        # A line in the manifest that names no folder is reported like any
        # other failure.
        if ! cd "$1"; then
            echo "$1: no such folder; check the manifest" >> "$FAILED"
            exit 1
        fi

        # The trap runs each time a line of the script fails. What it reports
        # is that line as written in the script, found by its number: when a
        # helper fails, bash itself only knows the last command inside the
        # helper, which would tell the reader nothing.
        #
        # Two quirks it works around. The line number has to be taken on the
        # trap's own first line, because bash counts on from there for each
        # further line of the trap. And when a script's last line fails, bash
        # reports the "source" line below as failed too; that one is skipped.
        trap 'line_number=$LINENO
            if [ "$BASH_COMMAND" != "source ./install.sh" ]; then
                failed_line=$(sed -n "${line_number}p" ./install.sh | sed "s/^ *//")
                printf "\033[33m    failed: %s\033[0m\n" "$failed_line" >&2
                echo "$1: $failed_line" >> "$FAILED"
            fi
        ' ERR

        source ./install.sh
    )
}

for feature in "${FEATURES[@]}"; do
    run_feature "$feature"
done

# Files of ours that sit outside the home folder are built like every config
# and put in place now, with sudo. Before the swap: the policies step compares
# what the last install built with what this one did.
if ! finish_policies; then
    echo "a browser's policy file could not be written" >> "$FAILED"
fi

if ! finish_greeter; then
    echo "the login screen's settings could not be written" >> "$FAILED"
fi

finish_configs

# -------------------------------------------------------------------- finish

# show_next_steps
# Says what went wrong, if anything, then prints the steps only the user can
# do, collected from the features as they ran.
show_next_steps() {
    printf '\n\033[1m==> Done\033[0m\n'

    if [ -s "$FAILED" ]; then
        echo "These lines failed. Run the installer again once the cause is fixed:"
        sed 's/^/  - /' "$FAILED"
        echo
    fi

    if [ -s "$NEXT_STEPS" ]; then
        echo "Left for you:"
        cat "$NEXT_STEPS"
        echo
    fi

    echo "Reboot. The new login screen appears; log in to the finished desktop."
}

show_next_steps

}

main "$@"
