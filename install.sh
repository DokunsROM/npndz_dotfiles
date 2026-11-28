#!/usr/bin/env bash
# npndz_dotfiles: takes a stock Fedora Workstation to a niri + Noctalia desktop.
#
# The one command, on a fresh machine:
#   curl -fsSL https://raw.githubusercontent.com/DokunsROM/npndz_dotfiles/main/install.sh | bash
#
# It fetches the repo into ~/.local/share/npndz_dotfiles, asks which extras you
# want, shows what it is about to do, and waits for a yes. Then it runs the
# script of every base feature and of every extra you ticked. Running it again
# updates.
#
# Three places, each with one owner:
#   ~/.local/share/npndz_dotfiles/   the repo. An install never writes into it.
#   ~/.local/state/npndz_dotfiles/   what this installer and our scripts write.
#   ~/.config/<program>/             yours. Each gets one import line, no more.
#
# What gets installed is not decided in this file: the features are listed in
# manifest.sh, and each one is a folder in features/.

REPO_URL=https://github.com/DokunsROM/npndz_dotfiles.git
REPO=~/.local/share/npndz_dotfiles
STATE=~/.local/state/npndz_dotfiles

# Each program's config file, under $STATE: the file the features add to, and
# the one the user's own config imports.
CONFIGS=(
    niri/config.kdl
    noctalia/config.toml
    kitty/config.conf
    bash/config.sh
    nvim/config.lua
)

# Everything runs inside main, called on the last line, so a download that is
# cut short cannot run half a script.
main() {

# ------------------------------------------------------------ before starting

if [ "$(id -u)" -eq 0 ]; then
    echo "Run this as your normal user, not root." >&2
    exit 1
fi

# /etc/os-release names the system; its ID is "fedora" on Fedora. Reading it
# inside $( ) keeps its other variables out of this script.
if [ "$(. /etc/os-release && echo "$ID")" != fedora ]; then
    echo "This setup is for Fedora only." >&2
    exit 1
fi

# /dev/tty is the keyboard and screen of the terminal this runs in.
if [ ! -r /dev/tty ]; then
    echo "The installer asks questions and needs a terminal." >&2
    exit 1
fi

# ------------------------------------------------------------ fetch the repo

# Is this file the installed copy, $REPO/install.sh? When piped from curl it
# is not a file at all, and BASH_SOURCE is empty. readlink -f gives a path in
# its plainest form, so the same file reached two ways still compares equal.
this_file=$(readlink -f "${BASH_SOURCE[0]:-}")
installed_copy=$(readlink -f "$REPO/install.sh")

if [ "$this_file" != "$installed_copy" ]; then
    echo "Fetching npndz_dotfiles into $REPO"

    if [ -d "$REPO/.git" ]; then
        # Already there: update it. --ff-only refuses to merge, so a copy
        # that was changed by hand stops here instead of being mixed up.
        git -C "$REPO" pull --ff-only
    else
        git clone "$REPO_URL" "$REPO"
    fi

    # $? is how the git command above ended: 0 is success.
    if [ $? -ne 0 ]; then
        echo "Could not fetch the repo." >&2
        exit 1
    fi

    # Hand over to the copy in the repo. exec replaces this script with it;
    # </dev/tty makes it read your typing, not the rest of the piped download.
    exec bash "$REPO/install.sh" </dev/tty
fi

# Run from the repo, but with something other than a terminal as its input
# (-t 0 asks "is the input a terminal?"): start again, reading the keyboard.
if [ ! -t 0 ]; then
    exec bash "$REPO/install.sh" </dev/tty
fi

cd "$REPO" || exit 1

# Load the two lists, BASE and EXTRAS, and every helper.
source manifest.sh
for helpers in utils/*.sh; do
    source "$helpers"
done

# ------------------------------------------------------------------- extras

# choose_extras
# Shows the extras as a checklist and sets PICKED to the folders of the ticked
# ones, and PICKED_LABELS to their names. Those ticked at the last install
# start ticked.
# Up/Down or j/k move, Space ticks, a ticks all, n clears, Enter accepts.
choose_extras() {
    local count=${#EXTRAS[@]}   # how many extras there are
    local at=0                  # the row the cursor is on
    local first=1               # 1 until the list has been drawn once
    local i key rest mark

    # One entry per extra, in the manifest's order.
    local -a dir label note on

    for ((i = 0; i < count; i++)); do
        # An entry reads "folder|label|note": split it at the | signs.
        IFS='|' read -r "dir[i]" "label[i]" "note[i]" <<<"${EXTRAS[i]}"

        # Ticked if the last install noted it. (-x: the whole line matches.
        # -s: say nothing if the file is not there.)
        if grep -qsx "${dir[i]}" "$STATE/extras"; then
            on[i]=1
        else
            on[i]=0
        fi
    done

    printf '\n\033[1mExtras\033[0m  (Up/Down move, Space ticks, a all, n none, Enter accepts)\n\n'

    # The \033[... pieces are instructions to the terminal, not text:
    #   \033[?25l  hide the cursor       \033[?25h  show it again
    #   \033[1m    bold                  \033[2m    dim       \033[0m  back to normal
    #   \033[5A    move up 5 lines       \033[K     clear the line
    printf '\033[?25l'

    # Should the script be stopped here (Ctrl+C), show the cursor again.
    trap 'printf "\033[?25h"' EXIT

    while :; do
        # Every time but the first: go back up to the top of the list, so the
        # new drawing replaces the old one.
        if [ "$first" -eq 0 ]; then
            printf '\033[%dA' "$count"
        fi
        first=0

        for ((i = 0; i < count; i++)); do
            mark=' '
            if [ "${on[i]}" -eq 1 ]; then
                mark='x'
            fi

            if [ "$i" -eq "$at" ]; then
                # The row the cursor is on: bold, with its note beside it.
                printf '\r\033[K\033[1m> [%s] %s\033[0m  \033[2m%s\033[0m\n' "$mark" "${label[i]}" "${note[i]}"
            else
                printf '\r\033[K  [%s] %s\n' "$mark" "${label[i]}"
            fi
        done

        # Wait for one key. (-s: do not show it. -n1: one character.)
        IFS= read -rsn1 key || break

        case "$key" in
            $'\e')
                # An arrow key arrives as three characters: Escape, then "[A"
                # for Up or "[B" for Down. Read the two that follow.
                rest=''
                IFS= read -rsn2 -t 0.05 rest || true
                case "$rest" in
                    '[A') at=$(( (at + count - 1) % count )) ;;     # up, wrapping round
                    '[B') at=$(( (at + 1) % count )) ;;             # down, wrapping round
                esac
                ;;
            k) at=$(( (at + count - 1) % count )) ;;
            j) at=$(( (at + 1) % count )) ;;
            ' ') on[at]=$(( 1 - on[at] )) ;;                        # Space: tick or untick
            a) for ((i = 0; i < count; i++)); do on[i]=1; done ;;
            n) for ((i = 0; i < count; i++)); do on[i]=0; done ;;
            '') break ;;                                            # Enter
        esac
    done

    printf '\033[?25h'
    trap - EXIT

    PICKED=()
    PICKED_LABELS=()
    for ((i = 0; i < count; i++)); do
        if [ "${on[i]}" -eq 1 ]; then
            PICKED+=("${dir[i]}")
            PICKED_LABELS+=("${label[i]}")
        fi
    done
}

cat <<EOF

npndz_dotfiles
--------------
A niri + Noctalia desktop on Fedora. Every machine gets the ${#BASE[@]} base
features; the extras below are yours to choose.
EOF

choose_extras

printf '\n\033[1mAbout to do\033[0m\n'
echo "    Install packages, write the config files, and set up the login screen."
echo "    Your own config files get one import line each; nothing else in them changes."
echo "    Base features: ${#BASE[@]}"

if [ ${#PICKED[@]} -gt 0 ]; then
    printf '    Extra: %s\n' "${PICKED_LABELS[@]}"
else
    echo "    Extras: none"
fi

echo

# If nothing can be read (Ctrl+D, or the terminal went away), that is not a
# yes: read fails, and the install stops.
if ! read -r -p "    Proceed? [Y/n] " go; then
    echo
    echo "    Nothing was changed."
    exit 0
fi

# Enter alone counts as yes.
case "${go:-y}" in
    y|Y|yes|Yes) ;;
    *)
        echo "    Nothing was changed."
        exit 0
        ;;
esac

# Note the ticked extras, one per line, so a later run starts with the same
# ones ticked. The file is emptied first, and stays empty if none are ticked.
mkdir -p "$STATE"
: > "$STATE/extras"
if [ ${#PICKED[@]} -gt 0 ]; then
    printf '%s\n' "${PICKED[@]}" > "$STATE/extras"
fi

# ------------------------------------------------------------- config files

# start_configs
# Starts each program's config file from empty. They are written again from
# nothing on every install, which is how a feature that was removed
# disappears. The other files in a program's folder are left alone, and so are
# the records.
start_configs() {
    local config

    for config in "${CONFIGS[@]}"; do
        # ${config%/*} is the entry without its file name: the program's folder.
        mkdir -p "$STATE/${config%/*}"

        # ": >" empties the file, creating it if it is not there.
        : > "$STATE/$config"
    done

    # These two are collected again as the features run.
    rm -f "$STATE/first_login" "$STATE/next_steps"

    # The record is kept from install to install; only make sure it exists.
    touch "$STATE/record"
}

start_configs

# ----------------------------------------------------------------- features

# The lines that failed, one per line, for the summary at the end. It is a
# file because each feature runs in a shell of its own, which cannot change a
# variable here.
FAILED=$(mktemp)

# run_feature <folder>
# Runs a feature's script from its own folder, with the helpers loaded.
# A line that fails is reported and noted, and the script carries on: one
# failed download should not leave the rest undone.
run_feature() {
    printf '\n\033[1m==> %s\033[0m\n' "$1"

    # The round brackets start a shell of its own for this feature, so its
    # "cd" and anything else it sets end with it.
    (
        cd "features/$1" || exit 1

        # "trap ... ERR" runs these commands each time a line of the script
        # fails. $LINENO is the number of that line in the feature's script,
        # and sed -n "5p" prints line 5 of a file, so "failed" is the line as
        # it is written there (a helper's name, not whatever failed inside it).
        # When a script's last line fails, bash reports the "source" line
        # below as failed too; $BASH_COMMAND tells that case apart, and it is
        # not noted.
        # (The number is taken on the trap's own first line: bash counts on
        # from there for each further line of the trap.)
        trap 'at=$LINENO
            if [ "$BASH_COMMAND" != "source ./install.sh" ]; then
                failed=$(sed -n "${at}p" ./install.sh | sed "s/^ *//")
                printf "\033[33m    failed: %s\033[0m\n" "$failed" >&2
                echo "$1: $failed" >> "$FAILED"
            fi
        ' ERR

        source ./install.sh
    )
}

# The base, in the manifest's order, then the ticked extras.
for feature in "${BASE[@]}" "${PICKED[@]}"; do
    run_feature "$feature"
done

# -------------------------------------------------------------------- finish

# show_next_steps
# Says what went wrong, if anything, then prints the steps only the user can
# do, collected from the features as they ran.
show_next_steps() {
    printf '\n\033[1m==> Done\033[0m\n'

    # (-s: the file exists and is not empty.)
    if [ -s "$FAILED" ]; then
        echo "These lines failed. Run the installer again once the cause is fixed:"
        sed 's/^/  - /' "$FAILED"
        echo
    fi

    if [ -s "$STATE/next_steps" ]; then
        echo "Left for you:"
        cat "$STATE/next_steps"
        echo
    fi

    echo "Reboot. The new login screen appears; log in to the finished desktop."
}

show_next_steps
rm -f "$FAILED"

}

main "$@"
