# y: yazi, and when it is quit the shell is in the folder yazi was showing.
# Plain "yazi" leaves the shell where it started. This is the function yazi's
# own docs suggest: yazi writes its last folder to a file, and this reads it.
y() {
    local last_folder_file last_folder
    last_folder_file=$(mktemp -t "yazi-cwd.XXXXXX")

    command yazi "$@" --cwd-file="$last_folder_file"

    # The file holds the path with no newline at its end, so it is read whole.
    IFS= read -r -d '' last_folder < "$last_folder_file"
    rm -f -- "$last_folder_file"

    if [ -d "$last_folder" ] && [ "$last_folder" != "$PWD" ]; then
        cd -- "$last_folder"
    fi
}
