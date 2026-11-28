# Firefox. It has one system policy file and no import:
# /etc/firefox/policies/policies.json.

# firefox_add_policy <file>
# Merges one of the feature's files into the policy file, with sudo. Entries
# already there are kept; ours are added to them.
firefox_add_policy() {
    if [ $# -ne 1 ] || [ ! -e "$1" ]; then
        echo "    usage: firefox_add_policy <file>, with a file that is in this feature's folder" >&2
        return 1
    fi

    sudo mkdir -p /etc/firefox/policies

    # The merge is a few lines of Python, which reads and writes JSON safely.
    # "python3 -" runs the script that follows, up to the line that says PY;
    # the two paths after it are the script's arguments.
    sudo python3 - "$1" /etc/firefox/policies/policies.json <<'PY'
import json, os, sys
ours, path = sys.argv[1:]

def merge(into, new):
    # A setting that holds settings of its own is merged the same way;
    # anything else is set to our value.
    for key, value in new.items():
        if isinstance(value, dict) and isinstance(into.get(key), dict):
            merge(into[key], value)
        else:
            into[key] = value

policies = json.load(open(path)) if os.path.exists(path) else {}
merge(policies, json.load(open(ours)))
json.dump(policies, open(path, "w"), indent=2)
PY
}
