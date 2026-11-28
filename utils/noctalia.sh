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

# noctalia_add_config [file]: adds the feature's noctalia.toml to the import list.
noctalia_add_config() {
    local file
    file=$(feature_file "${1:-noctalia.toml}") || return

    noctalia_list_add include files "$file"
}

# noctalia_add_plugin <plugin>: adds a plugin to the list of enabled plugins.
noctalia_add_plugin() {
    # ($# is how many arguments the helper was given.)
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
    local name=${1%%.*}         # drop the extension
    name=${name%_template}      # drop the _template ending
    local table="[theme.templates.user.$name]"

    # The script names the result with ~, which the shell has already turned
    # into the full home path. Write it back as ~.
    local output
    output=$(home_as '~' "$2")

    noctalia_table_add "$table" "input_path  = \"$file\""
    noctalia_table_add "$table" "output_path = \"$output\""

    if [ -n "${3:-}" ]; then
        noctalia_table_add "$table" "post_hook   = \"$3\""
    fi
}

# noctalia_add_import: adds the one import to the user's own config, in its
# [include] list.
noctalia_add_import() {
    # Noctalia reads ~ in an include.
    local ours
    ours=$(home_as '~' "$NOCTALIA_CONFIG")
    local file=$NOCTALIA_USER

    # In a list our path may share its line with others, so look for the path
    # itself before asking import_wanted, which compares whole lines.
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

    # The lines of the user's [include] table, if they have one: from its
    # header to the next [header].
    local include_table
    include_table=$(sed -n '/^\[include\]/,/^\[/p' "$file")

    # --follow-symlinks: if the user's file is a link (into their own dotfiles,
    # say), change the file it points to. Without it sed would replace the
    # link with a plain file.
    if echo "$include_table" | grep -q '^[[:space:]]*files[[:space:]]*=[[:space:]]*\['; then
        # They have an include list of their own: ours joins it, first.
        # The sed line reads: inside the [include] table only, find
        # "files = [" (\1 keeps it exactly as written) and put our path after it.
        sed -i --follow-symlinks "/^\[include\]/,/^\[/ s|^\([[:space:]]*files[[:space:]]*=[[:space:]]*\[\)|\1 \"$ours\",|" "$file" || return

    elif [ -n "$include_table" ]; then
        # They have the table but no list in it: the list goes under the header.
        # (sed "0,/pattern/s||new|" changes only the first line that matches.)
        sed -i --follow-symlinks "0,/^\[include\]/s||[include]\nfiles = [ \"$ours\" ]|" "$file" || return

    else
        # No include table: add one at the end, after an empty line if the
        # file has anything in it.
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
# are not there yet. For example:  noctalia_list_add plugins enabled "kenn/keybind-cheatsheet"
noctalia_list_add() {
    noctalia_edit "[$1]" "$2 = [" "    \"$3\","
}

# noctalia_table_add <table header> <line>: adds a line to the end of a table.
noctalia_table_add() {
    noctalia_edit "$1" "" "$2"
}

# noctalia_edit <table header> <list opening, or empty> <line to add>
# Rewrites the config file with one line added.
# - With a list opening such as "enabled = [", the line goes at the end of
#   that list.
# - With an empty second argument, the line goes at the end of the table.
# The tables are always written in one order: include, plugins, templates, our
# own templates, hooks. So the file reads the same whatever order the features
# ran in.
#
# It is written in awk because awk can read the file one table at a time:
# with RS = "" a "record" is everything up to the next empty line, which is one
# table, and with FS = "\n" its "fields" are its lines, so $1 is the header.
noctalia_edit() {
    # (Held in a variable first: writing straight to the file would empty it
    # before awk has read it. If awk fails, the file is left as it was.)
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

        # Every table: remember its text and its header, and note which one
        # is the table we were asked to add to.
        {
            block[NR] = $0
            head[NR] = $1
            if ($1 == table) at = NR
        }

        END {
            n = NR

            # The table is not in the file yet: start it, with just its header.
            if (!at) {
                at = ++n
                block[at] = table
                head[at] = table
            }

            if (list == "") {
                # A plain line: at the end of the table.
                block[at] = block[at] "\n" line

            } else if (index(block[at] "\n", "\n" list "\n")) {
                # The list is there. Go through the table line by line and
                # put the new line just before the "]" that closes the list.
                count = split(block[at], rows, "\n")
                out = ""
                inside = 0
                for (i = 1; i <= count; i++) {
                    if (inside && rows[i] == "]") {
                        out = out line "\n"
                        inside = 0
                    }
                    if (rows[i] == list) inside = 1
                    out = out rows[i] (i < count ? "\n" : "")
                }
                block[at] = out

            } else {
                # The list is not there yet: start it with this one line.
                block[at] = block[at] "\n" list "\n" line "\n]"
            }

            # Write the tables out by rank, with an empty line between them.
            first = 1
            for (r = 1; r <= 5; r++) {
                for (i = 1; i <= n; i++) {
                    if (rank(head[i]) == r) {
                        printf "%s%s\n", (first ? "" : "\n"), block[i]
                        first = 0
                    }
                }
            }
        }
    ' "$NOCTALIA_CONFIG") || return

    printf '%s\n' "$rest" > "$NOCTALIA_CONFIG"
}
