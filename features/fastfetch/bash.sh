# The system summary when an interactive terminal opens.
if [[ $- == *i* ]] && [ -t 1 ] && command -v fastfetch >/dev/null 2>&1; then
    fastfetch
fi
