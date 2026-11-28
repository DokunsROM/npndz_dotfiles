# The installer's record of what it has done to files it does not own:
# ~/.local/state/npndz_dotfiles/record. The only question it answers is
# "did we do this before?".

RECORD=~/.local/state/npndz_dotfiles/record

# import_wanted <program> <the user's file> <the import line>
# Answers "should the import be added to the user's file now?", following the
# four cases in the specs. Yes is success (0), no is failure (1), so it is
# used as:  import_wanted ... || return 0
# On a yes it also creates the user's file, empty, if it was not there. The
# caller then writes the line, and calls import_done to note it.
import_wanted() {
    local program=$1
    local shown=$2      # the file as written in the record, with ~
    local line=$3

    # The same file as a real path: a leading ~ replaced by the home folder.
    local file=${shown/#\~/$HOME}

    # "import  niri " at the start of a line: we added this program's import before.
    local noted="^import  *$program "

    if [ -e "$file" ]; then
        # The file is there with the import: nothing changes.
        # (-x: the whole line has to match. -F: the line is plain text, not a pattern.)
        if grep -qxF -- "$line" "$file"; then
            return 1
        fi

        # It is there without the import, and the record says we added it:
        # the user removed it to opt out. It stays out.
        if grep -q "$noted" "$RECORD"; then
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
    local program=$1
    local shown=$2

    # %-8s pads the program's name so the columns line up.
    if ! grep -q "^import  *$program " "$RECORD"; then
        printf 'import  %-8s  %s\n' "$program" "$shown" >> "$RECORD"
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
