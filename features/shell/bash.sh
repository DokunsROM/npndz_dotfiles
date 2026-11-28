# eza in place of ls (same aliases as CachyOS's shell config).
if command -v eza >/dev/null 2>&1; then
    alias ls='eza -al --color=always --group-directories-first --icons=always'  # all files, long format
    alias la='eza -a --color=always --group-directories-first --icons=always'   # all files
    alias ll='eza -l --color=always --group-directories-first --icons=always'   # long format
    alias lt='eza -aT --color=always --group-directories-first --icons=always'  # tree
    alias l.="eza -a | grep -e '^\.'"                                           # dotfiles only
fi

# Go up one to five folders.
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias .....='cd ../../../..'
alias ......='cd ../../../../..'

# This boot's errors from the system log.
alias jctl='journalctl -p 3 -xb'

# Processes sorted by memory use; the top ten.
alias psmem='ps auxf | sort -nr -k 4'
alias psmem10='ps auxf | sort -nr -k 4 | head -10'

# Extract a .tar.gz; create an archive (format picked from the file name).
alias untar='tar -zxvf '
alias tarnow='tar -acf '

# Resume interrupted downloads.
alias wget='wget -c '

# backup FILE: copy it to FILE.bak
backup() {
    cp -- "$1" "$1.bak"
}

# Record a date and time with each command; `history` shows them.
# Commands typed before this was turned on have no recorded time.
HISTTIMEFORMAT='%F %T '

# Packages (dnf versions of CachyOS's pacman aliases).
alias update='sudo dnf upgrade'                    # upgrade everything
alias cleanup='sudo dnf autoremove'                # remove dependencies nothing needs any more
alias rip='rpm -qa --last | head -200 | nl'        # 200 most recently installed packages, newest first
alias big="rpm -qa --queryformat '%{SIZE}\t%{NAME}\n' | sort -n | awk -F'\t' '{printf \"%8.1f MB\t%s\n\", \$1/1048576, \$2}' | nl"   # installed packages by size, largest last

# fzf keys: Ctrl+R history search, Ctrl+T insert a file path, Alt+C cd into a folder.
if [[ $- == *i* ]] && command -v fzf >/dev/null 2>&1; then
    # Colours from Noctalia's fzf template. The file appends to FZF_DEFAULT_OPTS,
    # so start empty or nested shells pile up copies.
    if [ -r "$HOME/.config/fzf/themes/noctalia.sh" ]; then
        unset FZF_DEFAULT_OPTS
        . "$HOME/.config/fzf/themes/noctalia.sh"
        unset fzf_theme_opts
    fi
    eval "$(fzf --bash)"
fi

# Coloured man pages through bat, in the terminal's 16 colours.
if command -v bat >/dev/null 2>&1; then
    export BAT_THEME="ansi"
    export MANROFFOPT="-c"
    export MANPAGER="sh -c 'col -bx | bat -l man -p'"
fi
