#!/bin/bash
# Checks the lines that write system files, without sudo and without changing
# the system: they run inside a sandbox (bubblewrap) where /etc/firefox,
# /etc/greetd and /etc/chromium are empty scratch folders that are thrown away
# afterwards, and "sudo" just runs the command. The three folders have to exist
# on the machine the test runs on.
#
#   tests/system_files.sh
here=$(dirname "$(dirname "$(readlink -f "$0")")")
exec bwrap --dev-bind / / --tmpfs /etc/firefox --tmpfs /etc/greetd --tmpfs /etc/chromium --unshare-user --uid 0 --gid 0 \
    bash -c '
here=$1
# The links point into the installed copy, so give this run a home that has one.
export HOME=$(mktemp -d)
mkdir -p ~/.local/share && ln -s "$here" ~/.local/share/npndz_dotfiles
sudo() { "$@"; }
source "$here/paths.sh"
for helpers in "$here"/utils/*.sh; do source "$helpers"; done
passed=0 failed=0
check() { local what=$1; shift; if "$@" >/dev/null 2>&1; then passed=$((passed + 1)); else failed=$((failed + 1)); echo "FAILED: $what"; fi; }
value() { python3 -c "import json, sys; d = json.load(open(sys.argv[1])); [d := d[k] for k in sys.argv[2:]]; print(d)" "$@"; }
is() { [ "$1" = "$2" ]; }
policies=/etc/firefox/policies/policies.json

echo "Firefox: policies are merged into the one policy file"
cd "$here/features/firefox" && firefox_add_policy policy.json
check "no file: created with our entries"       is "$(value $policies policies SearchEngines Default)" DuckDuckGo
check "the Pywalfox extension is there"         is "$(value $policies policies ExtensionSettings pywalfox@frewacom.org installation_mode)" normal_installed
cd "$here/features/bitwarden" && firefox_add_policy firefox_policy.json
check "a second feature adds to it"             is "$(value $policies policies ExtensionSettings "{446900e4-71c2-419f-a6a7-df9c091e268b}" installation_mode)" normal_installed
check "and the first one is still there"        is "$(value $policies policies ExtensionSettings pywalfox@frewacom.org installation_mode)" normal_installed
echo "{\"policies\": {\"DisableTelemetry\": true, \"ExtensionSettings\": {\"other@x\": {\"installation_mode\": \"blocked\"}}}}" > $policies
cd "$here/features/firefox" && firefox_add_policy policy.json
check "an existing policy file keeps its own entries" is "$(value $policies policies DisableTelemetry)" True
check "and its own extension settings"          is "$(value $policies policies ExtensionSettings other@x installation_mode)" blocked
check "with ours added"                         is "$(value $policies policies SearchEngines Default)" DuckDuckGo
firefox_add_policy policy.json
check "running again changes nothing"           is "$(value $policies policies ExtensionSettings | tr -cd "@" | wc -c)" 2

echo "Login screen: the one line in greetd'"'"'s config"
printf "[terminal]\nvt = 1\n\n[default_session]\ncommand = \"agreety --cmd /bin/sh\"\nuser = \"greetd\"\n" > /etc/greetd/config.toml
eval "$(grep "^sudo sed -i" "$here/features/login_screen/install.sh")"
check "the command line names the Noctalia greeter" grep -qx "command = \"/usr/bin/noctalia-greeter-session -- --session Niri\"" /etc/greetd/config.toml
check "the other lines are untouched"           is "$(grep -c . /etc/greetd/config.toml)" 5

echo "Chromium: policy links"
mkdir -p /etc/chromium/policies
eval "$(grep "^sudo mkdir -p /etc/chromium" "$here/features/chromium/install.sh")"
eval "$(grep "^sudo ln -sf" "$here/features/chromium/install.sh")"
check "the search policy is linked and reads as JSON" is "$(value /etc/chromium/policies/recommended/npndz_search.json DefaultSearchProviderName)" DuckDuckGo
cd "$here/features/bitwarden"
firefox_add_policy() { echo firefox; }
eval "$(sed -n "/^if command -v chromium-browser/,/^fi/p" install.sh)"
check "Bitwarden goes to Chromium when it is installed, in a folder made for it" is "$(value /etc/chromium/policies/managed/npndz_bitwarden.json ExtensionSettings nngceckbapebfimnlniiiahkandclblb installation_mode)" normal_installed

echo
echo "$passed passed, $failed failed"
[ "$failed" -eq 0 ]
' _ "$here"
