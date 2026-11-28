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

# lines <file> <first line pattern> <last line pattern>: the lines of a feature
# script from one to the other, to run here.
lines() {
    sed -n "/$2/,/$3/p" "$1"
}

policies=/etc/firefox/policies/policies.json

echo "Firefox: policies are merged into the one policy file"
cd "$here/features/firefox"
firefox_add_policy policy.json
check "no file: created with our entries"       is "$(value $policies policies SearchEngines Default)" DuckDuckGo
check "the Pywalfox extension is there"         is "$(value $policies policies ExtensionSettings pywalfox@frewacom.org installation_mode)" normal_installed

cd "$here/features/bitwarden"
firefox_add_policy firefox_policy.json
check "a second feature adds to it"             is "$(value $policies policies ExtensionSettings "{446900e4-71c2-419f-a6a7-df9c091e268b}" installation_mode)" normal_installed
check "and the first one is still there"        is "$(value $policies policies ExtensionSettings pywalfox@frewacom.org installation_mode)" normal_installed

echo '{"policies": {"DisableTelemetry": true, "ExtensionSettings": {"other@x": {"installation_mode": "blocked"}}}}' > $policies
cd "$here/features/firefox"
firefox_add_policy policy.json
check "an existing policy file keeps its own entries" is "$(value $policies policies DisableTelemetry)" True
check "and its own extension settings"          is "$(value $policies policies ExtensionSettings other@x installation_mode)" blocked
check "with ours added"                         is "$(value $policies policies SearchEngines Default)" DuckDuckGo
firefox_add_policy policy.json
check "running again changes nothing"           is "$(value $policies policies ExtensionSettings | tr -cd "@" | wc -c)" 2
check "a file the feature does not have is refused" fails firefox_add_policy no_such_file.json

echo "Login screen: the one line in greetd's config"
printf '[terminal]\nvt = 1\n\n[default_session]\ncommand = "agreety --cmd /bin/sh"\nuser = "greetd"\n' > /etc/greetd/config.toml
eval "$(grep '^sudo sed -i' "$here/features/login_screen/install.sh")"
check "the command line names the Noctalia greeter" grep -qx 'command = "/usr/bin/noctalia-greeter-session -- --session Niri"' /etc/greetd/config.toml
check "the other lines are untouched"           is "$(grep -c . /etc/greetd/config.toml)" 5

echo "Chromium: policy links"
mkdir -p /etc/chromium/policies
eval "$(grep '^sudo mkdir -p /etc/chromium' "$here/features/chromium/install.sh")"
eval "$(grep '^sudo ln -sf' "$here/features/chromium/install.sh")"
check "the search policy is linked and reads as JSON" is "$(value /etc/chromium/policies/recommended/npndz_search.json DefaultSearchProviderName)" DuckDuckGo

cd "$here/features/bitwarden"
eval "$(lines install.sh '^if command -v chromium-browser' '^fi')"
check "Bitwarden goes to Chromium when it is installed, in a folder made for it" is "$(value /etc/chromium/policies/managed/npndz_bitwarden.json ExtensionSettings nngceckbapebfimnlniiiahkandclblb installation_mode)" normal_installed

summary
