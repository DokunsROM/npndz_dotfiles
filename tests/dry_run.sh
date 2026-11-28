#!/bin/bash
# A dry run of the whole installer, without sudo and without touching your setup.
#
#   tests/dry_run.sh <empty folder to use as the home> [checklist keys]
#
# It runs install.sh from this working copy in a throwaway home folder. sudo is
# replaced by a stand-in that only notes each command in <home>/sudo.log, so no
# package is installed and nothing outside that folder changes. Everything that
# needs no sudo runs for real: the config files are written, nvm and Node are
# fetched, and LazyVim downloads its plugins. The checklist keys are typed into
# the extras checklist: "a" ticks every extra, nothing ticks none.
set -e
home=$(readlink -f "$1")
here=$(dirname "$(dirname "$(readlink -f "$0")")")
[ -d "$home" ] || { echo "No such folder: $1" >&2; exit 1; }

mkdir -p "$home/.local/share"
ln -sfn "$here" "$home/.local/share/npndz_dotfiles"
[ -e "$home/.bashrc" ] || cp /etc/skel/.bashrc "$home/.bashrc"

# A runtime folder of its own too, so two dry runs at once do not meet in yours.
mkdir -p -m 700 "$home/run"

cd "$home"
# A clean environment, so that nothing of this session's reaches the install:
# NVM_DIR, for one, would send nvm to your real ~/.nvm.
env -i HOME="$home" USER="$USER" LOGNAME="$USER" TERM="${TERM:-xterm}" LANG="${LANG:-C.UTF-8}" \
    XDG_RUNTIME_DIR="$home/run" DRY_RUN_LOG="$home/sudo.log" PATH="$here/tests/stubs:/usr/local/bin:/usr/bin" \
    python3 "$here/tests/drive.py" "${2:-}" bash "$home/.local/share/npndz_dotfiles/install.sh"
