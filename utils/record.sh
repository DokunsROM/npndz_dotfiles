# The installer's record of what it has done to files it does not own: $RECORD.
# The only question it answers is "did we do this before?".
#
# One line per thing done, in three columns: the kind, the program, the rest.
#   import  niri      ~/.config/niri/config.kdl
#   value   qt6ct     Appearance/custom_palette  true
#   once    chromium  default_browser
#
# The four functions below are the only place that knows that layout.

# recorded <kind> <program> [first word of the rest]
# Succeeds if the record has such a line.
recorded() {
    awk -v kind="$1" -v program="$2" -v word="${3:-}" '
        $1 == kind && $2 == program && (word == "" || $3 == word) { found = 1 }
        END { exit !found }
    ' "$RECORD"
}

# record_add <kind> <program> <rest>
record_add() {
    printf '%-6s  %-8s  %s\n' "$1" "$2" "$3" >> "$RECORD"
}

# record_value <program> <setting>
# Prints the value noted for a setting: what follows it on its "value" line.
record_value() {
    awk -v program="$1" -v setting="$2" '
        $1 == "value" && $2 == program && $3 == setting {
            # Drop the three columns in front, keeping the value whole even
            # if it has spaces in it.
            sub(/^[^ ]+ +[^ ]+ +[^ ]+ +/, "")
            print
        }
    ' "$RECORD"
}

# record_forget <kind> <program> <first word of the rest>
record_forget() {
    local rest
    rest=$(awk -v kind="$1" -v program="$2" -v word="$3" '
        !($1 == kind && $2 == program && $3 == word) { print }
    ' "$RECORD") || return

    if [ -n "$rest" ]; then
        printf '%s\n' "$rest" > "$RECORD"
    else
        : > "$RECORD"
    fi
}

# ---------------------------------------------------------------------------
# The one import line in the user's own config.

# import_wanted <program> <the user's file> <the import line>
# Answers "should the import be added to the user's file now?", following the
# four cases in the specs. Yes is success, no is failure, so it is used as:
#   import_wanted ... || return 0
# On a yes it also creates the user's file, empty, if it was not there. The
# caller then writes the line, and calls import_done to note it.
import_wanted() {
    local program=$1
    local file=$2
    local line=$3

    if [ -e "$file" ]; then
        # Already imported: nothing to do.
        if grep -qxF -- "$line" "$file"; then
            return 1
        fi

        # Not imported, but the record says we added it once: the user
        # removed it to opt out. It stays out.
        if recorded import "$program"; then
            return 1
        fi
    else
        mkdir -p "$(dirname "$file")"
        touch "$file"
    fi
}

# import_done <program> <the user's file>
# Notes that the import was added. Called only after the line has been
# written: a write that failed is then tried again at the next install, and is
# not mistaken for the user having removed the line.
import_done() {
    if ! recorded import "$1"; then
        record_add import "$1" "$(home_as '~' "$2")"
    fi
}

# add_first_line <file> <line>
add_first_line() {
    # Read the whole file before writing to it: writing first would empty it.
    local rest
    rest=$(cat "$1") || return

    printf '%s\n' "$2" > "$1"

    if [ -n "$rest" ]; then
        printf '%s\n' "$rest" >> "$1"
    fi
}
