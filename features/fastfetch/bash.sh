# The system summary when an interactive terminal opens. A terminal opened to
# show something else can ask for it to be left out by setting NPNDZ_NO_GREETING.
if [[ $- == *i* ]] && [ -t 1 ] && [ -z "${NPNDZ_NO_GREETING:-}" ] && command -v fastfetch >/dev/null 2>&1; then
    fastfetch
fi
