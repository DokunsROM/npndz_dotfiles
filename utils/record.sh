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
# Succeeds if the record has such a line. For example:
#   recorded import niri
#   recorded value qt6ct Appearance/custom_palette
recorded() {
    # awk splits each line into words: $1 is the kind, $2 the program, $3 the
    # first word of the rest. "exit !found" makes awk succeed only on a match.
    awk -v kind="$1" -v program="$2" -v word="${3:-}" '
        $1 == kind && $2 == program && (word == "" || $3 == word) { found = 1 }
        END { exit !found }
    ' "$RECORD"
}

# record_add <kind> <program> <rest>: adds a line.
record_add() {
    # %-6s and %-8s pad the first two columns so they line up.
    printf '%-6s  %-8s  %s\n' "$1" "$2" "$3" >> "$RECORD"
}

# record_value <program> <setting>
# Prints the value noted for a setting: what follows it on its "value" line.
record_value() {
    awk -v program="$1" -v setting="$2" '
        $1 == "value" && $2 == program && $3 == setting {
            # Take the first three words and the spaces after them off the line.
            sub(/^[^ ]+ +[^ ]+ +[^ ]+ +/, "")
            print
        }
    ' "$RECORD"
}

# record_forget <kind> <program> <first word of the rest>: removes such lines.
record_forget() {
    # Held in a variable first: writing straight to the file would empty it
    # before awk has read it.
    local rest
    rest=$(awk -v kind="$1" -v program="$2" -v word="$3" '
        !($1 == kind && $2 == program && $3 == word) { print }
    ' "$RECORD") || return

    # printf adds the final newline back; with nothing left, the file is emptied.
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
# four cases in the specs. Yes is success (0), no is failure (1), so it is
# used as:  import_wanted ... || return 0
# On a yes it also creates the user's file, empty, if it was not there. The
# caller then writes the line, and calls import_done to note it.
import_wanted() {
    local program=$1
    local file=$2
    local line=$3

    if [ -e "$file" ]; then
        # The file is there with the import: nothing changes.
        # (-x: the whole line has to match. -F: the line is plain text, not a pattern.)
        if grep -qxF -- "$line" "$file"; then
            return 1
        fi

        # It is there without the import, and the record says we added it:
        # the user removed it to opt out. It stays out.
        if recorded import "$program"; then
            return 1
        fi
    else
        # The file is not there: it is created, and the caller adds the line.
        mkdir -p "$(dirname "$file")"
        touch "$file"
    fi
}

# import_done <program> <the user's file>
# Notes in the record that the import was added, once. Called after the line
# has been written, so a write that failed is tried again at the next install
# and is not mistaken for the user having removed the line.
import_done() {
    if ! recorded import "$1"; then
        # The file is noted with ~ for the home folder.
        record_add import "$1" "$(home_as '~' "$2")"
    fi
}

# add_first_line <file> <line>: puts a line at the top of a file.
add_first_line() {
    # Held in a variable first: writing straight to the file would empty it
    # before it has been read.
    local rest
    rest=$(cat "$1") || return

    printf '%s\n' "$2" > "$1"

    # Then what was there before, unless the file was empty.
    if [ -n "$rest" ]; then
        printf '%s\n' "$rest" >> "$1"
    fi
}
