# Joplin's terminal app is a Node package. nvm is a shell function, not a
# program: it has to be loaded before npm can be used.
. ~/.nvm/nvm.sh

# It goes into a folder of its own, not in among one Node version's packages,
# so it is still there after nvm moves to a newer Node.
if [ ! -x ~/.joplin-bin/bin/joplin ]; then
    npm install --prefix ~/.joplin-bin -g joplin
fi
mkdir -p ~/.local/bin
ln -sf ~/.joplin-bin/bin/joplin ~/.local/bin/joplin

# Joplin reads one keymap file and cannot import a second, so ours is copied
# in only where there is none yet.
mkdir -p ~/.config/joplin
[ -e ~/.config/joplin/keymap.json ] || cp keymap.json ~/.config/joplin/keymap.json

# Notes open in Neovim. Set the first time only, so a later choice of the
# user's stays. The record tells whether it was done.
if ! recorded once joplin editor; then
    ~/.joplin-bin/bin/joplin config editor nvim

    # Noted only if it took, so a failure is tried again at the next install.
    [ "$(~/.joplin-bin/bin/joplin config editor)" = "editor = nvim" ] && record_add once joplin editor
fi
tell_user "Joplin: in joplin, press : and set sync.target, sync.9.path, sync.9.username and sync.9.password, then sync."
