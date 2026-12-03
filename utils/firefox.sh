# Firefox. It has one system policy file and no import: $FIREFOX_SYSTEM.

# firefox_add_policy [file...]
# Adds the feature's firefox_policy.json to Firefox's policies, or each file
# named instead: see utils/policy.sh.
firefox_add_policy() {
    local name

    for name in "${@:-firefox_policy.json}"; do
        feature_file "$name" >/dev/null || return

        merge_policy "$name" "$(new_config "$FIREFOX_CONFIG")" || return
    done
}
