#!/bin/bash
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
# Little is decided in this file. What gets installed is listed in manifest.sh,
# and each feature is a folder in features/. Where things live is in paths.sh.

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
source manifest.sh
for helper_file in utils/*.sh; do
    source "$helper_file"
done

# ------------------------------------------------------------------- extras

# choose_extras
# Shows the extras as a checklist and sets PICKED to the folders of the ticked
# ones, and PICKED_LABELS to their names. Those ticked at the last install
# start ticked.
# Up/Down or j/k move, Space ticks, a ticks all, n clears, Enter accepts.
choose_extras() {
    local count=${#EXTRAS[@]}
    local at=0                  # the row the cursor is on
    local first=1               # 1 until the list has been drawn once
    local i key rest mark

    # One entry per extra, in the manifest's order.
    local -a dir label note on

    for ((i = 0; i < count; i++)); do
        # An entry reads "folder|label|note".
        IFS='|' read -r "dir[i]" "label[i]" "note[i]" <<<"${EXTRAS[i]}"

        if grep -qsx "${dir[i]}" "$EXTRAS_PICKED"; then
            on[i]=1
        else
            on[i]=0
        fi
    done

    printf '\n\033[1mExtras\033[0m  (Up/Down move, Space ticks, a all, n none, Enter accepts)\n\n'

    # The \033[... pieces below are instructions to the terminal, not text:
    #   \033[?25l  hide the cursor       \033[?25h  show it again
    #   \033[1m    bold                  \033[2m    dim       \033[0m  back to normal
    #   \033[5A    move up 5 lines       \033[K     clear the line
    printf '\033[?25l'

    # If the script is stopped here (Ctrl+C), the cursor comes back.
    trap 'printf "\033[?25h"' EXIT

    while :; do
        # The list is redrawn in place: every time but the first, move back
        # up to its top first.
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
                printf '\r\033[K\033[1m> [%s] %s\033[0m  \033[2m%s\033[0m\n' "$mark" "${label[i]}" "${note[i]}"
            else
                printf '\r\033[K  [%s] %s\n' "$mark" "${label[i]}"
            fi
        done

        IFS= read -rsn1 key || break

        # An arrow key arrives as three characters: Escape, then "[A" for Up
        # or "[B" for Down. After an Escape, read the two that follow and join
        # them on, so the key reads as one thing below.
        if [ "$key" = $'\e' ]; then
            rest=''
            IFS= read -rsn2 -t 0.05 rest || true
            key+=$rest
        fi

        case "$key" in
            k|$'\e[A') at=$(( (at + count - 1) % count )) ;;       # up, wrapping round
            j|$'\e[B') at=$(( (at + 1) % count )) ;;               # down, wrapping round
            ' ') on[at]=$(( 1 - on[at] )) ;;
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

cat <<EOT

npndz_dotfiles
--------------
A niri + Noctalia desktop on Fedora. Every machine gets the ${#BASE[@]} base
features; the extras below are yours to choose.
EOT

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

# Nothing to read (Ctrl+D, or the terminal went away) is not a yes.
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

# Note the ticked extras, so a later run starts with the same ones ticked.
mkdir -p "$STATE"
: > "$EXTRAS_PICKED"
if [ ${#PICKED[@]} -gt 0 ]; then
    printf '%s\n' "${PICKED[@]}" > "$EXTRAS_PICKED"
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
        mkdir -p "${config%/*}"
        : > "$config"
    done

    # These two are collected again as the features run.
    rm -f "$FIRST_LOGIN" "$NEXT_STEPS"

    # The record is kept from install to install.
    touch "$RECORD"
}

start_configs

# ----------------------------------------------------------------- features

# The lines that failed, for the summary at the end. A file, not a variable:
# each feature runs in a shell of its own, which cannot change a variable here.
FAILED=$(mktemp)

# run_feature <folder>
# Runs a feature's script from its own folder, with the helpers loaded.
# A line that fails is reported and noted, and the script carries on: one
# failed download should not leave the rest undone.
run_feature() {
    printf '\n\033[1m==> %s\033[0m\n' "$1"

    # A shell of its own for this feature, so its "cd" and anything else it
    # sets end with it.
    (
        cd "features/$1" || exit 1

        # The trap runs each time a line of the script fails. What it reports
        # is that line as written in the script, found by its number: when a
        # helper fails, bash itself only knows the last command inside the
        # helper, which would tell the reader nothing.
        #
        # Two quirks it works around. The line number has to be taken on the
        # trap's own first line, because bash counts on from there for each
        # further line of the trap. And when a script's last line fails, bash
        # reports the "source" line below as failed too; that one is skipped.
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

for feature in "${BASE[@]}" "${PICKED[@]}"; do
    run_feature "$feature"
done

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
rm -f "$FAILED"

}

main "$@"
