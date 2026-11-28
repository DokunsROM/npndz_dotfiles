# Programs that cannot import: qt6ct and Claude Code. The few settings we need
# are written straight into the program's own file, one value at a time, and
# each is noted in the record so a change of the user's is never overwritten.

# set_value <program> <setting> <value>
# - No record of it: we have never set it. Set it, and note it.
# - A record, and the file still holds what we set: it may be updated.
# - A record, and the file holds something else: the user changed it. Left alone.
set_value() {
    local program=$1 setting=$2 value=$3 noted now
    noted=$(awk -v p="$program" -v s="$setting" '$1 == "value" && $2 == p && $3 == s { sub(/^value +[^ ]+ +[^ ]+ +/, ""); print }' "$RECORD")
    now=$("value_get_$program" "$setting")
    if grep -q "^value  *$program  *$setting " "$RECORD"; then
        [ "$now" = "$noted" ] || return 0
        sed -i "\|^value  *$program  *$setting |d" "$RECORD"
    fi
    "value_set_$program" "$setting" "$value"
    printf 'value   %-8s  %s  %s\n' "$program" "$setting" "$value" >> "$RECORD"
}

# qt6ct: ~/.config/qt6ct/qt6ct.conf, an INI file. A setting is "Section/key".
value_get_qt6ct() {
    awk -v section="[${1%%/*}]" -v key="${1#*/}" '
        /^\[/ { inside = ($0 == section) }
        inside && index($0, key "=") == 1 { print substr($0, length(key) + 2) }' ~/.config/qt6ct/qt6ct.conf 2>/dev/null
}
value_set_qt6ct() {
    local file=~/.config/qt6ct/qt6ct.conf rest
    mkdir -p ~/.config/qt6ct
    touch "$file"
    rest=$(awk -v section="[${1%%/*}]" -v key="${1#*/}" -v value="$2" '
        # Leaving our section without having seen the key: add it there.
        function close_section() { if (inside && !done) { print key "=" value; done = 1 } }
        /^\[/ { close_section(); inside = ($0 == section); if (inside) seen = 1 }
        inside && index($0, key "=") == 1 { print key "=" value; done = 1; next }
        inside && $0 == "" { close_section() }
        { print }
        END {
            close_section()
            if (!seen) { if (NR) print ""; print section; print key "=" value }
        }' "$file")
    printf '%s\n' "$rest" > "$file"
}

# Claude Code: ~/.claude/settings.json. A setting is a top-level key, and its
# value a string.
value_get_claude() {
    python3 -c 'import json, sys; print(json.load(open(sys.argv[1])).get(sys.argv[2], ""))' ~/.claude/settings.json "$1" 2>/dev/null
}
value_set_claude() {
    mkdir -p ~/.claude
    python3 - ~/.claude/settings.json "$1" "$2" <<'PY'
import json, os, sys
path, key, value = sys.argv[1:]
settings = json.load(open(path)) if os.path.exists(path) else {}
settings[key] = value
json.dump(settings, open(path, "w"), indent=2)
PY
}
