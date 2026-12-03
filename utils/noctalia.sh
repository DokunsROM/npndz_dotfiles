# Noctalia. Its config file, $NOCTALIA_CONFIG, holds the list of the features'
# files, and three more lists: the enabled plugins, and the built-in and
# community theme templates. Noctalia replaces a list instead of adding to it,
# so each list is kept whole in this one file.
#
# The file is made of tables, each starting with a [header] line, with an
# empty line between them:
#
#   [include]
#   files = [
#       "~/.local/share/npndz_dotfiles/features/noctalia/noctalia.toml",
#   ]
#
#   [plugins]
#   enabled = [
#       "kenn/keybind-cheatsheet",
#   ]

# noctalia_add_config [file...]
# Adds the feature's noctalia.toml to the import list, or each file named
# instead. Where two files in the list set the same value, the later one wins.
noctalia_add_config() {
    local name file

    for name in "${@:-noctalia.toml}"; do
        file=$(feature_file "$name") || return

        noctalia_list_add include files "$file" || return
    done
}

# noctalia_add_plugin <plugin>: adds a plugin to the list of enabled plugins.
noctalia_add_plugin() {
    if [ $# -ne 1 ]; then
        echo "    usage: noctalia_add_plugin <plugin>" >&2
        return 1
    fi

    noctalia_list_add plugins enabled "$1"
}

# noctalia_add_theme_template builtin|community <template>
# Turns on one of Noctalia's theme templates: a built-in one, or a community
# one it downloads. The two kinds are two lists, builtin_ids and community_ids.
noctalia_add_theme_template() {
    # A misspelt kind would quietly start a list Noctalia never reads.
    if [ $# -ne 2 ] || { [ "$1" != builtin ] && [ "$1" != community ]; }; then
        echo "    usage: noctalia_add_theme_template builtin|community <template>" >&2
        return 1
    fi

    noctalia_list_add theme.templates "$1_ids" "$2"
}

# noctalia_add_custom_theme_template <template file> <file to write> [command to run afterwards]
# Declares a theme template of ours: one of the feature's files, where Noctalia
# writes the result, and optionally a command it runs after writing it.
noctalia_add_custom_theme_template() {
    if [ $# -lt 2 ] || [ $# -gt 3 ]; then
        echo "    usage: noctalia_add_custom_theme_template <template file> <file to write> [command]" >&2
        return 1
    fi

    local file
    file=$(feature_file "$1") || return

    # The template's name in Noctalia's config comes from the file's name:
    # niri_background_template.kdl -> niri_background
    local name=${1%%.*}
    name=${name%_template}
    local table="[theme.templates.user.$name]"

    local output
    output=$(home_as '~' "$2")

    noctalia_table_add "$table" "input_path  = \"$file\""
    noctalia_table_add "$table" "output_path = \"$output\""

    if [ -n "${3:-}" ]; then
        noctalia_table_add "$table" "post_hook   = \"$3\""
    fi
}

# noctalia_add_import
# Adds the one import to the user's own config, in its [include] list.
noctalia_add_import() {
    local ours
    ours=$(home_as '~' "$NOCTALIA_CONFIG")
    local file=$NOCTALIA_USER

    # import_wanted compares whole lines, but in a list our path may share its
    # line with others. So look for the path itself first.
    if grep -qsF -- "\"$ours\"" "$file"; then
        return 0
    fi

    # TOML has two more ways to write includes, on one line:
    #   include = { files = [ ... ] }      include.files = [ ... ]
    # Editing those safely is beyond a few lines of sed, so such a file is
    # left alone and the user is told.
    if grep -qsE '^[[:space:]]*include[[:space:]]*[.=]' "$file"; then
        tell_user "Noctalia: your ~/.config/noctalia/config.toml has an include list written on one line, so it was left alone and the preset is not loaded. To load it, add this to that list: \"$ours\""
        return 0
    fi

    import_wanted noctalia "$file" "files = [ \"$ours\" ]" || return 0

    # The user's [include] table, if they have one: from its header to the
    # next header. Everything below edits inside that range only, so a "files"
    # key in some other table is never touched.
    local include_table
    include_table=$(sed -n '/^\[include\]/,/^\[/p' "$file")

    # --follow-symlinks: a user's file that is a link (into their own
    # dotfiles, say) stays a link. Plain sed -i would replace it with a file.
    if echo "$include_table" | grep -q '^[[:space:]]*files[[:space:]]*=[[:space:]]*\['; then
        # They have an include list: ours joins it, first.
        sed -i --follow-symlinks "/^\[include\]/,/^\[/ s|^\([[:space:]]*files[[:space:]]*=[[:space:]]*\[\)|\1 \"$ours\",|" "$file" || return

    elif [ -n "$include_table" ]; then
        # They have the table but no list in it: the list goes under the header.
        sed -i --follow-symlinks "0,/^\[include\]/s||[include]\nfiles = [ \"$ours\" ]|" "$file" || return

    else
        # No include table: one is added at the end.
        if [ -s "$file" ]; then
            echo >> "$file" || return
        fi
        printf '[include]\nfiles = [ "%s" ]\n' "$ours" >> "$file" || return
    fi

    import_done noctalia "$file"
}

# ---------------------------------------------------------------------------
# The functions below write Noctalia's config file for the install, and decide
# its layout. Two other places depend on that layout: at_first_login in
# utils/later.sh looks for the [hooks] header, and features/noctalia/first_login
# counts the plugin lines and, when it is done, deletes the [hooks] table.

# noctalia_list_add <table> <list> <value>
# Adds a value to the end of a list, creating the list and its table when they
# are not there yet:  noctalia_list_add plugins enabled "kenn/keybind-cheatsheet"
noctalia_list_add() {
    noctalia_edit "[$1]" "$2 = [" "    \"$3\","
}

# noctalia_table_add <table header> <line>: adds a line to the end of a table.
noctalia_table_add() {
    noctalia_edit "$1" "" "$2"
}

# noctalia_edit <table header> <list opening, or empty> <line to add>
# Rewrites the config file with one line added: at the end of the named list,
# or, with no list named, at the end of the table.
#
# The tables are always written in one order (include, plugins, templates, our
# own templates, hooks), so the file reads the same whatever order the
# features ran in.
#
# How the awk reads the file: with RS = "" a "record" is everything up to the
# next empty line, which is one table; with FS = "\n" its fields are its
# lines, so $1 is the table's header.
noctalia_edit() {
    local rest
    rest=$(awk -v table="$1" -v list="$2" -v line="$3" '
        # Where a table belongs in the file: 1 is first.
        function rank(header) {
            if (header == "[include]") return 1
            if (header == "[plugins]") return 2
            if (header == "[theme.templates]") return 3
            if (header ~ /^\[theme\.templates\.user\./) return 4
            return 5
        }

        BEGIN { RS = ""; FS = "\n" }

        # Remember every table, and which one we were asked to add to.
        {
            text[NR] = $0
            header[NR] = $1
            if ($1 == table) target = NR
        }

        END {
            table_count = NR

            # The table is not in the file yet: start it.
            if (!target) {
                target = ++table_count
                text[target] = table
                header[target] = table
            }

            if (list == "") {
                text[target] = text[target] "\n" line

            } else if (index(text[target] "\n", "\n" list "\n")) {
                # The list is there: put the line just before the "]" that
                # closes this list, not some other list in the same table.
                row_count = split(text[target], rows, "\n")
                edited = ""
                inside_list = 0
                for (row = 1; row <= row_count; row++) {
                    if (inside_list && rows[row] == "]") {
                        edited = edited line "\n"
                        inside_list = 0
                    }
                    if (rows[row] == list) inside_list = 1
                    edited = edited rows[row] (row < row_count ? "\n" : "")
                }
                text[target] = edited

            } else {
                # The list is not there yet: start it with this one line.
                text[target] = text[target] "\n" list "\n" line "\n]"
            }

            # Write the tables out by rank, with an empty line between them.
            first = 1
            for (wanted_rank = 1; wanted_rank <= 5; wanted_rank++) {
                for (number = 1; number <= table_count; number++) {
                    if (rank(header[number]) == wanted_rank) {
                        printf "%s%s\n", (first ? "" : "\n"), text[number]
                        first = 0
                    }
                }
            }
        }
    ' "$(new_config "$NOCTALIA_CONFIG")") || return

    printf '%s\n' "$rest" > "$(new_config "$NOCTALIA_CONFIG")"
}
