# Chromium. It reads every policy file in /etc/chromium/policies/managed/, but
# two files that set the same policy do not add up: see utils/policy.sh. Ours
# all go into one file there, $CHROMIUM_SYSTEM.

# chromium_add_policy [file...]
# Adds the feature's chromium_policy.json to Chromium's policies, or each file
# named instead.
chromium_add_policy() {
    local name

    for name in "${@:-chromium_policy.json}"; do
        feature_file "$name" >/dev/null || return

        merge_policy "$name" "$(new_config "$CHROMIUM_CONFIG")" || return
    done
}
