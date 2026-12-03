# Browser policy files. Firefox and Chromium each read system-wide settings
# from JSON files under /etc, and neither joins two files that set the same
# policy: the one read last replaces the other. So each browser gets one file
# there, and every feature's entries are merged into it.
#
# Like every config, a browser's entries are built from empty on each install,
# in a file of ours: $FIREFOX_CONFIG, $CHROMIUM_CONFIG. When every feature has
# run, finish_policies puts them into the system's file. That file may hold
# someone else's entries too (Firefox's has a fixed name), so it is not
# replaced: what the last install put there is taken out, and what this one
# built is merged in. A feature that is no longer installed loses its entries;
# entries that were never ours stay.

# merge_policy <the feature's file> <the file being built>
# Merges one JSON file into another. Entries already there are kept; ours are
# added to them.
merge_policy() {
    python3 - "$1" "$2" <<'PY'
import json, os, sys
ours, path = sys.argv[1:]

def merge(into, new):
    # A setting that holds settings of its own is merged the same way, so
    # another feature's entries beside ours survive.
    for key, value in new.items():
        if isinstance(value, dict) and isinstance(into.get(key), dict):
            merge(into[key], value)
        else:
            into[key] = value

# The file being built starts empty.
policies = json.load(open(path)) if os.path.getsize(path) else {}
merge(policies, json.load(open(ours)))
json.dump(policies, open(path, "w"), indent=2)
PY
}

# finish_policies: puts what this install built into each browser's file.
# Called once, after the last feature and before finish_configs: until then
# the file the last install built is still there to compare with.
finish_policies() {
    local failed=0

    apply_policy "$FIREFOX_CONFIG" "$FIREFOX_SYSTEM" || failed=1
    apply_policy "$CHROMIUM_CONFIG" "$CHROMIUM_SYSTEM" || failed=1

    return $failed
}

# apply_policy <our built file> <the system's file>
apply_policy() {
    local last=$1
    local built
    built=$(new_config "$1")
    local system=$2

    # Neither the last install nor this one has entries for this browser:
    # nothing of ours is in its file, and there is nothing to put there.
    if [ ! -s "$last" ] && [ ! -s "$built" ]; then
        return 0
    fi

    # Worked out without sudo, into a scratch file. The python ends with 3
    # when the system's file already holds exactly this.
    local result
    result=$(mktemp) || return

    python3 - "$last" "$built" "$system" > "$result" <<'PY'
import json, os, sys
last, built, system = sys.argv[1:]

def load(path):
    return json.load(open(path)) if os.path.exists(path) and os.path.getsize(path) else {}

def take_out(policies, ours_before):
    # Removes what the last install put in. A value that is no longer what we
    # set was changed by someone else, and stays.
    for key, value in ours_before.items():
        if key not in policies:
            continue
        if isinstance(value, dict) and isinstance(policies[key], dict):
            take_out(policies[key], value)
            if not policies[key]:
                del policies[key]
        elif policies[key] == value:
            del policies[key]

def merge(into, new, ours_before):
    for key, value in new.items():
        if isinstance(value, dict) and isinstance(into.get(key), dict):
            before = ours_before.get(key)
            merge(into[key], value, before if isinstance(before, dict) else {})
        elif key in ours_before and key in into:
            # We set this before and it outlived take_out: it was changed, and
            # is no longer ours to set.
            pass
        else:
            into[key] = value

unchanged = load(system)
policies = load(system)
take_out(policies, load(last))
merge(policies, load(built), load(last))

if policies == unchanged and os.path.exists(system):
    sys.exit(3)
if policies:
    json.dump(policies, sys.stdout, indent=2)
PY
    local status=$?

    if [ $status -eq 0 ] && [ -s "$result" ]; then
        sudo mkdir -p "$(dirname "$system")" && sudo install -m 644 "$result" "$system"
        status=$?
    elif [ $status -eq 0 ]; then
        # Nothing is left to say: the file held only our entries.
        sudo rm -f "$system"
        status=$?
    elif [ $status -eq 3 ]; then
        status=0
    fi

    rm -f "$result"
    return $status
}
