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

REPO_URL=https://github.com/DokunsROM/npndz_dotfiles.git
REPO=~/.local/share/npndz_dotfiles
STATE=~/.local/state/npndz_dotfiles

# Everything runs inside main, called on the last line, so a download that is
# cut short cannot run half a script.
main() {

[ "$(id -u)" -ne 0 ] || { echo "Run this as your normal user, not root." >&2; exit 1; }
[ "$(. /etc/os-release && echo "$ID")" = fedora ] || { echo "This setup is for Fedora only." >&2; exit 1; }
[ -r /dev/tty ] || { echo "The installer asks questions and needs a terminal." >&2; exit 1; }

# ------------------------------------------------------------ fetch the repo
# When piped from curl there is no repo yet: fetch it, then run the copy
# inside it, with the keyboard (not the pipe) as its input.
if [ "$(readlink -f "${BASH_SOURCE[0]:-}")" != "$(readlink -f "$REPO/install.sh")" ]; then
    echo "Fetching npndz_dotfiles into $REPO"
    if [ -d "$REPO/.git" ]; then
        git -C "$REPO" pull --ff-only
    else
        git clone "$REPO_URL" "$REPO"
    fi || { echo "Could not fetch the repo." >&2; exit 1; }
    exec bash "$REPO/install.sh" </dev/tty
fi
[ -t 0 ] || exec bash "$REPO/install.sh" </dev/tty

cd "$REPO" || exit 1
source manifest.sh
for helpers in utils/*.sh; do source "$helpers"; done
mkdir -p "$STATE"

# ------------------------------------------------------------------- extras

# choose_extras: shows the extras as a checklist and sets PICKED to the folders
# of the ticked ones. Those ticked at the last install start ticked.
# Up/Down or j/k move, Space ticks, a ticks all, n clears, Enter accepts.
choose_extras() {
    local n=${#EXTRAS[@]} at=0 i key rest first=1 mark
    local -a dir label note on
    for ((i = 0; i < n; i++)); do
        IFS='|' read -r "dir[i]" "label[i]" "note[i]" <<<"${EXTRAS[i]}"
        if grep -qsx "${dir[i]}" "$STATE/extras"; then on[i]=1; else on[i]=0; fi
    done
    printf '\n\033[1mExtras\033[0m  (Up/Down move, Space ticks, a all, n none, Enter accepts)\n\n'
    printf '\033[?25l'
    trap 'printf "\033[?25h"' EXIT
    while :; do
        [ "$first" -eq 1 ] || printf '\033[%dA' "$n"
        first=0
        for ((i = 0; i < n; i++)); do
            mark=' '
            [ "${on[i]}" -eq 1 ] && mark='x'
            if [ "$i" -eq "$at" ]; then
                printf '\r\033[K\033[1m> [%s] %s\033[0m  \033[2m%s\033[0m\n' "$mark" "${label[i]}" "${note[i]}"
            else
                printf '\r\033[K  [%s] %s\n' "$mark" "${label[i]}"
            fi
        done
        IFS= read -rsn1 key || break
        case "$key" in
            $'\e')
                rest=''
                IFS= read -rsn2 -t 0.05 rest || true
                case "$rest" in
                    '[A') at=$(( (at + n - 1) % n )) ;;
                    '[B') at=$(( (at + 1) % n )) ;;
                esac ;;
            k) at=$(( (at + n - 1) % n )) ;;
            j) at=$(( (at + 1) % n )) ;;
            ' ') on[at]=$(( 1 - on[at] )) ;;
            a) for ((i = 0; i < n; i++)); do on[i]=1; done ;;
            n) for ((i = 0; i < n; i++)); do on[i]=0; done ;;
            '') break ;;
        esac
    done
    printf '\033[?25h'
    trap - EXIT
    PICKED=()
    PICKED_LABELS=()
    for ((i = 0; i < n; i++)); do
        if [ "${on[i]}" -eq 1 ]; then PICKED+=("${dir[i]}"); PICKED_LABELS+=("${label[i]}"); fi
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
read -r -p "    Proceed? [Y/n] " go
case "${go:-y}" in y|Y|yes|Yes) ;; *) echo "    Nothing was changed."; exit 0 ;; esac

# Noted so a later run starts with the same extras ticked.
: > "$STATE/extras"
[ ${#PICKED[@]} -eq 0 ] || printf '%s\n' "${PICKED[@]}" > "$STATE/extras"

# ------------------------------------------------------------- config files

# start_configs: starts each program's config file from empty. They are
# written again from nothing on every install, which is how a feature that was
# removed disappears. The other files in a program's folder are left alone,
# and so are the records.
start_configs() {
    mkdir -p "$STATE"/{niri,noctalia,kitty,bash,nvim}
    : > "$STATE/niri/config.kdl"
    : > "$STATE/noctalia/config.toml"
    : > "$STATE/kitty/config.conf"
    : > "$STATE/bash/config.sh"
    : > "$STATE/nvim/config.lua"
    # Collected again as the features run.
    rm -f "$STATE/first_login" "$STATE/next_steps"
    touch "$STATE/record"
}
start_configs

# ----------------------------------------------------------------- features

# run_feature <folder>: runs a feature's script from its own folder, with the
# helpers loaded. A line that fails is reported and noted, and the script
# carries on: one failed download should not leave the rest undone.
FAILED=$(mktemp)
run_feature() {
    printf '\n\033[1m==> %s\033[0m\n' "$1"
    (
        cd "features/$1" || exit 1
        # (When a script's last line fails, bash reports the "source" line as
        # failed too; that one is not noted.)
        trap '[ "$BASH_COMMAND" = "source ./install.sh" ] || { printf "\033[33m    failed: %s\033[0m\n" "$BASH_COMMAND" >&2; echo "$1: $BASH_COMMAND" >> "$FAILED"; }' ERR
        source ./install.sh
    )
}

for feature in "${BASE[@]}" "${PICKED[@]}"; do
    run_feature "$feature"
done

# -------------------------------------------------------------------- finish

# show_next_steps: says what went wrong, if anything, then prints the steps
# only the user can do, collected from the features as they ran.
show_next_steps() {
    printf '\n\033[1m==> Done\033[0m\n'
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
