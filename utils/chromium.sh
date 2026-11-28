# Chromium. It reads every policy file in /etc/chromium/policies/managed/, but
# two files that set the same policy do not add up: see utils/policy.sh. Ours
# all go into one file there, $CHROMIUM_SYSTEM.

# chromium_add_policy <file>
# Adds one of the feature's files to Chromium's policies.
chromium_add_policy() {
    if [ $# -ne 1 ] || [ ! -e "$1" ]; then
        echo "    usage: chromium_add_policy <file>, with a file that is in this feature's folder" >&2
        return 1
    fi

    merge_policy "$1" "$(new_config "$CHROMIUM_CONFIG")"
}
