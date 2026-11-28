# Programs that cannot import: qt6ct and Claude Code. The few settings we need
# are written straight into the program's own file, one value at a time, and
# each is noted in the record so a change of the user's is never overwritten.
#
# A line in the record looks like this:
#   value   qt6ct     Appearance/custom_palette  true

# set_value <program> <setting> <value>
# - No record of it: we have never set it. Set it, and note it.
# - A record, and the file still holds what we set: it may be updated.
# - A record, and the file holds something else: the user changed it. Left alone.
#
# How to read and write a program's file is in the two functions named after
# it below: value_get_<program> and value_set_<program>.
set_value() {
    local program=$1
    local setting=$2
    local value=$3

    # What the file holds now. "value_get_$program" becomes, for qt6ct, a call
    # to value_get_qt6ct.
    local now
    now=$("value_get_$program" "$setting")

    # "value  qt6ct  Appearance/custom_palette " at the start of a line: we
    # have set this before.
    local line="^value  *$program  *$setting "

    if grep -q "$line" "$RECORD"; then
        # What we set it to then: the record's line with its first three
        # words taken off.
        local noted
        noted=$(grep "$line" "$RECORD" | sed "s|$line *||")

        # The file holds something else: the user changed it. Leave it alone.
        if [ "$now" != "$noted" ]; then
            return 0
        fi

        # Still ours: take the old line out of the record, a new one follows.
        sed -i "\|$line|d" "$RECORD"
    fi

    # If the write fails, stop here: noting it would make the next install
    # believe the value was set and then changed by the user.
    "value_set_$program" "$setting" "$value" || return

    # %-8s pads the program's name so the columns line up.
    printf 'value   %-8s  %s  %s\n' "$program" "$setting" "$value" >> "$RECORD"
}

# ------------------------------------------------------------------- qt6ct
# ~/.config/qt6ct/qt6ct.conf is an INI file:
#
#   [Appearance]
#   custom_palette=true
#
# A setting is written "Section/key", so ${1%%/*} is the section (everything
# before the first /) and ${1#*/} is the key (everything after it).

# value_get_qt6ct <Section/key>: prints the value the file holds, or nothing.
value_get_qt6ct() {
    awk -v section="[${1%%/*}]" -v key="${1#*/}" '
        # A [header] line: are we inside our section now?
        /^\[/ { inside = ($0 == section) }

        # A line in our section that starts with "key=": print what follows.
        inside && index($0, key "=") == 1 { print substr($0, length(key) + 2) }
    ' ~/.config/qt6ct/qt6ct.conf 2>/dev/null
}

# value_set_qt6ct <Section/key> <value>
# Sets one value and leaves every other line of the file as it is.
value_set_qt6ct() {
    local file=~/.config/qt6ct/qt6ct.conf

    mkdir -p ~/.config/qt6ct
    touch "$file"

    # (Held in a variable first: writing straight to the file would empty it
    # before awk has read it. If awk fails, the file is left as it was.)
    local rest
    rest=$(awk -v section="[${1%%/*}]" -v key="${1#*/}" -v value="$2" '
        # Called when our section ends: if the key was not in it, add it there.
        function close_section() {
            if (inside && !done) {
                print key "=" value
                done = 1
            }
        }

        # A [header] line: the section before it ends, and we may be entering ours.
        /^\[/ {
            close_section()
            inside = ($0 == section)
            if (inside) seen = 1
        }

        # The key is already in our section: write our value in its place.
        inside && index($0, key "=") == 1 {
            print key "=" value
            done = 1
            next
        }

        # An empty line also ends a section.
        inside && $0 == "" { close_section() }

        # Every other line is printed as it is.
        { print }

        END {
            close_section()

            # The file has no such section: add it at the end.
            if (!seen) {
                if (NR) print ""
                print section
                print key "=" value
            }
        }
    ' "$file") || return

    printf '%s\n' "$rest" > "$file"
}

# -------------------------------------------------------------- Claude Code
# ~/.claude/settings.json is a JSON file. A setting is a top-level key, and
# its value a piece of text. Python reads and writes JSON safely.

# value_get_claude <key>: prints the value the file holds, or nothing.
value_get_claude() {
    python3 -c '
import json, sys
path, key = sys.argv[1:]
print(json.load(open(path)).get(key, ""))
' ~/.claude/settings.json "$1" 2>/dev/null
}

# value_set_claude <key> <value>
# Sets one value and keeps every other setting in the file.
value_set_claude() {
    mkdir -p ~/.claude

    # "python3 -" runs the script that follows, up to the line that says PY.
    python3 - ~/.claude/settings.json "$1" "$2" <<'PY'
import json, os, sys
path, key, value = sys.argv[1:]
settings = json.load(open(path)) if os.path.exists(path) else {}
settings[key] = value
json.dump(settings, open(path, "w"), indent=2)
PY
}
