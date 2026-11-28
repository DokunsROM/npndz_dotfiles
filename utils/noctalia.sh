# Noctalia. Its config file is ~/.local/state/npndz_dotfiles/noctalia/config.toml.
# It holds the list of the features' files, and three more lists: the enabled
# plugins, and the built-in and community theme templates. Noctalia replaces a
# list instead of adding to it, so each list is kept whole in this one file.

NOCTALIA_CONFIG=~/.local/state/npndz_dotfiles/noctalia/config.toml

# noctalia_list_add <table> <list> <value>: adds a value to a list in the
# config file, creating the list and its table when they are not there yet.
# The tables are kept in one order: include, plugins, templates, our own
# templates, hooks.
noctalia_list_add() {
    noctalia_edit "[$1]" "$2 = [" "    \"$3\","
}

# noctalia_edit <table header> <list opening, or empty> <line to add>
# With a list opening, the line goes at the end of that list. With none, it
# goes at the end of the table.
noctalia_edit() {
    local rest
    rest=$(awk -v table="$1" -v list="$2" -v line="$3" '
        function rank(header) {
            if (header == "[include]") return 1
            if (header == "[plugins]") return 2
            if (header == "[theme.templates]") return 3
            if (header ~ /^\[theme\.templates\.user\./) return 4
            return 5
        }
        BEGIN { RS = ""; FS = "\n" }
        { block[NR] = $0; head[NR] = $1; if ($1 == table) at = NR }
        END {
            n = NR
            if (!at) { at = ++n; block[at] = table; head[at] = table }
            if (list == "") {
                block[at] = block[at] "\n" line
            } else if (index(block[at] "\n", "\n" list "\n")) {
                # Find where this list closes, and put the line before that.
                count = split(block[at], rows, "\n"); out = ""; inside = 0
                for (i = 1; i <= count; i++) {
                    if (inside && rows[i] == "]") { out = out line "\n"; inside = 0 }
                    if (rows[i] == list) inside = 1
                    out = out rows[i] (i < count ? "\n" : "")
                }
                block[at] = out
            } else {
                block[at] = block[at] "\n" list "\n" line "\n]"
            }
            first = 1
            for (r = 1; r <= 5; r++)
                for (i = 1; i <= n; i++)
                    if (rank(head[i]) == r) { printf "%s%s\n", (first ? "" : "\n"), block[i]; first = 0 }
        }' "$NOCTALIA_CONFIG")
    printf '%s\n' "$rest" > "$NOCTALIA_CONFIG"
}

# noctalia_add_config <file>: adds one of the feature's files to the import list.
noctalia_add_config() {
    noctalia_list_add include files "~/.local/share/npndz_dotfiles/features/${PWD##*/}/$1"
}

# noctalia_add_plugin <plugin>: adds a plugin to the list of enabled plugins.
noctalia_add_plugin() {
    noctalia_list_add plugins enabled "$1"
}

# noctalia_add_template builtin|community <template>: adds a theme template
# to its list.
noctalia_add_template() {
    noctalia_list_add theme.templates "$1_ids" "$2"
}

# noctalia_add_custom_template <template file> <file to write> [command to run afterwards]
# Declares a template of ours: one of the feature's files, where Noctalia
# writes the result, and optionally a command it runs after writing it.
noctalia_add_custom_template() {
    local name=${1%%.*}
    name=${name%_template}
    noctalia_edit "[theme.templates.user.$name]" "" "input_path  = \"~/.local/share/npndz_dotfiles/features/${PWD##*/}/$1\""
    noctalia_edit "[theme.templates.user.$name]" "" "output_path = \"${2/#$HOME/\~}\""
    [ -z "${3:-}" ] || noctalia_edit "[theme.templates.user.$name]" "" "post_hook   = \"$3\""
}

# noctalia_add_import: adds the one import to the user's own config, in its
# [include] list.
noctalia_add_import() {
    local ours='~/.local/state/npndz_dotfiles/noctalia/config.toml' file=~/.config/noctalia/config.toml
    # import_wanted looks for a whole line; in a list the path may share its
    # line, so look for the path first.
    grep -qsF -- "\"$ours\"" "$file" && return 0
    import_wanted noctalia '~/.config/noctalia/config.toml' "files = [ \"$ours\" ]" || return 0
    if grep -q '^\[include\]' "$file" && grep -q '^files *= *\[' "$file"; then
        # The user has an include list of their own: ours joins it.
        sed -i "0,/^files *= *\[/s||files = [ \"$ours\",|" "$file"
    elif grep -q '^\[include\]' "$file"; then
        sed -i "0,/^\[include\]/s||[include]\nfiles = [ \"$ours\" ]|" "$file"
    else
        [ ! -s "$file" ] || echo >> "$file"
        printf '[include]\nfiles = [ "%s" ]\n' "$ours" >> "$file"
    fi
}
