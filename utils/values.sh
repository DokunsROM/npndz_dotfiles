# Programs that cannot import, such as qt6ct. The few settings we need are
# written straight into the program's own file, one value at a time, and
# each is noted in the record so a change of the user's is never overwritten.
#
# A line in the record looks like this:
#   value   qt6ct     Appearance/custom_palette  true

# set_value <program> <setting> <value>
# - No record of it: we have never set it. Set it, and note it.
# - A record, and the file still holds what we set: it may be updated.
# - A record, and the file holds something else: the user changed it. Left alone.
#
# How to read and write a program's file is in two functions named after it:
# value_get_<program> and value_set_<program>. qt6ct's are below.
set_value() {
    local program=$1
    local setting=$2
    local value=$3

    # Three arguments, and a program we know how to write for.
    if [ $# -ne 3 ] || ! declare -F "value_set_$program" >/dev/null; then
        echo "    usage: set_value <program> <setting> <value>, for a program that has a value_set_<program> function" >&2
        return 1
    fi

    if recorded value "$program" "$setting"; then
        local now noted
        now=$("value_get_$program" "$setting")
        noted=$(record_value "$program" "$setting")

        # The file no longer holds what we set: the user changed it.
        if [ "$now" != "$noted" ]; then
            return 0
        fi

        record_forget value "$program" "$setting"
    fi

    # Note it only if the write worked. Noting a failed write would make the
    # next install believe the value was set and then changed by the user.
    "value_set_$program" "$setting" "$value" || return

    record_add value "$program" "$setting  $value"
}

# ------------------------------------------------------------------- qt6ct
# $QT6CT_USER is an INI file:
#
#   [Appearance]
#   custom_palette=true
#
# A setting is written "Section/key".

# value_get_qt6ct <Section/key>: prints the value the file holds, or nothing.
value_get_qt6ct() {
    awk -v section="[${1%%/*}]" -v key="${1#*/}" '
        /^\[/ { inside = ($0 == section) }
        inside && index($0, key "=") == 1 { print substr($0, length(key) + 2) }
    ' "$QT6CT_USER" 2>/dev/null
}

# value_set_qt6ct <Section/key> <value>
# Sets one value and leaves every other line of the file as it is.
value_set_qt6ct() {
    local file=$QT6CT_USER

    mkdir -p "$(dirname "$file")"
    touch "$file"

    # The awk walks the file once, tracking whether it is inside our section.
    # The value goes in one of three places: over the key's old line; at the
    # end of our section, if the key was not in it; or in a new section at
    # the end of the file, if there was no such section.
    local rest
    rest=$(awk -v section="[${1%%/*}]" -v key="${1#*/}" -v value="$2" '
        # Our section is ending: add the key if we have not written it yet.
        function close_section() {
            if (inside && !done) {
                print key "=" value
                done = 1
            }
        }

        /^\[/ {
            close_section()
            inside = ($0 == section)
            if (inside) seen = 1
        }

        inside && index($0, key "=") == 1 {
            print key "=" value
            done = 1
            next
        }

        # An empty line ends a section too, so the key lands above it.
        inside && $0 == "" { close_section() }

        { print }

        END {
            close_section()

            if (!seen) {
                if (NR) print ""
                print section
                print key "=" value
            }
        }
    ' "$file") || return

    printf '%s\n' "$rest" > "$file"
}
