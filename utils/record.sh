# The installer's record of what it has done to files it does not own:
# ~/.local/state/npndz_dotfiles/record. The only question it answers is
# "did we do this before?".

RECORD=~/.local/state/npndz_dotfiles/record

# import_wanted <program> <the user's file> <the import line>
# Says whether the import should be added to the user's file now, following
# the four cases in the specs, and notes it in the record when it should.
# When the file is not there, it is created empty first.
import_wanted() {
    local program=$1 file=$2 line=$3
    if [ -e "${file/#\~/$HOME}" ]; then
        # It is there with the import: nothing changes.
        grep -qxF -- "$line" "${file/#\~/$HOME}" && return 1
        # It is there without it, and we added it before: the user removed it.
        grep -q "^import  *$program " "$RECORD" && return 1
    else
        mkdir -p "$(dirname "${file/#\~/$HOME}")"
        touch "${file/#\~/$HOME}"
    fi
    grep -q "^import  *$program " "$RECORD" || printf 'import  %-8s  %s\n' "$program" "$file" >> "$RECORD"
}

# add_first_line <file> <line>: puts a line at the top of a file.
add_first_line() {
    local rest
    rest=$(cat "$1")
    printf '%s\n' "$2" > "$1"
    [ -z "$rest" ] || printf '%s\n' "$rest" >> "$1"
}
