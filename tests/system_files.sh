#!/bin/bash
# Checks the lines that write system files, without sudo and without changing
# the system: they run inside a sandbox (bubblewrap) where /etc/firefox,
# /etc/greetd and /etc/chromium are empty scratch folders that are thrown away
# afterwards, and "sudo" just runs the command. The three folders have to exist
# on the machine the test runs on.
#
#   tests/system_files.sh
here=$(dirname "$(dirname "$(readlink -f "$0")")")

# First time through: start this same script again, inside the sandbox.
if [ "$1" != inside ]; then
    exec bwrap --dev-bind / / --tmpfs /etc/firefox --tmpfs /etc/greetd --tmpfs /etc/chromium \
        --unshare-user --uid 0 --gid 0 bash "$0" inside
fi

# From here on we are inside the sandbox.

# The links point into the installed copy, so give this run a home that has one.
export HOME=$(mktemp -d)
mkdir -p ~/.local/share
source "$here/paths.sh"
ln -s "$here" "$REPO"

sudo() { "$@"; }
for helper_file in "$here"/utils/*.sh; do source "$helper_file"; done
source "$here/tests/check.sh"

# value <json file> <key>...: prints the value found by following the keys down.
value() {
    python3 -c '
import json, sys
found = json.load(open(sys.argv[1]))
for key in sys.argv[2:]:
    found = found[key]
print(found)
' "$@"
}

# toml_value <toml file> <key>...: the same, for a TOML file.
toml_value() {
    python3 -c '
import sys, tomllib
found = tomllib.load(open(sys.argv[1], "rb"))
for key in sys.argv[2:]:
    found = found[key]
print(found)
' "$@" 2>/dev/null
}

# lines <file> <first line pattern> <last line pattern>: the lines of a feature
# script from one to the other, to run here.
lines() {
    sed -n "/$2/,/$3/p" "$1"
}

policies=$FIREFOX_SYSTEM

# One install, as far as the policies go: the configs start from empty, the
# given folders add theirs, and the finishing step puts them in place.
#   install_with firefox features/firefox personal/bitwarden
install_with() {
    local browser=$1 folder
    shift
    start_configs
    for folder in "$@"; do
        cd "$here/$folder"
        "${browser}_add_policy" "$(ls | grep -E "^(${browser}_)?policy.json$")"
    done
    finish_policies
    finish_configs
}

echo "Firefox: each install's policies are built from empty and put into the one policy file"
install_with firefox features/firefox
check "no file: created with our entries"       is "$(value $policies policies SearchEngines Default)" DuckDuckGo
check "the Pywalfox extension is there"         is "$(value $policies policies ExtensionSettings pywalfox@frewacom.org installation_mode)" normal_installed

install_with firefox features/firefox personal/bitwarden
check "a second feature adds to it"             is "$(value $policies policies ExtensionSettings "{446900e4-71c2-419f-a6a7-df9c091e268b}" installation_mode)" normal_installed
check "and the first one is still there"        is "$(value $policies policies ExtensionSettings pywalfox@frewacom.org installation_mode)" normal_installed

install_with firefox features/firefox personal/bitwarden personal/vimium
check "a third feature's extension joins them"  is "$(value $policies policies ExtensionSettings "{d7742d87-e61d-4b78-b8a1-b469842139fa}" installation_mode)" normal_installed

install_with firefox features/firefox
check "a feature taken out of the manifest loses its entry" fails value $policies policies ExtensionSettings "{446900e4-71c2-419f-a6a7-df9c091e268b}"
check "and the other feature keeps its own"     is "$(value $policies policies ExtensionSettings pywalfox@frewacom.org installation_mode)" normal_installed
before=$(cat $policies)
install_with firefox features/firefox
check "running again changes nothing"           is "$(cat $policies)" "$before"

# Someone else's entries, beside ours from the install before.
python3 - $policies <<'PY'
import json, sys
found = json.load(open(sys.argv[1]))
found["policies"]["DisableTelemetry"] = True
found["policies"]["ExtensionSettings"]["other@x"] = {"installation_mode": "blocked"}
found["policies"]["SearchEngines"]["Default"] = "Their Own"
json.dump(found, open(sys.argv[1], "w"))
PY
install_with firefox features/firefox personal/bitwarden
check "someone else's policy stays"             is "$(value $policies policies DisableTelemetry)" True
check "and their extension setting"             is "$(value $policies policies ExtensionSettings other@x installation_mode)" blocked
check "with ours added"                         is "$(value $policies policies ExtensionSettings "{446900e4-71c2-419f-a6a7-df9c091e268b}" installation_mode)" normal_installed

install_with firefox
check "no feature left: ours are all taken out" fails value $policies policies ExtensionSettings pywalfox@frewacom.org
check "and theirs are still there"              is "$(value $policies policies ExtensionSettings other@x installation_mode)" blocked
check "a value of ours they changed is theirs now, and stays" is "$(value $policies policies SearchEngines Default)" "Their Own"

rm $policies
install_with firefox features/firefox
install_with firefox
check "a file that held only our entries is removed with them" fails test -e $policies
install_with firefox
check "nothing of ours, before or now: the file is not created" fails test -e $policies
cd "$here/features/firefox"
start_configs
check "a file the feature does not have is refused" fails firefox_add_policy no_such_file.json

echo "Login screen: the one line in greetd's config"
printf '[terminal]\nvt = 1\n\n[default_session]\ncommand = "agreety --cmd /bin/sh"\nuser = "greetd"\n' > /etc/greetd/config.toml
eval "$(grep '^sudo sed -i' "$here/features/login_screen/install.sh")"
check "the command line names the Noctalia greeter" grep -qx 'command = "/usr/bin/noctalia-greeter-session -- --session Niri"' /etc/greetd/config.toml
check "the other lines are untouched"           is "$(grep -c . /etc/greetd/config.toml)" 5

echo "Login screen: every folder's settings are joined into the one file it reads"
# In place of the real path and its owner, which the sandbox cannot give: a
# scratch file, and an install that leaves the owner out.
GREETER_SYSTEM=$HOME/greeter.toml
sudo() { if [ "$1" = install ]; then cp "${@: -2}"; else "$@"; fi; }
start_configs
cd "$here/features/login_screen"
greeter_add_config
check "nothing is copied before the install finishes" fails test -e "$GREETER_SYSTEM"
cd "$here/personal/login_screen"
greeter_add_config
before=$(cat "$(new_config "$GREETER_CONFIG")")
check "a table filled twice is refused"         fails greeter_add_config
check "and the file being built is left as it was" is "$(cat "$(new_config "$GREETER_CONFIG")")" "$before"
check "a file the feature does not have is refused" fails greeter_add_config no_such_file.toml
check "and no scratch file is left behind"       fails test -e "$(new_config "$GREETER_CONFIG").try"
finish_greeter
finish_configs
check "the base folder's settings are there"    is "$(toml_value "$GREETER_SYSTEM" appearance hide_logo)" True
check "and the second folder's beside them"     is "$(toml_value "$GREETER_SYSTEM" clock date_format)" '%A, %d %B %Y'

start_configs
cd "$here/features/login_screen"
greeter_add_config
finish_greeter
finish_configs
check "the next install starts from empty: a folder taken out is gone" fails toml_value "$GREETER_SYSTEM" clock date_format
check "and the other folder's settings stay"    is "$(toml_value "$GREETER_SYSTEM" appearance hide_logo)" True

before=$(cat "$GREETER_SYSTEM")
start_configs
finish_greeter
finish_configs
check "no folder has settings: the login screen's file is left alone" is "$(cat "$GREETER_SYSTEM")" "$before"
sudo() { "$@"; }

echo "Chromium: the search policy link, and the one policy file of ours"
mkdir -p /etc/chromium/policies
cd "$here/personal/chromium"
eval "$(grep '^sudo mkdir -p /etc/chromium' install.sh)"
eval "$(grep '^sudo ln -sf' install.sh)"
check "the search policy is linked and reads as JSON" is "$(value /etc/chromium/policies/recommended/npndz_search.json DefaultSearchProviderName)" DuckDuckGo

ours=$CHROMIUM_SYSTEM
start_configs
cd "$here/personal/bitwarden"
eval "$(lines install.sh '^if command -v chromium-browser' '^fi')"
cd "$here/personal/vue_devtools"
source ./install.sh
cd "$here/personal/vimium"
source ./install.sh
finish_policies
finish_configs
check "Bitwarden goes to Chromium when it is installed, in a folder made for it" is "$(value $ours ExtensionSettings nngceckbapebfimnlniiiahkandclblb installation_mode)" normal_installed
check "a second extension is in the same policy"    is "$(value $ours ExtensionSettings nhdogjmejiglipccpnnnanhbledajbpd installation_mode)" normal_installed
check "Vimium is in the same policy too"            is "$(value $ours ExtensionSettings dbepggeogbaibhgnhhndojpepiihcmeb installation_mode)" normal_installed
check "and in Firefox's policy file"                is "$(value $FIREFOX_SYSTEM policies ExtensionSettings "{d7742d87-e61d-4b78-b8a1-b469842139fa}" installation_mode)" normal_installed
check "it is the only file of ours in that folder"  is "$(ls /etc/chromium/policies/managed)" npndz.json

install_with chromium personal/bitwarden
check "a feature taken out of the manifest loses its extension" fails value $ours ExtensionSettings nhdogjmejiglipccpnnnanhbledajbpd
check "and the other one keeps its own"             is "$(value $ours ExtensionSettings nngceckbapebfimnlniiiahkandclblb installation_mode)" normal_installed
install_with chromium
check "no feature left: the file goes"              fails test -e $ours
cd "$here/personal/vue_devtools"
start_configs
check "a file the feature does not have is refused" fails chromium_add_policy no_such_file.json

summary
