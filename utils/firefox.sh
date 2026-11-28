# Firefox. It has one system policy file and no import: $FIREFOX_SYSTEM.

# firefox_add_policy <file>
# Adds one of the feature's files to Firefox's policies: see utils/policy.sh.
firefox_add_policy() {
    if [ $# -ne 1 ] || [ ! -e "$1" ]; then
        echo "    usage: firefox_add_policy <file>, with a file that is in this feature's folder" >&2
        return 1
    fi

    merge_policy "$1" "$(new_config "$FIREFOX_CONFIG")"
}
