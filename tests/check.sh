# What the test scripts share. Sourced, not run.

passed=0
failed=0

# check <what is being checked> <command>...
# Runs the command. If it succeeds the check passed; if not, says which failed.
check() {
    local what=$1
    shift

    if "$@" >/dev/null 2>&1; then
        passed=$((passed + 1))
    else
        failed=$((failed + 1))
        echo "FAILED: $what"
    fi
}

# is <one text> <another>: succeeds if the two are the same.
is() {
    [ "$1" = "$2" ]
}

# fails <command>...: succeeds if the command fails.
fails() {
    ! "$@"
}

# summary: prints the count, and succeeds only if nothing failed.
summary() {
    echo
    echo "$passed passed, $failed failed"
    [ "$failed" -eq 0 ]
}
